enum SaveFormat {
  mp4,
  m4a;

  static const SaveFormat defaultFormat = SaveFormat.mp4;

  String toValue() {
    switch (this) {
      case SaveFormat.mp4:
        return 'mp4';
      case SaveFormat.m4a:
        return 'm4a';
    }
  }

  static SaveFormat fromValue(String value) {
    switch (value) {
      case 'm4a':
        return SaveFormat.m4a;
      case 'mp4':
      default:
        return SaveFormat.mp4;
    }
  }
}
