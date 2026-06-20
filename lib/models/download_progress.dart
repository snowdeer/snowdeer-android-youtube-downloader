enum DownloadStatus {
  pending,
  downloading,
  completed,
  error,
  cancelled;

  static DownloadStatus fromValue(String value) {
    switch (value) {
      case 'downloading':
        return DownloadStatus.downloading;
      case 'completed':
        return DownloadStatus.completed;
      case 'error':
        return DownloadStatus.error;
      case 'cancelled':
        return DownloadStatus.cancelled;
      case 'pending':
      default:
        return DownloadStatus.pending;
    }
  }
}

class DownloadProgress {
  final DownloadStatus status;
  final double percentage;
  final String? errorMessage;
  final String? savedPath;

  const DownloadProgress({
    required this.status,
    required this.percentage,
    this.errorMessage,
    this.savedPath,
  });

  const DownloadProgress.initial()
      : status = DownloadStatus.pending,
        percentage = 0.0,
        errorMessage = null,
        savedPath = null;

  factory DownloadProgress.fromMap(Map<dynamic, dynamic> map) {
    return DownloadProgress(
      status: DownloadStatus.fromValue(map['status'] as String? ?? 'pending'),
      percentage: (map['percentage'] as num?)?.toDouble() ?? 0.0,
      errorMessage: map['errorMessage'] as String?,
      savedPath: map['savedPath'] as String?,
    );
  }

  bool get isDownloading => status == DownloadStatus.downloading;
  bool get isCompleted => status == DownloadStatus.completed;
  bool get hasError => status == DownloadStatus.error;
  bool get isCancelled => status == DownloadStatus.cancelled;
  bool get isPending => status == DownloadStatus.pending;
}
