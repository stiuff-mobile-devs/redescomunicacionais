import 'package:flutter/foundation.dart';
import 'package:pointycastle/api.dart';
import 'package:pointycastle/asymmetric/api.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/key_storage_service.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/keys_service.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/model/public_key_model.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/model/signing_device.dart';
import 'package:redescomunicacionais/app/modules/news/data/repository/news_repository.dart';
import 'package:redescomunicacionais/app/modules/user/data/repository/user_repository.dart';
import 'package:redescomunicacionais/app/modules/utils/components/friendly_exception.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';
import 'package:redescomunicacionais/app/modules/utils/user/userRoles.dart';

// Situação da assinatura da conta logada NESTE aparelho
enum SigningKeyState {
  // Convidado, sem e-mail ou cargo que não assina (só editor/admin assinam)
  notAllowed,
  // Este aparelho tem chave registrada e assina
  active,
  // Este aparelho ainda não assina e há vaga (o app ativa sozinho)
  missing,
  // Este aparelho foi removido pelo dono ou por um admin (só volta pelo botão)
  removed,
  // A conta já tem o máximo de aparelhos; é preciso remover um
  limitReached,
  // Sem internet e sem chave ativa neste aparelho
  offline,
  // A API de assinatura ainda não foi publicada (Function inexistente) e
  // este aparelho não tem chave ativa
  unavailable,
}

// Chave de assinatura da conta logada: UMA POR APARELHO (até 3 por conta).
// Regras:
// - só editor/admin têm chave; o cargo vem da API (users/{uid}.role) e o
//   backend confere de novo ao registrar;
// - a privada fica só no cofre deste aparelho (alias com o e-mail) e só é
//   salva DEPOIS que a pública foi registrada na API (gerar exige internet);
// - cada aparelho tem um id próprio (KeyStorageService.getOrCreateDeviceId);
// - ativação automática (login, login silencioso, volta da internet) só
//   quando há vaga e o aparelho não foi removido; aparelho removido ou conta
//   no limite só ativa pelo botão da central;
// - aparelho cuja chave não está mais registrada apaga a privada local;
// - a chave antiga (uma por conta, versões anteriores) é assumida por este
//   aparelho se for a dele, sem gerar outra.
class SigningKeyService {
  final KeyStorageService _storage = KeyStorageService();
  final UserRepository _userRepository = UserRepository();
  late final NewsRepository _newsRepository = NewsRepository();

  // Evita gerar duas chaves ao mesmo tempo (login + volta da internet + botão)
  static bool _generating = false;

  // Última resposta da API (aparelhos da conta, limite), para as telas
  static SigningAccountStatus? lastAccountStatus;

  // Expoente público usado na geração (KeysServices.generateKeyPair)
  static final BigInt _publicExponent = BigInt.from(65537);

  Future<String> deviceId() => _storage.getOrCreateDeviceId();

