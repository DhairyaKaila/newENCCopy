import 'package:get/get.dart';
import 'package:enc/features/auth/presentation/login/login_screen.dart';
import 'package:enc/features/auth/presentation/login/login_binding.dart';
import 'package:enc/features/auth/presentation/signup/signup_screen.dart';
import 'package:enc/features/auth/presentation/signup/signup_binding.dart';
import 'package:enc/features/home/presentation/home_screen.dart';
import 'package:enc/features/home/presentation/home_binding.dart';
import 'package:enc/features/profile/presentation/profile_screen.dart';
import 'package:enc/features/profile/presentation/profile_binding.dart';
import 'package:enc/features/sites/presentation/add_site/add_site_screen.dart';
import 'package:enc/features/sites/presentation/add_site/add_site_binding.dart';
import 'package:enc/features/sites/presentation/site_entries/site_entries_screen.dart';
import 'package:enc/features/sites/presentation/site_entries/site_entries_binding.dart';
import 'package:enc/features/sites/presentation/site_detail/site_detail_screen.dart';
import 'package:enc/features/sites/presentation/site_detail/site_detail_binding.dart';
import 'package:enc/features/materials/presentation/add_material/add_material_screen.dart';
import 'package:enc/features/materials/presentation/add_material/add_material_binding.dart';
import 'package:enc/features/materials/presentation/material_master/material_master_screen.dart';
import 'package:enc/features/materials/presentation/material_master/material_master_binding.dart';
import 'package:enc/features/materials/presentation/add_material_receipt/add_material_receipt_screen.dart';
import 'package:enc/features/materials/presentation/add_material_receipt/add_material_receipt_binding.dart';
import 'package:enc/features/materials/presentation/material_cost_analysis/material_cost_analysis_screen.dart';
import 'package:enc/features/materials/presentation/material_cost_analysis/material_cost_analysis_binding.dart';
import 'package:enc/features/materials/presentation/vendor_wise_analysis/vendor_wise_material_analysis_screen.dart';
import 'package:enc/features/materials/presentation/vendor_wise_analysis/vendor_wise_material_analysis_binding.dart';
import 'package:enc/features/materials/presentation/date_range_analysis/material_date_range_analysis_screen.dart';
import 'package:enc/features/materials/presentation/date_range_analysis/material_date_range_analysis_binding.dart';
import 'package:enc/features/vendors/presentation/add_vendor/add_vendor_screen.dart';
import 'package:enc/features/vendors/presentation/add_vendor/add_vendor_binding.dart';
import 'package:enc/features/vendors/presentation/vendor_master/vendor_master_screen.dart';
import 'package:enc/features/vendors/presentation/vendor_master/vendor_master_binding.dart';
import 'package:enc/features/units/presentation/add_unit/add_unit_screen.dart';
import 'package:enc/features/units/presentation/add_unit/add_unit_binding.dart';
import 'package:enc/features/units/presentation/unit_master/unit_master_screen.dart';
import 'package:enc/features/units/presentation/unit_master/unit_master_binding.dart';
import 'package:enc/features/work_types/presentation/add_work_type/add_work_type_screen.dart';
import 'package:enc/features/work_types/presentation/add_work_type/add_work_type_binding.dart';
import 'package:enc/features/work_types/presentation/work_type_master/work_type_master_screen.dart';
import 'package:enc/features/work_types/presentation/work_type_master/work_type_master_binding.dart';
import 'package:enc/features/users/presentation/add_user/add_user_screen.dart';
import 'package:enc/features/users/presentation/add_user/add_user_binding.dart';
import 'package:enc/features/users/presentation/manage_user/manage_user_screen.dart';
import 'package:enc/features/users/presentation/manage_user/manage_user_binding.dart';
import 'package:enc/features/master_data/presentation/manage_master_data/manage_master_data_screen.dart';
import 'package:enc/features/master_data/presentation/manage_master_data/manage_master_data_binding.dart';
import 'package:enc/features/master_data/presentation/payment_config/payment_config_screen.dart';
import 'package:enc/features/master_data/presentation/payment_config/payment_config_binding.dart';
import 'package:enc/features/transfers/presentation/approve_transfer/approve_transfer_screen.dart';
import 'package:enc/features/transfers/presentation/approve_transfer/approve_transfer_binding.dart';
import 'package:enc/features/transfers/presentation/sent_request/sent_request_screen.dart';
import 'package:enc/features/transfers/presentation/sent_request/sent_request_binding.dart';
import 'package:enc/features/reports/presentation/analysis/analysis_screen.dart';
import 'package:enc/features/reports/presentation/analysis/analysis_binding.dart';
import 'package:enc/features/reports/presentation/view_all_reports/view_all_reports_screen.dart';
import 'package:enc/features/reports/presentation/view_all_reports/view_all_reports_binding.dart';
import 'package:enc/features/home/domain/models/site_data.dart';

