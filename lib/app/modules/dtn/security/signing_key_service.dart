import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:pointycastle/api.dart';
import 'package:pointycastle/asymmetric/api.dart';
import 'package:redescomunicacionais/app/modules/connections/controller/connections_controller.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/key_storage_service.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/keys_service.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/model/public_key_model.dart';
import 'package:redescomunicacionais/app/modules/news/data/repository/news_repository.dart';
import 'package:redescomunicacionais/app/modules/user/data/repository/user_repository.dart';
import 'package:redescomunicacionais/app/modules/utils/user/userRoles.dart';

// Situação da assinatura da conta logada NESTE aparelho
enum SigningKeyState {
  // Convidado, sem e-mail ou cargo que não assina (só editor/admin assinam)
  notAllowed,
  // Este aparelho tem a chave da conta e assina
  active,
  // Este aparelho ainda não tem chave e há internet para ativar
  missing,
  // Este aparelho não tem chave e está sem internet (gerar exige internet)
  offline,
}

// Chave de assinatura da conta logada: UMA POR APARELHO (e por conta).
// Regras:
// - só editor/admin têm chave (cargo de users/{uid}.role, salvo no Hive);
// - a privada fica só no cofre deste aparelho (alias com o e-mail) e só é
//   salva DEPOIS que a pública foi registrada na API (gerar exige internet);
// - não há lista nem limite de aparelhos: ao registrar a chave de um aparelho
//   novo, a API move a anterior para oldPublicKeys, e ela continua valendo
//   (o pacote de chaves leva todas e a verificação testa todas). Assim cada
//   aparelho da pessoa continua assinando, inclusive offline;
// - revogação de chave (ex.: celular perdido) ainda não é aplicada.
class SigningKeyService {
  final KeyStorageService _storage = KeyStorageService();
  final UserRepository _userRepository = UserRepository();
  late final NewsRepository _newsRepository = NewsRepository();

  // Evita gerar duas chaves ao mesmo tempo (login + volta da internet + botão)
  static bool _generating = false;

  // Expoente público usado na geração (KeysServices.generateKeyPair)
  static final BigInt _publicExponent = BigInt.from(65537);

  // Chave privada (PEM) da conta neste aparelho, ou null se ainda não existe
  Future<String?> privateKeyFor(String? email) async {
    if (email == null || email.trim().isEmpty) return null;
    final String? key = await _storage.getPrivateKey(email);
    if (key != null && key.isNotEmpty) return key;
    return _migrateLegacyKey(email);
  }

  // Chave das versões antigas (uma por aparelho, sem e-mail no cofre): migra
  // para a conta se a pública dela for conhecida para aquele e-mail
  Future<String?> _migrateLegacyKey(String email) async {
    final String? legacy = await _storage.getLegacyPrivateKey();
    if (legacy == null || legacy.isEmpty) return null;

    try {
      final String? publicKey = _publicKeyOf(legacy);
      if (publicKey == null) return null;

      final List<String> known =
          await _newsRepository.getKeysListByEmail(email);
      if (!known.contains(publicKey)) return null;

      await _storage.savePrivateKey(email, legacy);
      await _storage.deleteLegacyPrivateKey();
      debugPrint('SigningKeyService: chave antiga migrada para a conta.');
      return legacy;
    } catch (e) {
      debugPrint('SigningKeyService: chave antiga não migrada: $e');
      return null;
    }
  }

  // Chave pública (PEM) correspondente a uma privada, ou null se inválida
  String? _publicKeyOf(String privatePem) {
    try {
      final RSAPrivateKey privateKey = KeysServices.importPrivateKey(privatePem);
      return KeysServices.exportPublicKey(
          RSAPublicKey(privateKey.modulus!, _publicExponent));
    } catch (e) {
      debugPrint('SigningKeyService: chave privada local inválida: $e');
      return null;
    }
  }

  // Situação da assinatura neste aparelho. Só local: cargo do Hive, cofre e
  // a situação da internet (para a mensagem da central).
  Future<SigningKeyState> checkStatus() async {
    final user = await _userRepository.getCurrentUserFromHive();
    final String? email = user.email;
    if (email == null || email.isEmpty || !UserRoles.canSign(user.role)) {
      return SigningKeyState.notAllowed;
    }

    if (await privateKeyFor(email) != null) return SigningKeyState.active;
    return _isOnline() ? SigningKeyState.missing : SigningKeyState.offline;
  }

  bool _isOnline() {
    if (!Get.isRegistered<ConnectionsController>()) return true;
    return Get.find<ConnectionsController>().isInternetConnected.value;
  }

  // Login, login silencioso, volta da internet e botão da central: gera e
  // registra a chave deste aparelho se ainda não existe. Devolve true se ao
  // final o aparelho assina. Sem internet, o registro falha e nada é salvo.
  Future<bool> ensureKeyForCurrentUser() async {
    final user = await _userRepository.getCurrentUserFromHive();
    final String? email = user.email;
    if (email == null || email.isEmpty || !UserRoles.canSign(user.role)) {
      return false;
    }
    if (await privateKeyFor(email) != null) return true;
    if (_generating) return false;

    _generating = true;
    try {
      // RSA 2048 é pesado: gera fora da thread principal para não travar a tela
      final keys = await compute(_generateKeyPair, null);
      final String privateKey = KeysServices.exportPrivateKey(keys.privateKey);
      final String publicKey = KeysServices.exportPublicKey(keys.publicKey);

      final now = DateTime.now();
      // Lança erro se não registrar (sem internet, API recusou...)
      await _userRepository.createPublicKey(PublicKeyModel(
        id: email,
        email: email,
        publicKey: publicKey,
        createdAt: now,
        lastUpdated: now,
      ));

      await _storage.savePrivateKey(email, privateKey);
      debugPrint('SigningKeyService: chave deste aparelho gerada e registrada.');
      await _refreshKeysPackage();
      return true;
    } catch (e) {
      debugPrint('SigningKeyService: chave não ativada agora (tenta de novo depois): $e');
      return false;
    } finally {
      _generating = false;
    }
  }

  // Pacote de chaves novo (com esta chave) para verificar e repassar
  Future<void> _refreshKeysPackage() async {
    try {
      await _newsRepository.refreshPublicKeysPackage();
    } catch (e) {
      debugPrint('SigningKeyService: pacote de chaves não atualizado agora: $e');
    }
  }
}

// Função de topo para rodar em outro isolate (compute)
AsymmetricKeyPair<RSAPublicKey, RSAPrivateKey> _generateKeyPair(void _) =>
    KeysServices.generateKeyPair();
