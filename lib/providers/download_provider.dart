import 'dart:async';
import 'package:flutter/material.dart';
import '../models/download_progress.dart';
import '../models/download_request.dart';
import '../models/save_format.dart';
import '../services/download_service.dart';

class DownloadProvider extends ChangeNotifier {
  final DownloadService _service;

  DownloadProgress _progress = const DownloadProgress.initial();
  SaveFormat _selectedFormat = SaveFormat.defaultFormat;
  StreamSubscription<DownloadProgress>? _progressSubscription;

  DownloadProvider({DownloadService? service})
      : _service = service ?? DownloadService();

  DownloadProgress get progress => _progress;
  SaveFormat get selectedFormat => _selectedFormat;

  void updateFormat(SaveFormat format) {
    _selectedFormat = format;
    notifyListeners();
  }

  Future<void> startDownload(String url) async {
    final request = DownloadRequest(url: url, format: _selectedFormat);

    await _progressSubscription?.cancel();
    _progressSubscription = _service.progressStream.listen(
      (progress) {
        _progress = progress;
        notifyListeners();
      },
      onError: (_) {
        _progress = DownloadProgress.fromMap({
          'status': 'error',
          'percentage': 0.0,
          'errorMessage': '다운로드 중 오류가 발생했습니다. 다시 시도해 주세요.',
          'savedPath': null,
        });
        notifyListeners();
      },
    );

    await _service.startDownload(request);
  }

  Future<void> cancelDownload() async {
    await _service.cancelDownload();
  }

  Future<bool> checkFileExists(String fileName) async {
    return _service.checkFileExists(fileName);
  }

  void resetProgress() {
    _progress = const DownloadProgress.initial();
    notifyListeners();
  }

  @override
  void dispose() {
    _progressSubscription?.cancel();
    super.dispose();
  }
}
