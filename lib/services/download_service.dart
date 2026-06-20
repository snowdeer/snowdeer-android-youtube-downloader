import 'package:flutter/services.dart';
import '../models/download_progress.dart';
import '../models/download_request.dart';

class DownloadService {
  static const _methodChannel = MethodChannel(
    'com.snowdeer.youtube_downloader/download',
  );
  static const _eventChannel = EventChannel(
    'com.snowdeer.youtube_downloader/progress',
  );

  Stream<DownloadProgress> get progressStream {
    return _eventChannel
        .receiveBroadcastStream()
        .map((event) => DownloadProgress.fromMap(
              Map<dynamic, dynamic>.from(event as Map),
            ));
  }

  Future<bool> startDownload(DownloadRequest request) async {
    final result = await _methodChannel.invokeMethod<bool>(
      'startDownload',
      request.toMap(),
    );
    return result ?? false;
  }

  Future<bool> cancelDownload() async {
    final result = await _methodChannel.invokeMethod<bool>('cancelDownload');
    return result ?? false;
  }

  Future<bool> checkFileExists(String fileName) async {
    final result = await _methodChannel.invokeMethod<bool>(
      'checkFileExists',
      {'fileName': fileName},
    );
    return result ?? false;
  }
}
