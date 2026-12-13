import 'package:get/get.dart';
import '../../di/material_dependency_injection.dart';

class MaterialMasterBinding extends Bindings {
  @override
  void dependencies() {
    MaterialDependencyInjection.ensureInitialized();
  }
}
