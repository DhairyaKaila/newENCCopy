import 'package:get/get.dart';
import 'add_unit_controller.dart';

class AddUnitBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddUnitController>(() => AddUnitController());
  }
}
