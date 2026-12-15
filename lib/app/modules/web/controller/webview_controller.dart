import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/utils/components/uri_launcher_helper.dart';
import 'package:redescomunicacionais/app/modules/utils/popups/app_popups.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewPageController extends GetxController {
  void goDocPage() {
    /* Get.toNamed(Routes.WEB_VIEW, arguments: {
      'url': '',
      'title': LocaleKeys.services.tr,
    });*/
    AppPopups.info(LocaleKeys.pageUnderDevelopment.tr);
  }

  // final _obj = ''.obs;
  // set obj(value) => _obj.value = value;
  // get obj => _obj.value;
  String url = Get.arguments['url'];
  String title = Get.arguments['title'];
  bool interrogation = Get.arguments['interrogation'] ?? false;
  late final WebViewController wvc;

  @override
  void onInit() {
    wvc = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(url));
    super.onInit();
  }

  void closeWebView() {
    customCloseWebView();
  }
}
