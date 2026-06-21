/// Convenience extensions on [String].
extension StringExtensions on String {
  /// Capitalizes the first letter of the string.
  String get capitalize =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  /// Converts snake_case or kebab-case to Title Case.
  String get toTitleCase => split(RegExp(r'[_\-\s]'))
      .map((w) => w.capitalize)
      .join(' ');

  /// Returns true if the string is a valid URL.
  bool get isUrl => Uri.tryParse(this)?.hasAbsolutePath ?? false;
}

/// Convenience extensions on nullable [String].
extension NullableStringExtensions on String? {
  bool get isNullOrEmpty => this == null || this!.isEmpty;
}
