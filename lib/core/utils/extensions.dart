extension StringX on String {
  String get capitalize =>
      split('-')
          .where((w) => w.isNotEmpty)
          .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ');

  int get idFromUrl {
    final segments = Uri.parse(this).pathSegments.where((s) => s.isNotEmpty);
    return int.parse(segments.last);
  }
}

// Get Dex Number
extension IntX on int {
  String get dexNumber => '#${toString().padLeft(3, '0')}';
}
