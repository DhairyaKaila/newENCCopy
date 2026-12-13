class Material {
  final int materialID;
  final String materialName;
  final String materialCode;
  final String description;
  final int unitID;
  final String unitName;
  final String category;
  final bool isActive;
  final String createdDate;
  final String modifiedDate;

  Material({
    required this.materialID,
    required this.materialName,
    required this.materialCode,
    required this.description,
    required this.unitID,
    required this.unitName,
    required this.category,
    required this.isActive,
    required this.createdDate,
    required this.modifiedDate,
  });

  Material copyWith({
    int? materialID,
    String? materialName,
    String? materialCode,
    String? description,
    int? unitID,
    String? unitName,
    String? category,
    bool? isActive,
    String? createdDate,
    String? modifiedDate,
  }) {
    return Material(
      materialID: materialID ?? this.materialID,
      materialName: materialName ?? this.materialName,
      materialCode: materialCode ?? this.materialCode,
      description: description ?? this.description,
      unitID: unitID ?? this.unitID,
      unitName: unitName ?? this.unitName,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
      createdDate: createdDate ?? this.createdDate,
      modifiedDate: modifiedDate ?? this.modifiedDate,
    );
  }
}
