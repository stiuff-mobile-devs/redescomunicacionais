import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/dtn/transport/dtn_activity.dart';
import 'package:redescomunicacionais/app/modules/dtn/transport/nearby_service.dart';
import 'package:redescomunicacionais/app/modules/dtn/transport/ui/technical_log_page.dart';
import 'package:redescomunicacionais/app/modules/news/controller/news_controller.dart';
import 'package:redescomunicacionais/app/modules/news/data/repository/news_repository.dart';
import 'package:redescomunicacionais/app/modules/utils/app_bar/app_tones.dart';
import 'package:redescomunicacionais/app/modules/utils/news/test_cities_access.dart';
import 'package:redescomunicacionais/app/modules/utils/popups/app_popups.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';

// Painel da troca entre aparelhos para o usuário comum. Lê os eventos
// estruturados do NearbyService (DtnActivity) e os descreve em linguagem
// simples.
class DtnPanelController extends GetxController {
  late final NearbyService nearby;
  final RxBool toggling = false.obs;

  DtnActivity get activity => nearby.activity;
  bool get supported => nearby.isSupported;

  @override
  void onInit() {
    super.onInit();
    nearby = Get.find<NearbyService>();
    // O log técnico já começa a guardar o histórico
    DtnTechnicalLogPage.startLogCapture();
  }

  Future<void> toggle() async {
    if (toggling.value) return;
    toggling.value = true;
    try {
      if (activity.running.value) {
        await nearby.stopAll();
      } else {
        await nearby.startEpidemicRouting();
      }
    } finally {
      toggling.value = false;
    }
  }

  void openTechnicalDetails() => Get.to(() => const DtnTechnicalLogPage());

  // Tocar numa notícia da linha do tempo abre a matéria (se ainda estiver
  // no aparelho)
  Future<void> openNews(DtnEvent event) async {
    final String? id = event.newsId;
    if (id == null) return;
    try {
      final news = (await NewsRepository().getPackageNews(id))?.news;
      if (news != null &&
          TestCitiesAccess.canSeeNewsOf(news.cities) &&
          Get.isRegistered<NewsController>()) {
        Get.find<NewsController>().openNews(news);
        return;
      }
    } catch (e) {
      debugPrint('DtnPanel: matéria $id não aberta: $e');
    }
    AppPopups.info(LocaleKeys.dtnNewsNotFound.tr);
  }

  // ---------------------------------------------------------------------------
  // Descrição dos eventos (texto, ícone e cor)
  // ---------------------------------------------------------------------------
  String _device(DtnEvent e) => LocaleKeys.dtnNearbyDevice
      .trParams({'number': '${e.deviceNumber ?? '?'}'});

  String describe(DtnEvent e) {
    final String device = _device(e);
    final String? title = e.newsTitle;
    final bool hasTitle = title != null && title.trim().isNotEmpty;

    switch (e.type) {
      case DtnEventType.started:
        return LocaleKeys.dtnEventStarted.tr;
      case DtnEventType.stopped:
        return LocaleKeys.dtnEventStopped.tr;
      case DtnEventType.notSupported:
        return LocaleKeys.dtnNotSupported.tr;
      case DtnEventType.permissionDenied:
        return LocaleKeys.dtnEventPermissionDenied.tr;
      case DtnEventType.deviceFound:
        return LocaleKeys.dtnEventDeviceFound.trParams({'device': device});
      case DtnEventType.connected:
        return LocaleKeys.dtnEventConnected.trParams({'device': device});
      case DtnEventType.disconnected:
        return LocaleKeys.dtnEventDisconnected.trParams({'device': device});
      case DtnEventType.newsReceived:
        return hasTitle
            ? LocaleKeys.dtnEventNewsReceived
                .trParams({'title': title, 'device': device})
            : LocaleKeys.dtnEventNewsReceivedUntitled
                .trParams({'device': device});
      case DtnEventType.newsRelayed:
        return LocaleKeys.dtnEventNewsRelayed.trParams({'device': device});
      case DtnEventType.newsSent:
        return hasTitle
            ? LocaleKeys.dtnEventNewsSent
                .trParams({'title': title, 'device': device})
            : LocaleKeys.dtnEventNewsSentUntitled.trParams({'device': device});
      case DtnEventType.keysUpdated:
        return LocaleKeys.dtnEventKeysUpdated.trParams({'device': device});
      case DtnEventType.error:
        return LocaleKeys.dtnEventError.tr;
    }
  }

  IconData iconFor(DtnEvent e) {
    switch (e.type) {
      case DtnEventType.started:
        return Icons.wifi_tethering_rounded;
      case DtnEventType.stopped:
        return Icons.portable_wifi_off_rounded;
      case DtnEventType.notSupported:
      case DtnEventType.permissionDenied:
      case DtnEventType.error:
        return Icons.error_outline_rounded;
      case DtnEventType.deviceFound:
        return Icons.radar_rounded;
      case DtnEventType.connected:
        return Icons.link_rounded;
      case DtnEventType.disconnected:
        return Icons.link_off_rounded;
      case DtnEventType.newsReceived:
        return Icons.download_rounded;
      case DtnEventType.newsRelayed:
        return Icons.hourglass_bottom_rounded;
      case DtnEventType.newsSent:
        return Icons.upload_rounded;
      case DtnEventType.keysUpdated:
        return Icons.key_rounded;
    }
  }

  AppTone toneFor(DtnEvent e) {
    switch (e.type) {
      case DtnEventType.started:
      case DtnEventType.connected:
      case DtnEventType.newsReceived:
        return AppTone.success;
      case DtnEventType.deviceFound:
      case DtnEventType.newsSent:
        return AppTone.info;
      case DtnEventType.keysUpdated:
        return AppTone.brand;
      case DtnEventType.newsRelayed:
      case DtnEventType.notSupported:
      case DtnEventType.permissionDenied:
        return AppTone.warning;
      case DtnEventType.error:
        return AppTone.danger;
      case DtnEventType.stopped:
      case DtnEventType.disconnected:
        return AppTone.deleted;
    }
  }
}
