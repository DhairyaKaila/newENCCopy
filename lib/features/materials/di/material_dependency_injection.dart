import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:enc/core/services/storage_service.dart';
import '../data/datasources/material_remote_data_source.dart';
import '../data/repositories/material_repository_impl.dart';
import '../domain/repositories/material_repository.dart';
import '../domain/usecases/add_material_usecase.dart';
import '../domain/usecases/update_material_usecase.dart';
import '../domain/usecases/get_materials_usecase.dart';
import '../domain/usecases/delete_material_usecase.dart';
import '../domain/usecases/get_units_usecase.dart';
import '../presentation/cubit/material_form_cubit.dart';
import '../presentation/material_master/material_master_cubit.dart';
import '../presentation/add_material/add_material_screen.dart';

class MaterialDependencyInjection {
  static void ensureInitialized() {
    // Data sources
    if (!Get.isRegistered<http.Client>()) {
      Get.lazyPut(() => http.Client(), fenix: true);
    }
    
    if (!Get.isRegistered<MaterialRemoteDataSource>()) {
      Get.lazyPut<MaterialRemoteDataSource>(
        () => MaterialRemoteDataSourceImpl(client: Get.find()),
        fenix: true,
      );
    }

    // Repositories
    if (!Get.isRegistered<MaterialRepository>()) {
      Get.lazyPut<MaterialRepository>(
        () => MaterialRepositoryImpl(remoteDataSource: Get.find()),
        fenix: true,
      );
    }

    // Use cases
    if (!Get.isRegistered<AddMaterialUseCase>()) {
      Get.lazyPut(() => AddMaterialUseCase(repository: Get.find()), fenix: true);
    }
    
    if (!Get.isRegistered<UpdateMaterialUseCase>()) {
      Get.lazyPut(() => UpdateMaterialUseCase(repository: Get.find()), fenix: true);
    }
    
    if (!Get.isRegistered<GetMaterialsUseCase>()) {
      Get.lazyPut(() => GetMaterialsUseCase(repository: Get.find()), fenix: true);
    }
    
    if (!Get.isRegistered<DeleteMaterialUseCase>()) {
      Get.lazyPut(() => DeleteMaterialUseCase(repository: Get.find()), fenix: true);
    }
    
    if (!Get.isRegistered<GetUnitsUseCase>()) {
      Get.lazyPut(() => GetUnitsUseCase(repository: Get.find()), fenix: true);
    }

    // Cubits
    if (!Get.isRegistered<MaterialFormCubit>()) {
      Get.lazyPut(
        () => MaterialFormCubit(
          addMaterialUseCase: Get.find(),
          updateMaterialUseCase: Get.find(),
          getUnitsUseCase: Get.find(),
        ),
        fenix: true,
      );
    }

    if (!Get.isRegistered<MaterialMasterCubit>()) {
      Get.lazyPut(
        () => MaterialMasterCubit(
          getMaterialsUseCase: Get.find(),
          deleteMaterialUseCase: Get.find(),
        ),
        fenix: true,
      );
    }
  }
}
