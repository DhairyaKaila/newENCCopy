import 'package:get/get.dart';
import '../../di/work_type_dependency_injection.dart';
import '../cubit/work_type_form_cubit.dart';

class AddWorkTypeBinding extends Bindings {
  @override
  void dependencies() {
    WorkTypeDependencyInjection.ensureInitialized();
    Get.lazyPut<WorkTypeFormCubit>(
      () => WorkTypeFormCubit(
        addWorkTypeUseCase: Get.find(),
        updateWorkTypeUseCase: Get.find(),
      ),
    );
  }
}
