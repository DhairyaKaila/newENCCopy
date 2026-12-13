import '../repositories/material_repository.dart';
import '../../../units/presentation/unit_master/unit_master_controller.dart';

class GetUnitsUseCase {
  final MaterialRepository repository;

  GetUnitsUseCase({required this.repository});

  Future<List<Unit>> call() async {
    return await repository.getUnits();
  }
}
