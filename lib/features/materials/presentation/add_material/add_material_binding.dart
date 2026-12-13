import 'package:get/get.dart';
import '../../di/material_dependency_injection.dart';

class AddMaterialBinding extends Bindings {
  @override
  void dependencies() {
    MaterialDependencyInjection.ensureInitialized();
  }
}
