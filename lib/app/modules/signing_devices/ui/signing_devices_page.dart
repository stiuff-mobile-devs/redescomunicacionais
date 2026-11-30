import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/model/signing_device.dart';
import 'package:redescomunicacionais/app/modules/signing_devices/controller/signing_devices_controller.dart';
import 'package:redescomunicacionais/app/modules/utils/app_bar/app_bars.dart';
import 'package:redescomunicacionais/app/modules/utils/app_bar/app_tones.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/app_translations.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';

// Aparelhos que assinam matérias por uma conta, com a opção de remover
class SigningDevicesPage extends GetView<SigningDevicesController> {
  const SigningDevicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBars.build(title: LocaleKeys.signingDevicesTitle.tr),
      body: SafeArea(
        child: Obx(() {
          if (controller.loading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.loadFailed.value) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                        controller.featureUnavailable
                            ? Icons.schedule_rounded
                            : Icons.wifi_off_rounded,
                        size: 40,
                        color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(height: 12),
                    Text(
                      controller.loadErrorKey.value.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: theme.colorScheme.onSurface),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: controller.load,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(LocaleKeys.tryAgain.tr),
                    ),
                    const SizedBox(height: 24),
                    const _KeysPackageLine(),
                  ],
                ),
              ),
            );
          }

          final String intro = controller.isOwnAccount.value
              ? LocaleKeys.signingDevicesOwnIntro
                  .trParams({'max': '${controller.maxDevices}'})
              : LocaleKeys.signingDevicesAdminIntro
                  .trParams({'email': controller.email.value});

          return RefreshIndicator(
            onRefresh: controller.load,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  intro,
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 15,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),
                if (controller.devices.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        LocaleKeys.noSigningDevices.tr,
                        style: TextStyle(color: theme.colorScheme.onSurface),
                      ),
                    ),
                  ),
                ...controller.devices.map((d) => _DeviceCard(device: d)),
                const SizedBox(height: 8),
                const _KeysPackageLine(),
              ],
            ),
          );
        }),
      ),
    );
  }
}

// Quando as chaves de assinatura deste aparelho foram atualizadas (ajuda a
// perceber um aparelho há muito tempo sem receber chaves novas)
class _KeysPackageLine extends GetView<SigningDevicesController> {
  const _KeysPackageLine();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final DateTime? date = controller.keysPackageDate.value;
      final String text = date == null
          ? LocaleKeys.keysPackageMissing.tr
          : LocaleKeys.keysPackageUpdatedAt
              .trParams({'date': AppTranslation.formatDateTime(date)});

      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.key_rounded,
              size: 16, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _DeviceCard extends GetView<SigningDevicesController> {
  const _DeviceCard({required this.device});

  final SigningDevice device;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool thisDevice = controller.isThisDevice(device);
    final Color accent = thisDevice ? AppTone.success.color : AppTone.info.color;
    final DateTime? createdAt = device.createdAt;

    final String name = device.isLegacy || device.deviceName.isEmpty
        ? LocaleKeys.legacyDeviceName.tr
        : device.deviceName;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              device.isLegacy ? Icons.history_rounded : Icons.smartphone_rounded,
              color: accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (createdAt != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    LocaleKeys.deviceActivatedOn.trParams(
                        {'date': AppTranslation.formatDate(createdAt)}),
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ],
                if (thisDevice) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      LocaleKeys.thisDevice.tr,
                      style: TextStyle(
                        color: accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Obx(() {
            final bool busy = controller.removingId.value == device.deviceId;
            if (busy) {
              return const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            }
            return IconButton(
              tooltip: LocaleKeys.removeDevice.tr,
              icon: Icon(Icons.delete_outline_rounded,
                  color: AppTone.danger.color),
              onPressed: controller.removingId.value == null
                  ? () => controller.remove(device)
                  : null,
            );
          }),
        ],
      ),
    );
  }
}
