import 'dart:async';

import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/connections/controller/connections_controller.dart';
import 'package:redescomunicacionais/app/modules/dashboard/controller/home_controller.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/signing_key_service.dart';
import 'package:redescomunicacionais/app/modules/news/controller/news_controller.dart';
import 'package:redescomunicacionais/app/modules/utils/news/news_list_mode.dart';
import 'package:redescomunicacionais/app/modules/utils/popups/app_popups.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';
import 'package:redescomunicacionais/app/routes/app_routes.dart';

class NewsCenterController extends GetxController {
  late HomeController _homeController;
  late NewsController _newsController;
  final SigningKeyService _signingKeys = SigningKeyService();

  // Situação da assinatura neste aparelho (aviso no topo da central).
  // Começa como notAllowed para não piscar o aviso antes da checagem.
  final Rx<SigningKeyState> keyState = SigningKeyState.notAllowed.obs;
  final RxBool activating = false.obs;
  Worker? _internetWorker;

  @override
  void onInit() {
    _homeController = Get.find<HomeController>();
    _newsController = Get.find<NewsController>();
    unawaited(refreshKeyState());

    // Internet voltou ou caiu: confere de novo (e ativa sozinho se a conta
    // nunca teve chave)
    if (Get.isRegistered<ConnectionsController>()) {
      _internetWorker = ever<bool>(
          Get.find<ConnectionsController>().isInternetConnected,
          (_) => refreshKeyState(autoActivate: true));
    }
    super.onInit();
  }

  @override
  void onClose() {
    _internetWorker?.dispose();
    super.onClose();
  }

  // Mostra o aviso de assinatura? (só editor/admin sem assinatura ativa)
  bool get showSignatureNotice =>
      keyState.value != SigningKeyState.notAllowed &&
      keyState.value != SigningKeyState.active;

  // Mostra o atalho "Aparelhos com assinatura"? (editor/admin)
  bool get showDevicesLink => keyState.value != SigningKeyState.notAllowed;

  int get maxDevices => SigningKeyService.lastAccountStatus?.maxDevices ?? 3;

  // Lista de aparelhos; ao voltar, confere de novo (pode ter liberado vaga)
  Future<void> openSigningDevices() async {
    await Get.toNamed(Routes.SIGNING_DEVICES);
    await refreshKeyState();
  }

  Future<void> refreshKeyState({bool autoActivate = false}) async {
    if (activating.value) return;
    if (autoActivate) {
      await _signingKeys.ensureKeyForCurrentUser();
    }
    keyState.value = await _signingKeys.checkStatus();
  }

  // Botão "Ativar assinatura" (aparelho sem chave ou removido)
  Future<void> activateSignature() async {
    if (activating.value) return;

    activating.value = true;
    try {
      final bool ok = await _signingKeys.activateOnThisDevice();
      if (ok) {
        AppPopups.success(LocaleKeys.signatureActivated.tr);
      } else {
        AppPopups.error(LocaleKeys.signatureActivationError.tr);
      }
    } finally {
      activating.value = false;
      keyState.value = await _signingKeys.checkStatus();
    }
  }

  // Quantidade de matérias de cada lista da central. Lê as listas reativas
  // do NewsController (montadas do Hive), então atualiza sozinho num Obx.
  int countFor(NewsListMode mode) => _newsController.getNewsForMode(mode).length;

  // Abre a Home editorial já filtrada. É empilhada sobre a central, então o
  // "voltar" (seta da AppBar ou do sistema) retorna para cá, e a Home do feed
  // público não é afetada.
  void openNewsMode(NewsListMode mode) {
    _homeController.editorialMode.value = mode;
    Get.toNamed(
      Routes.HOME,
      arguments: {'editorial': true},
      preventDuplicates: false,
    );
  }
}