class AppPages {
  static String INITIAL = '/login';

  static final routes = [
    GetPage(name: '/login', page: () => LoginScreen(), binding: LoginBinding()),
    GetPage(name: '/signup', page: () => SignupScreen(), binding: SignupBinding()),
    GetPage(name: '/home', page: () => HomeScreen(), binding: HomeBinding()),
    GetPage(name: '/profile', page: () => const ProfileScreen(), binding: ProfileBinding()),
    GetPage(name: '/add-site', page: () => const AddSiteScreen(), binding: AddSiteBinding()),
    GetPage(name: '/site-entries', page: () => SiteEntriesScreen(site: Get.arguments as SiteData), binding: SiteEntriesBinding()),
    GetPage(name: '/site-detail', page: () => SiteDetailScreen(site: Get.arguments as SiteData), binding: SiteDetailBinding()),
    GetPage(name: '/add-material-receipt', page: () => AddMaterialReceiptScreen(site: Get.arguments as SiteData), binding: AddMaterialReceiptBinding()),
    GetPage(name: '/analysis', page: () => const AnalysisScreen(), binding: AnalysisBinding()),
    GetPage(name: '/material-master', page: () => const MaterialMasterScreen(), binding: MaterialMasterBinding()),
    GetPage(name: '/vendor-master', page: () => const VendorMasterScreen(), binding: VendorMasterBinding()),
    GetPage(name: '/unit-master', page: () => const UnitMasterScreen(), binding: UnitMasterBinding()),
    GetPage(name: '/work-type-master', page: () => const WorkTypeMasterScreen(), binding: WorkTypeMasterBinding()),
    GetPage(name: '/payment-config', page: () => const PaymentConfigScreen(), binding: PaymentConfigBinding()),
    GetPage(name: '/add-material', page: () => const AddMaterialScreen(), binding: AddMaterialBinding()),
    GetPage(name: '/add-vendor', page: () => const AddVendorScreen(), binding: AddVendorBinding()),
    GetPage(name: '/add-unit', page: () => const AddUnitScreen(), binding: AddUnitBinding()),
    GetPage(name: '/add-work-type', page: () => const AddWorkTypeScreen(), binding: AddWorkTypeBinding()),
    GetPage(name: '/add-user', page: () => const AddUserScreen(), binding: AddUserBinding()),
    GetPage(name: '/manage-user', page: () => const ManageUserScreen(), binding: ManageUserBinding()),
    GetPage(name: '/approve-transfer', page: () => const ApproveTransferScreen(), binding: ApproveTransferBinding()),
    GetPage(name: '/sent-request', page: () => const SentRequestScreen(), binding: SentRequestBinding()),
    GetPage(name: '/view-all-reports', page: () => const ViewAllReportsScreen(), binding: ViewAllReportsBinding()),
    GetPage(name: '/material-cost-analysis', page: () => const MaterialCostAnalysisScreen(), binding: MaterialCostAnalysisBinding()),
    GetPage(name: '/vendor-wise-analysis', page: () => const VendorWiseMaterialAnalysisScreen(), binding: VendorWiseMaterialAnalysisBinding()),
    GetPage(name: '/date-range-analysis', page: () => const MaterialDateRangeAnalysisScreen(), binding: MaterialDateRangeAnalysisBinding()),
  ];
}
