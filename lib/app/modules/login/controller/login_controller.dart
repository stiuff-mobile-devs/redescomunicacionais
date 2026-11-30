import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/user/data/model/user_model.dart';
import 'package:redescomunicacionais/app/modules/user/data/repository/user_repository.dart';
import 'package:redescomunicacionais/app/modules/login/data/repository/login_repository.dart';
import 'package:redescomunicacionais/app/modules/utils/user/userRoles.dart';
import 'package:redescomunicacionais/app/routes/app_routes.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/signing_key_service.dart';
import 'package:redescomunicacionais/app/modules/utils/components/friendly_exception.dart';
import 'package:redescomunicacionais/app/modules/utils/popups/app_popups.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';
import 'package:package_info_plus/package_info_plus.dart';

class LoginController extends GetxController {
  final LoginRepository _repository = LoginRepository();
  final UserRepository _userRepository = UserRepository();
  final RxString appVersion = LocaleKeys.loading.tr.obs;

  @override
  void onInit() {
    super.onInit();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appVersion.value = packageInfo.version;
    } catch (_) {
      appVersion.value = '--';
    }
  }

  Future<void> loginGoogle() async {
    try {
      await _repository.logoutGoogle();
      await _repository.signInGoogle();
      await _createKeys();
      Get.offAllNamed(Routes.HOME);
    } catch (e) {
      debugPrint("Erro de Login: $e");
      await _showLoginError(e, LocaleKeys.loginGoogleError);
    }
  }

  // Mostra a mensagem específica (ex.: conta sem e-mail) ou a genérica.
  // Com mensagem específica, a conta entrou no Firebase mas não pode ser usada:
  // desloga para não ficar numa sessão pela metade.
  Future<void> _showLoginError(Object error, String fallbackKey) async {
    String messageKey = fallbackKey;
    if (error is FriendlyException) {
      messageKey = error.messageKey;
      await _repository.logoutGoogle();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        AppPopups.error(messageKey.tr);
      }
    });
  }

  Future<void> loginMicrosoft() async {
    try {
      await _repository.logoutGoogle();
      await _repository.logoutMicrosoft();
      await _repository.signInMicrosoft();
      await _createKeys();
      Get.offAllNamed(Routes.HOME);
    } catch (e) {
      debugPrint("Erro de Login Microsoft: $e");
      await _showLoginError(e, LocaleKeys.loginMicrosoftError);
    }
  }

  // Login silencioso ao abrir o app. Primeiro a sessão salva do Firebase
  // (qualquer provedor: Google, Microsoft, Apple); sem sessão, tenta o Google.
  Future<void> tryLogin() async {
    try {
      await _silentSignIn().timeout(const Duration(seconds: 10),
          onTimeout: () =>
              throw Exception("Tempo esgotado para login silencioso"));
      await _createKeys();
    } catch (e) {
      debugPrint("Login silencioso não concluído: $e");
      final user = await _userRepository.getCurrentUserFromHive();
      if (user.role == UserRoles.guest) {
        await loginAnonymous();
      }
    }
    Get.offAllNamed(Routes.HOME);
  }

  Future<void> _silentSignIn() async {
    try {
      await _repository.trySignInFromSession();
    } catch (_) {
      await _repository.trySignInGoogle();
    }
  }

  void logout() async {
    await _repository.logoutMicrosoft();
    await _repository.logoutGoogle();
    await _userRepository.deleteCurrentUserFromHive();
    Get.offAllNamed(Routes.LOGIN);
  }

  void loginApple() async {
    try {
      await _repository.logoutGoogle();
      await _repository.logoutMicrosoft();
      await _repository.signInAppleAuth();
      await _createKeys();
      Get.offAllNamed(Routes.HOME);
    } catch (e) {
      debugPrint("Erro de Login Apple: $e");
      await _showLoginError(e, LocaleKeys.loginAppleError);
    }
  }

  Future<void> loginAnonymous() async {
    await _repository.logoutGoogle();
    await _repository.logoutMicrosoft();
    UserModel anonymousUser = UserModel.empty();
    await _repository.createUserDocInHive(anonymousUser);
    Get.offAllNamed(Routes.HOME);
  }

  // Garante a chave de assinatura em segundo plano (não trava o login). Só
  // editor/admin (cargo confirmado pela API) e só se a conta nunca teve chave;
  // sem internet, tenta de novo quando ela voltar.
  Future<void> _createKeys() async {
    unawaited(SigningKeyService().ensureKeyForCurrentUser());
  }
}
