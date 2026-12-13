import 'package:equatable/equatable.dart';

import '../../domain/entities/work_type.dart';

enum WorkTypeListStatus { initial, loading, success, failure }

class WorkTypeListState extends Equatable {
  const WorkTypeListState({
    this.status = WorkTypeListStatus.initial,
    this.workTypes = const <WorkType>[],
    this.searchQuery = '',
    this.errorMessage,
    this.successMessage,
    this.deletingIDs = const <int>{},
    this.isRefreshing = false,
  });

  final WorkTypeListStatus status;
  final List<WorkType> workTypes;
  final String searchQuery;
  final String? errorMessage;
  final String? successMessage;
  final Set<int> deletingIDs;
  final bool isRefreshing;

  List<WorkType> get filteredWorkTypes {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return workTypes;
    }

    return workTypes
        .where((workType) {
          final name = workType.workTypeName.toLowerCase();
          final code = workType.workTypeCode.toLowerCase();
          return name.contains(query) || code.contains(query);
        })
        .toList(growable: false);
  }

  WorkTypeListState copyWith({
    WorkTypeListStatus? status,
    List<WorkType>? workTypes,
    String? searchQuery,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? successMessage,
    bool clearSuccessMessage = false,
    Set<int>? deletingIDs,
    bool? isRefreshing,
  }) {
    return WorkTypeListState(
      status: status ?? this.status,
      workTypes: workTypes ?? this.workTypes,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccessMessage
          ? null
          : (successMessage ?? this.successMessage),
      deletingIDs: deletingIDs ?? this.deletingIDs,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    workTypes,
    searchQuery,
    errorMessage,
    successMessage,
    deletingIDs.toList(growable: false)..sort(),
    isRefreshing,
  ];
}
