import 'package:get/get.dart';

import '../data/datasources/work_type_remote_data_source.dart';
import '../data/repositories/work_type_repository_impl.dart';
import '../domain/repositories/work_type_repository.dart';
import '../domain/usecases/add_work_type_usecase.dart';
import '../domain/usecases/delete_work_type_usecase.dart';
import '../domain/usecases/get_work_types_usecase.dart';
import '../domain/usecases/update_work_type_usecase.dart';

class WorkTypeDependencyInjection {
  const WorkTypeDependencyInjection._();

  static void ensureInitialized() {
    if (!Get.isRegistered<WorkTypeRemoteDataSource>()) {
      Get.lazyPut<WorkTypeRemoteDataSource>(
        WorkTypeRemoteDataSourceImpl.new,
        fenix: true,
      );
    }

    if (!Get.isRegistered<WorkTypeRepository>()) {
      Get.lazyPut<WorkTypeRepository>(
        () => WorkTypeRepositoryImpl(
          remoteDataSource: Get.find<WorkTypeRemoteDataSource>(),
        ),
        fenix: true,
      );
    }

    if (!Get.isRegistered<GetWorkTypesUseCase>()) {
      Get.lazyPut<GetWorkTypesUseCase>(
        () => GetWorkTypesUseCase(Get.find<WorkTypeRepository>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<AddWorkTypeUseCase>()) {
      Get.lazyPut<AddWorkTypeUseCase>(
        () => AddWorkTypeUseCase(Get.find<WorkTypeRepository>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<UpdateWorkTypeUseCase>()) {
      Get.lazyPut<UpdateWorkTypeUseCase>(
        () => UpdateWorkTypeUseCase(Get.find<WorkTypeRepository>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<DeleteWorkTypeUseCase>()) {
      Get.lazyPut<DeleteWorkTypeUseCase>(
        () => DeleteWorkTypeUseCase(Get.find<WorkTypeRepository>()),
        fenix: true,
      );
    }
  }
}
