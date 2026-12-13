import 'package:get/get.dart';
import 'unit_master_controller.dart';

class UnitMasterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UnitMasterController>(() => UnitMasterController());
  }
}
