import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/dtn/transport/controller/dtn_panel_controller.dart';

class DtnPanelBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DtnPanelController>(() => DtnPanelController());
  }
}
