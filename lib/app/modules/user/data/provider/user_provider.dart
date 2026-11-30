import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:redescomunicacionais/app/modules/user/data/model/user_model.dart';
import 'package:redescomunicacionais/app/modules/utils/user/userRoles.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/model/public_key_model.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/model/signing_device.dart';
import 'package:redescomunicacionais/app/modules/utils/components/friendly_exception.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';

class UserProvider {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseFunctions _functions = FirebaseFunctions
      .instanceFor(region: 'southamerica-east1');
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Armazena sempre na mesma chave para garantir apenas uma entrada
  final String hiveUserKey = 'current_user';

  // Box local (precisa ser a mesma aberta no HiveService) e coleção remota.
  // São coisas diferentes: não use uma no lugar da outra.
  static const String _hiveBox = 'users';
  static const String _collection = 'users';

  // Tempo máximo desde o login para o Firebase aceitar excluir a conta
  static const Duration _recentLoginWindow = Duration(minutes: 5);

  Future<Box<UserModel>> _box() async {
    return Hive.isBoxOpen(_hiveBox)
        ? Hive.box<UserModel>(_hiveBox)
        : await Hive.openBox<UserModel>(_hiveBox);
  }

  // Chamado no login: baixa o usuário da nuvem para o Hive (sincronia de cima
  // para baixo) e cria o documento só quando ele realmente não existe.
  Future<void> createUserDoc(
      String email, String name, String uid, String urlImage) async {
    // E-mail é a identidade da chave de assinatura e exigido pelas regras
    if (email.trim().isEmpty) {
      throw const FriendlyException(LocaleKeys.loginEmailRequired,
          details: 'Conta sem e-mail no provedor de login.');
    }

    DocumentSnapshot<Map<String, dynamic>> doc;
    try {
      // Só o servidor responde se o documento existe (o cache pode estar vazio)
      doc = await _firestore
          .collection(_collection)
          .doc(uid)
          .get(const GetOptions(source: Source.server));
    } catch (e) {
      // Sem rede, sem permissão ou outro erro: mantém o usuário local, se for o mesmo
      debugPrint("Erro ao ler o usuário do Firebase: $e");
      final UserModel localUser = await getCurrentUserFromHive();
      if (localUser.id == uid) {
        debugPrint("Mantendo o usuário salvo no Hive.");
        return;
      }
      rethrow;
    }

    if (!doc.exists) {
      final now = DateTime.now();
      final UserModel newUser = UserModel(
        id: uid,
        name: name,
        email: email,
        urlImage: urlImage,
        role: UserRoles.user,
        createdAt: now,
        lastUpdated: now,
      );
      await _createUserDocInFirebase(newUser);
      await _saveFromCloud(newUser);
      return;
    }

    final UserModel cloudUser = UserModel.fromJson(doc.data()!);
    cloudUser.id ??= doc.id;
    await _saveFromCloud(cloudUser);
  }

  // Baixa o usuário logado da nuvem para o Hive (ex.: quando a internet volta).
  // Devolve o usuário atualizado ou null se não foi possível.
  Future<UserModel?> refreshCurrentUserFromCloud() async {
    final String? uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    final UserModel localUser = await getCurrentUserFromHive();
    if (localUser.id != uid) return null;

    try {
      final doc = await _firestore
          .collection(_collection)
          .doc(uid)
          .get(const GetOptions(source: Source.server));
      if (!doc.exists) return null;

      final UserModel cloudUser = UserModel.fromJson(doc.data()!);
      cloudUser.id ??= uid;
      await _saveFromCloud(cloudUser);
      return getCurrentUserFromHive();
    } catch (e) {
      debugPrint("Não foi possível atualizar o usuário da nuvem: $e");
      return null;
    }
  }

  // Grava no Hive o usuário vindo da nuvem, preservando os campos só locais
  Future<void> _saveFromCloud(UserModel cloudUser) async {
    final UserModel localUser = await getCurrentUserFromHive();
    if (localUser.id == cloudUser.id) {
      cloudUser.selectedAppCity = localUser.selectedAppCity;
    }
    await createUserDocInHive(cloudUser);
  }

