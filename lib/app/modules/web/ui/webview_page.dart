import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/web/controller/webview_controller.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:redescomunicacionais/app/modules/utils/app_bar/app_bars.dart';

class WebViewPage extends StatelessWidget {
  const WebViewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WebViewPageController>(
      init: WebViewPageController(),
      builder: (controller) {
        return WillPopScope(
          onWillPop: () => onExit(controller),
          child: Scaffold(
            appBar: AppBars.build(
              title: controller.title,
              // Voltar navega no histórico da página antes de sair
              leading: IconButton(
                onPressed: () async {
                  if (await controller.wvc.canGoBack()) {
                    controller.wvc.goBack();
                  } else {
                    Get.back();
                  }
                },
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              actions: [
                if (controller.interrogation)
                  IconButton(
                    onPressed: controller.goDocPage,
                    icon: const Icon(Icons.help_outline),
                  ),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            body: WebViewWidget(controller: controller.wvc),
          ),
        );
      },
    );
  }

  Future<bool> onExit(WebViewPageController controller) async {
    if (await controller.wvc.canGoBack()) {
      controller.wvc.goBack();
      return Future.value(false);
    }
    return Future.value(true);
  }
}
