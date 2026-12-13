import 'package:get/get.dart';

import '../../data/datasources/vendor_remote_data_source.dart';
import '../../data/repositories/vendor_repository_impl.dart';
import '../../domain/repositories/vendor_repository.dart';
import '../../domain/usecases/add_vendor_usecase.dart';
import '../../domain/usecases/update_vendor_usecase.dart';
import '../cubit/vendor_form_cubit.dart';

class AddVendorBinding extends Bindings {
  @override
  void dependencies() {
    // Data source
    Get.lazyPut<VendorRemoteDataSource>(() => VendorRemoteDataSourceImpl());

    // Repository
    Get.lazyPut<VendorRepository>(
      () => VendorRepositoryImpl(Get.find<VendorRemoteDataSource>()),
    );

    // Use cases
    Get.lazyPut<AddVendorUseCase>(
      () => AddVendorUseCase(Get.find<VendorRepository>()),
    );
    Get.lazyPut<UpdateVendorUseCase>(
      () => UpdateVendorUseCase(Get.find<VendorRepository>()),
    );

    // Cubit
    Get.lazyPut<VendorFormCubit>(
      () => VendorFormCubit(
        addVendorUseCase: Get.find<AddVendorUseCase>(),
        updateVendorUseCase: Get.find<UpdateVendorUseCase>(),
      ),
    );
  }
}
