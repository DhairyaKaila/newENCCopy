import 'package:get/get.dart';

import '../../data/datasources/vendor_remote_data_source.dart';
import '../../data/repositories/vendor_repository_impl.dart';
import '../../domain/repositories/vendor_repository.dart';
import '../../domain/usecases/delete_vendor_usecase.dart';
import '../../domain/usecases/get_vendors_usecase.dart';
import '../cubit/vendor_list_cubit.dart';

class VendorMasterBinding extends Bindings {
  @override
  void dependencies() {
    // Data source
    Get.lazyPut<VendorRemoteDataSource>(() => VendorRemoteDataSourceImpl());

    // Repository
    Get.lazyPut<VendorRepository>(
      () => VendorRepositoryImpl(Get.find<VendorRemoteDataSource>()),
    );

    // Use cases
    Get.lazyPut<GetVendorsUseCase>(
      () => GetVendorsUseCase(Get.find<VendorRepository>()),
    );
    Get.lazyPut<DeleteVendorUseCase>(
      () => DeleteVendorUseCase(Get.find<VendorRepository>()),
    );

    // Cubit
    Get.lazyPut<VendorListCubit>(
      () => VendorListCubit(
        getVendorsUseCase: Get.find<GetVendorsUseCase>(),
        deleteVendorUseCase: Get.find<DeleteVendorUseCase>(),
      ),
    );
  }
}
