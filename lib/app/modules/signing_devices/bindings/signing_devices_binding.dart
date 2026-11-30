import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/signing_devices/controller/signing_devices_controller.dart';

class SigningDevicesBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SigningDevicesController>(() => SigningDevicesController());
  }
}