  //TODO: migrar para uma Cloud Function (o app não deve acessar o Firestore direto)
  Future<void> _createUserDocInFirebase(UserModel user) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(user.id)
          .set(user.toFirebase());
    } catch (e) {
      throw Exception("Erro ao criar usuário do Firebase: $e");
    }
  }

  Future<void> createUserDocInHive(UserModel user) async {
    try {
      final box = await _box();
      await box.put(hiveUserKey, user);
      await box.flush(); // Força a escrita no disco
    } catch (e) {
      throw Exception("Erro ao criar usuário no Hive: $e");
    }
  }

  Future<UserModel> getCurrentUserFromHive() async {
    try {
      final box = await _box();
      final UserModel? user = box.get(hiveUserKey);
      if (user == null) {
        debugPrint("Nenhum usuário encontrado no Hive");
        return UserModel.empty();
      }
      return user;
    } catch (e) {
      debugPrint("Erro ao ler o usuário do Hive: $e");
      return UserModel.empty();
    }
  }

  //TODO: O numero de usuarios tende a crescer, então talvez seja interessante paginar a busca de usuarios no futuro
  //TODO: migrar para uma Cloud Function (o app não deve acessar o Firestore direto)
  Future<List<UserModel>> getAllUsersFromFirebase() async {
    try {
      final querySnapshot = await _firestore.collection(_collection).get();

      final List<UserModel> users = [];
      for (final doc in querySnapshot.docs) {
        // Um documento com problema não pode derrubar a lista inteira
        try {
          final UserModel user = UserModel.fromJson(doc.data());
          user.id = doc.id;
          users.add(user);
        } catch (e) {
          debugPrint("Usuário ${doc.id} ignorado na listagem: $e");
        }
      }
      return users;
    } catch (e) {
      throw Exception("Erro ao buscar usuários: $e");
    }
  }

  Future<void> deleteCurrentUserFromHive() async {
    try {
      final box = await _box();

      if (box.containsKey(hiveUserKey)) {
        await box.delete(hiveUserKey);
        await box.flush();
        debugPrint("Usuário removido do Hive com sucesso");
      } else {
        debugPrint("Nenhum usuário encontrado no Hive para remover");
      }
    } catch (e) {
      debugPrint("Erro ao remover usuário do Hive: $e");
      throw Exception("Erro ao remover usuário do Hive: $e");
    }
  }

  //TODO: migrar para uma Cloud Function (o app não deve acessar o Firestore direto)
  Future<void> deleteCurrentUserDocFromFirebase() async {
    final currentFirebaseUser = _auth.currentUser;

    if (currentFirebaseUser == null) {
      throw const FriendlyException(LocaleKeys.loginAgain,
          details: 'Usuário não autenticado no Firebase.');
    }

    // Confere o login recente ANTES de apagar qualquer coisa, para não
    // apagar o documento e depois o Firebase recusar excluir a conta
    final tokenResult = await currentFirebaseUser.getIdTokenResult();
    final DateTime? authTime = tokenResult.authTime;
    if (authTime == null ||
        DateTime.now().difference(authTime) > _recentLoginWindow) {
      throw FriendlyException(LocaleKeys.loginAgainBeforeDelete,
          details: 'Último login em $authTime.');
    }

    try {
      // Apaga o documento do usuário, a conta no Auth e o Hive
      await _firestore
          .collection(_collection)
          .doc(currentFirebaseUser.uid)
          .delete();
      await currentFirebaseUser.delete();
      await deleteCurrentUserFromHive();
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw FriendlyException(LocaleKeys.loginAgainBeforeDelete,
            details: e.code);
      }
      throw Exception('Erro ao excluir conta: ${e.message ?? e.code}');
    }
  }

  Future<void> updateUserRole(String userId, String role, String adminEmail,
      Map<String, String> operationsCities) async {
    try {
      final callable = _functions.httpsCallable('setUserRole');
      await callable.call({
        'targetUid': userId,
        'role': role,
        'operationsCities': operationsCities,
      });

      // Se o alvo é o próprio usuário logado, replica no Hive o que a Function gravou
      if (userId == _auth.currentUser?.uid) {
        await _auth.currentUser?.getIdToken(true);

        UserModel user = await getCurrentUserFromHive();
        if (user.id != userId) return;

        final now = DateTime.now();
        user.role = role;
        user.operationsCities = operationsCities;
        // Quem alterou é identificado pelo uid (contrato das regras do Firestore)
        user.roleUpdatedBy = _auth.currentUser?.uid ?? adminEmail;
        user.roleUpdatedAt = now;
        user.lastUpdated = now;

        await createUserDocInHive(user);
      }
    } on FirebaseFunctionsException catch (e) {
      throw Exception("Erro no Firebase Functions (${e.code}): ${e.message}");
    } catch (e) {
      throw Exception("Erro ao atualizar e recuperar usuário: $e");
    }
  }

  //TODO: migrar para uma Cloud Function (o app não deve acessar o Firestore direto)
  Future<void> updateUserNameToFirebase(String userId, String name) async {
    try {
      final docRef = _firestore.collection(_collection).doc(userId);

      // Só campos de perfil: campos do admin são negados pelas regras
      await docRef.update({
        ...UserModel(name: name).toFirebaseProfile(),
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      final updatedDoc = await docRef.get();
      final UserModel updatedUser = UserModel.fromJson(updatedDoc.data()!);
      updatedUser.id ??= userId;

      await _saveFromCloud(updatedUser);
    } catch (e) {
      throw Exception("Erro ao atualizar e recuperar usuário: $e");
    }
  }

  // Erro das Functions de assinatura. Se a Function ainda não foi publicada
  // (o Firebase responde not-found com a mensagem "NOT_FOUND", ou
  // unimplemented), vira FriendlyException(signatureFeatureUnavailable) para
  // a tela não confundir com falta de internet. O not-found devolvido pela
  // própria Function (ex.: aparelho inexistente) tem outra mensagem.
  Exception _signingError(FirebaseFunctionsException e, String details) {
    final bool missingFunction = e.code == 'unimplemented' ||
        (e.code == 'not-found' && (e.message ?? '').toUpperCase() == 'NOT_FOUND');
    if (missingFunction) {
      return FriendlyException(LocaleKeys.signatureFeatureUnavailable,
          details: '$details: Function ainda não publicada (${e.code})');
    }
    return Exception('$details (${e.code})');
  }

  // Registra a chave pública DESTE aparelho na API. Lança erro se não
  // conseguir (sem internet, cargo sem permissão, limite de aparelhos...):
  // quem chama NÃO deve salvar a chave privada nesse caso.
  // TODO(functions): a Function savePublicKey ainda não trata deviceId/
  // deviceName nem restringe a editor/admin (hoje ignora os campos a mais e
  // troca a chave única da conta). Especificação em
  // docs/relatorios/modulo-mesh.md, seção 9.
  Future<void> savePublicKey(PublicKeyModel publicKeyModel,
      {required String deviceId, required String deviceName}) async {
    try {
      final callable = _functions.httpsCallable('savePublicKey');
      await callable.call({
        ...publicKeyModel.toJson(),
        'deviceId': deviceId,
        'deviceName': deviceName,
      });
    } on FirebaseFunctionsException catch (e) {
      debugPrint("Erro da API ao registrar a chave pública: ${e.code} ${e.message}");
      throw Exception("Chave pública não registrada (${e.code})");
    } catch (e) {
      debugPrint("Erro ao registrar a chave pública: $e");
      throw Exception("Chave pública não registrada");
    }
  }

  // Cargo (lido de users/{uid}.role no servidor), aparelhos da conta e a
  // situação deste aparelho. Lança erro sem internet.
  // TODO(functions): criar a Function getSigningKeyStatus (equipe das
  // Functions; especificação em docs/relatorios/modulo-mesh.md, seção 9).
  // Enquanto não existir, o app mostra "ainda não disponível" e não gera
  // chave nova (quem já tem chave continua assinando).
  Future<SigningAccountStatus> getSigningKeyStatus(String deviceId) async {
    try {
      final callable = _functions.httpsCallable('getSigningKeyStatus');
      final result = await callable.call({'deviceId': deviceId});
      final dynamic data = result.data;
      if (data is! Map) throw Exception('Resposta inválida');
      return SigningAccountStatus.fromMap(data, UserRoles.user);
    } on FirebaseFunctionsException catch (e) {
      debugPrint("Erro da API ao consultar a assinatura: ${e.code} ${e.message}");
      throw _signingError(e, "Status da assinatura indisponível");
    }
  }

  // Aparelhos que assinam por uma conta (o próprio usuário ou, para admin,
  // qualquer conta). Lança erro sem internet ou sem permissão.
  // TODO(functions): criar a Function listSigningDevices (especificação em
  // docs/relatorios/modulo-mesh.md, seção 9). Sem ela, a tela de aparelhos
  // mostra "ainda não disponível".
  Future<List<SigningDevice>> listSigningDevices(String email) async {
    try {
      final callable = _functions.httpsCallable('listSigningDevices');
      final result = await callable.call({'email': email});
      final dynamic data = result.data;
      if (data is! Map) throw Exception('Resposta inválida');
      return SigningDevice.listFrom(data['devices']);
    } on FirebaseFunctionsException catch (e) {
      debugPrint("Erro da API ao listar aparelhos: ${e.code} ${e.message}");
      throw _signingError(e, "Aparelhos indisponíveis");
    }
  }

  // Remove um aparelho da lista (ele deixa de assinar). Dono ou admin.
  // TODO(functions): criar a Function removeSigningDevice (especificação em
  // docs/relatorios/modulo-mesh.md, seção 9).
  Future<void> removeSigningDevice(String email, String deviceId) async {
    try {
      final callable = _functions.httpsCallable('removeSigningDevice');
      await callable.call({'email': email, 'deviceId': deviceId});
    } on FirebaseFunctionsException catch (e) {
      debugPrint("Erro da API ao remover aparelho: ${e.code} ${e.message}");
      throw _signingError(e, "Aparelho não removido");
    }
  }

  Future<void> saveLocalSelectedCity(String cityName) async {
    try {
      final box = await _box();

      if (box.containsKey(hiveUserKey)) {
        UserModel user = box.get(hiveUserKey)!;
        user.selectedAppCity = cityName;

        await user.save();

        debugPrint("Cidade salva no Hive do usuário: $cityName");
      }
    } catch (e) {
      debugPrint("Erro ao salvar cidade localmente: $e");
    }
  }

  Future<void> clearLocalSelectedCity() async {
    try {
      final box = await _box();

      if (box.containsKey(hiveUserKey)) {
        UserModel user = box.get(hiveUserKey)!;
        user.selectedAppCity = null;

        await user.save();

        debugPrint("Cidade removida do Hive do usuário.");
      }
    } catch (e) {
      debugPrint("Erro ao limpar cidade local: $e");
    }
  }
}
