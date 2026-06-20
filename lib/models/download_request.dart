import 'save_format.dart';

class DownloadRequest {
  final String url;
  final SaveFormat format;
  final DateTime requestedAt;

  DownloadRequest({
    required this.url,
    required this.format,
    DateTime? requestedAt,
  }) : requestedAt = requestedAt ?? DateTime.now();

  Map<String, String> toMap() {
    return {
      'url': url,
      'format': format.toValue(),
    };
  }
}
