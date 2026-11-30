import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/model/signing_device.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/signing_key_service.dart';
import 'package:redescomunicacionais/app/modules/news/data/repository/news_repository.dart';
import 'package:redescomunicacionais/app/modules/user/data/repository/user_repository.dart';
import 'package:redescomunicacionais/app/modules/utils/components/friendly_exception.dart';
import 'package:redescomunicacionais/app/modules/utils/popups/app_popups.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';

// Lista de aparelhos que assinam por uma conta. Aberta pela central da
// matéria (a própria conta) ou pelo admin ({'email': e-mail da conta}).
// Precisa de internet: os dados vêm da API.
class SigningDevicesController extends GetxController {
  final UserRepository _userRepository = UserRepository();
  final SigningKeyService _signingKeys = SigningKeyService();

  final RxList<SigningDevice> devices = <SigningDevice>[].obs;
  final RxBool loading = true.obs;
  final RxBool loadFailed = false.obs;
  // Mensagem do erro de carregamento (sem internet ou recurso não liberado)
  final RxString loadErrorKey = LocaleKeys.signingDevicesLoadError.obs;

  bool get featureUnavailable =>
      loadErrorKey.value == LocaleKeys.signatureFeatureUnavailable;
  final RxnString removingId = RxnString();

  // Conta cujos aparelhos são listados
  final RxString email = ''.obs;
  // A lista é da própria conta (mostra "Este aparelho")
  final RxBool isOwnAccount = true.obs;
  String? _thisDeviceId;

  int get maxDevices => SigningKeyService.lastAccountStatus?.maxDevices ?? 3;

  // Data do pacote de chaves guardado neste aparelho (funciona offline);
  // null = o aparelho ainda não recebeu nenhum
  final Rxn<DateTime> keysPackageDate = Rxn<DateTime>();

  Future<void> _loadKeysPackageDate() async {
    try {
      keysPackageDate.value =
          (await NewsRepository().getPublicKeyPackage())?.timestamp;
    } catch (e) {
      debugPrint('Erro ao ler a data do pacote de chaves: $e');
    }
  }

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    final user = await _userRepository.getCurrentUserFromHive();
    final dynamic args = Get.arguments;
    final dynamic target = args is Map ? args['email'] : null;

    email.value = target is String && target.isNotEmpty ? target : (user.email ?? '');
    isOwnAccount.value = email.value == user.email;
    if (isOwnAccount.value) {
      _thisDeviceId = await _signingKeys.deviceId();
    }
    await load();
  }

  bool isThisDevice(SigningDevice device) =>
      isOwnAccount.value && device.deviceId == _thisDeviceId;

  Future<void> load() async {
    if (email.value.isEmpty) return;
    loading.value = true;
    loadFailed.value = false;
    await _loadKeysPackageDate();
    try {
      devices.assignAll(await _userRepository.listSigningDevices(email.value));
    } catch (e) {
      debugPrint('Erro ao carregar aparelhos com assinatura: $e');
      loadErrorKey.value = e is FriendlyException
          ? e.messageKey
          : LocaleKeys.signingDevicesLoadError;
      loadFailed.value = true;
    } finally {
      loading.value = false;
    }
  }

  Future<void> remove(SigningDevice device) async {
    if (removingId.value != null) return;

    final bool confirmed = await AppPopups.confirm(
      title: LocaleKeys.removeDeviceConfirmTitle.tr,
      message: LocaleKeys.removeDeviceConfirmMessage.tr,
      confirmText: LocaleKeys.removeDevice.tr,
      destructive: true,
    );
    if (!confirmed) return;

    removingId.value = device.deviceId;
    try {
      await _userRepository.removeSigningDevice(email.value, device.deviceId);
      // Removeu este aparelho: confere de novo (apaga a chave daqui)
      if (isThisDevice(device)) {
        await _signingKeys.checkStatus();
      }
      AppPopups.success(LocaleKeys.deviceRemovedSuccess.tr);
      await load();
    } catch (e) {
      debugPrint('Erro ao remover aparelho: $e');
      AppPopups.error(e is FriendlyException
          ? e.messageKey.tr
          : LocaleKeys.deviceRemoveError.tr);
    } finally {
      removingId.value = null;
    }
  }
}
