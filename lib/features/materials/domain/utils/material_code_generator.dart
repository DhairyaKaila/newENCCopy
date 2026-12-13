class MaterialCodeGenerator {
  const MaterialCodeGenerator._();

  static String generate(String materialName) {
    final trimmed = materialName.trim();
    if (trimmed.isEmpty) {
      return '';
    }

    final words = trimmed
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList(growable: false);

    String prefix;
    if (words.length >= 2) {
      prefix = words
          .take(3)
          .map((word) => word.substring(0, 1).toUpperCase())
          .join();
    } else {
      final cleaned = trimmed.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
      prefix = cleaned.length >= 3
          ? cleaned.substring(0, 3).toUpperCase()
          : cleaned.toUpperCase().padRight(3, 'X');
    }

    final suffix = DateTime.now().millisecondsSinceEpoch
        .remainder(1000)
        .toString()
        .padLeft(3, '0');

    return 'MAT$prefix$suffix';
  }
}