  // Nome do aparelho mostrado na lista (sistema do aparelho)
  static String deviceName() {
    if (kIsWeb) return 'Web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'Android';
      case TargetPlatform.iOS:
        return 'iOS';
      case TargetPlatform.macOS:
        return 'macOS';
      case TargetPlatform.windows:
        return 'Windows';
      case TargetPlatform.linux:
        return 'Linux';
      case TargetPlatform.fuchsia:
        return 'Fuchsia';
    }
  }

  // Chave privada (PEM) da conta neste aparelho, ou null se ainda não existe
  Future<String?> privateKeyFor(String? email) async {
    if (email == null || email.trim().isEmpty) return null;
    final String? key = await _storage.getPrivateKey(email);
    if (key != null && key.isNotEmpty) return key;
    return _migrateLegacyKey(email);
  }

  // Chave do tempo em que era uma por aparelho (sem e-mail): migra para a
  // conta se a pública dela for conhecida para aquele e-mail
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

  // Descobre a situação da assinatura neste aparelho. Online, a API é a fonte
  // (cargo, aparelhos, limite); offline, usa o cargo do Hive e o pacote de
  // chaves local.
  Future<SigningKeyState> checkStatus() async {
    final user = await _userRepository.getCurrentUserFromHive();
    final String? email = user.email;
    if (email == null || email.isEmpty || user.role == UserRoles.guest) {
      return SigningKeyState.notAllowed;
    }

    final String? localKey = await privateKeyFor(email);
    final String? localPublic = localKey == null ? null : _publicKeyOf(localKey);
    final String id = await deviceId();

    final SigningAccountStatus remote;
    try {
      remote = await _userRepository.getSigningKeyStatus(id);
      lastAccountStatus = remote;
    } catch (e) {
      debugPrint('SigningKeyService: status da assinatura só local: $e');
      // Function ainda não publicada: mesmo cálculo local, mas a tela
      // explica que o recurso ainda não está disponível (não é a internet)
      final bool apiMissing = e is FriendlyException &&
          e.messageKey == LocaleKeys.signatureFeatureUnavailable;
      return _offlineStatus(user.role, email, localPublic,
          noKeyState: apiMissing
              ? SigningKeyState.unavailable
              : SigningKeyState.offline);
    }

    if (!UserRoles.canSign(remote.role)) return SigningKeyState.notAllowed;

    if (localPublic != null && localPublic == remote.deviceKey) {
      return SigningKeyState.active;
    }

    // Chave antiga (uma por conta) que é deste aparelho: assume sem gerar outra
    if (localPublic != null &&
        remote.deviceKey == null &&
        localPublic == remote.legacyPublicKey) {
      return _claimLegacyKey(email, localPublic, id);
    }

    // A chave daqui não está registrada para este aparelho: não vale mais
    if (localKey != null) {
      await _storage.deletePrivateKey(email);
      debugPrint('SigningKeyService: chave deste aparelho não está mais '
          'registrada; removida do aparelho.');
    }

    if (remote.deviceRemoved) return SigningKeyState.removed;
    if (remote.deviceKey == null && remote.limitReached) {
      return SigningKeyState.limitReached;
    }
    return SigningKeyState.missing;
  }

  // Situação sem resposta da API. `noKeyState` é o estado quando este aparelho
  // não tem chave ativa (offline ou unavailable).
  Future<SigningKeyState> _offlineStatus(
      String? role, String email, String? localPublic,
      {SigningKeyState noKeyState = SigningKeyState.offline}) async {
    if (!UserRoles.canSign(role)) return SigningKeyState.notAllowed;
    if (localPublic == null) return noKeyState;

    // Pacote local ainda sem a conta (chave recém-registrada) ou com a chave
    // deste aparelho entre as da conta
    final List<String> keys = await _newsRepository.getKeysListByEmail(email);
    if (keys.isEmpty || keys.contains(localPublic)) return SigningKeyState.active;
    return noKeyState;
  }

  Future<SigningKeyState> _claimLegacyKey(
      String email, String publicKey, String id) async {
    try {
      final now = DateTime.now();
      await _userRepository.createPublicKey(
        PublicKeyModel(
          id: email,
          email: email,
          publicKey: publicKey,
          createdAt: now,
          lastUpdated: now,
        ),
        deviceId: id,
        deviceName: deviceName(),
      );
      debugPrint('SigningKeyService: chave antiga assumida por este aparelho.');
      await _refreshKeysPackage();
      return SigningKeyState.active;
    } catch (e) {
      debugPrint('SigningKeyService: chave antiga não assumida agora: $e');
      return SigningKeyState.offline;
    }
  }

  // Automático (login, login silencioso, volta da internet): ativa só se há
  // vaga e o aparelho não foi removido. Devolve true se ao final assina.
  Future<bool> ensureKeyForCurrentUser() async {
    final SigningKeyState state = await checkStatus();
    if (state == SigningKeyState.active) return true;
    if (state != SigningKeyState.missing) return false;
    return _generateAndRegister();
  }

  // Botão da central da matéria: ativa este aparelho (também o removido).
  // No limite de aparelhos, a pessoa precisa remover um antes.
  Future<bool> activateOnThisDevice() async {
    final SigningKeyState state = await checkStatus();
    switch (state) {
      case SigningKeyState.active:
        return true;
      case SigningKeyState.missing:
      case SigningKeyState.removed:
        return _generateAndRegister();
      case SigningKeyState.limitReached:
      case SigningKeyState.notAllowed:
      case SigningKeyState.offline:
      case SigningKeyState.unavailable:
        return false;
    }
  }

  Future<bool> _generateAndRegister() async {
    if (_generating) return false;
    final user = await _userRepository.getCurrentUserFromHive();
    final String? email = user.email;
    if (email == null || email.isEmpty) return false;

    _generating = true;
    try {
      // RSA 2048 é pesado: gera fora da thread principal para não travar a tela
      final keys = await compute(_generateKeyPair, null);
      final String privateKey = KeysServices.exportPrivateKey(keys.privateKey);
      final String publicKey = KeysServices.exportPublicKey(keys.publicKey);

      final now = DateTime.now();
      // Lança erro se não registrar (sem internet, cargo, limite de aparelhos)
      await _userRepository.createPublicKey(
        PublicKeyModel(
          id: email,
          email: email,
          publicKey: publicKey,
          createdAt: now,
          lastUpdated: now,
        ),
        deviceId: await deviceId(),
        deviceName: deviceName(),
      );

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
