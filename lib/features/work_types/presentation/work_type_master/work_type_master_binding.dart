import 'package:get/get.dart';
import '../../di/work_type_dependency_injection.dart';
import '../cubit/work_type_list_cubit.dart';

class WorkTypeMasterBinding extends Bindings {
  @override
  void dependencies() {
    WorkTypeDependencyInjection.ensureInitialized();
    Get.lazyPut<WorkTypeListCubit>(
      () => WorkTypeListCubit(
        getWorkTypesUseCase: Get.find(),
        deleteWorkTypeUseCase: Get.find(),
      ),
    );
  }
}
