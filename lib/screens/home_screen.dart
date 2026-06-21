import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/download_progress.dart';
import '../models/save_format.dart';
import '../providers/download_provider.dart';
import '../services/url_validator_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _sharedUrlChannel =
      MethodChannel('com.snowdeer.youtube_downloader/shared_url');

  final _urlController = TextEditingController();
  final _validator = UrlValidatorService();
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initSharedUrl();
  }

  Future<void> _initSharedUrl() async {
    // 앱이 공유로 실행된 경우 초기 URL 가져오기
    final url =
        await _sharedUrlChannel.invokeMethod<String>('getInitialSharedUrl');
    if (url != null && mounted) {
      setState(() => _urlController.text = url);
    }

    // 앱이 이미 실행 중일 때 공유가 들어오는 경우
    _sharedUrlChannel.setMethodCallHandler((call) async {
      if (call.method == 'onSharedUrl' && mounted) {
        final sharedUrl = call.arguments as String?;
        if (sharedUrl != null) {
          setState(() {
            _urlController.text = sharedUrl;
            _errorMessage = null;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _onDownloadPressed(DownloadProvider provider) async {
    final url = _urlController.text.trim();

    if (url.isEmpty) {
      setState(() => _errorMessage = 'URL을 입력해 주세요.');
      return;
    }

    if (_validator.isPlaylist(url)) {
      setState(() => _errorMessage =
          '플레이리스트는 지원되지 않습니다. 단일 동영상 URL을 입력해 주세요.');
      return;
    }

    if (!_validator.isValid(url)) {
      setState(() => _errorMessage = '유효하지 않은 유튜브 URL입니다.');
      return;
    }

    setState(() => _errorMessage = null);
    await provider.startDownload(url);
  }

  Future<void> _onRetryPressed(DownloadProvider provider) async {
    provider.resetProgress();
    final url = _urlController.text.trim();
    if (url.isNotEmpty && _validator.isValid(url)) {
      await provider.startDownload(url);
    }
  }

  Future<void> _showDuplicateFileDialog(
    BuildContext context,
    DownloadProvider provider,
    String url,
  ) async {
    final overwrite = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('파일이 이미 존재합니다'),
        content: const Text('덮어쓰시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('덮어쓰기'),
          ),
        ],
      ),
    );
    if (overwrite == true) {
      await provider.startDownload(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('YouTube 다운로더'),
        centerTitle: true,
      ),
      body: Consumer<DownloadProvider>(
        builder: (context, provider, _) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _UrlInputField(
                  controller: _urlController,
                  errorMessage: _errorMessage,
                  enabled: !provider.progress.isDownloading,
                ),
                const SizedBox(height: 12),
                _FormatSelector(
                  selectedFormat: provider.selectedFormat,
                  onFormatChanged: provider.updateFormat,
                  enabled: !provider.progress.isDownloading,
                ),
                const SizedBox(height: 16),
                if (!provider.progress.isDownloading)
                  ElevatedButton(
                    onPressed: () => _onDownloadPressed(provider),
                    child: const Text('다운로드'),
                  ),
                const SizedBox(height: 16),
                _ProgressSection(
                  progress: provider.progress,
                  onCancel: () => provider.cancelDownload(),
                  onRetry: () => _onRetryPressed(provider),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _UrlInputField extends StatelessWidget {
  final TextEditingController controller;
  final String? errorMessage;
  final bool enabled;

  const _UrlInputField({
    required this.controller,
    required this.errorMessage,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: 'YouTube URL',
        hintText: 'https://www.youtube.com/watch?v=...',
        border: const OutlineInputBorder(),
        errorText: errorMessage,
      ),
      keyboardType: TextInputType.url,
    );
  }
}

class _FormatSelector extends StatelessWidget {
  final SaveFormat selectedFormat;
  final ValueChanged<SaveFormat> onFormatChanged;
  final bool enabled;

  const _FormatSelector({
    required this.selectedFormat,
    required this.onFormatChanged,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<SaveFormat>(
      segments: const [
        ButtonSegment(value: SaveFormat.mp4, label: Text('MP4')),
        ButtonSegment(value: SaveFormat.m4a, label: Text('M4A')),
      ],
      selected: {selectedFormat},
      onSelectionChanged: enabled
          ? (selection) => onFormatChanged(selection.first)
          : null,
    );
  }
}

class _ProgressSection extends StatelessWidget {
  final DownloadProgress progress;
  final VoidCallback onCancel;
  final VoidCallback onRetry;

  const _ProgressSection({
    required this.progress,
    required this.onCancel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (progress.isPending) return const SizedBox.shrink();

    return Column(
      children: [
        if (progress.isDownloading) ...[
          LinearProgressIndicator(value: progress.percentage / 100.0),
          const SizedBox(height: 8),
          Text(
            '${progress.percentage.toStringAsFixed(1)}%',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: onCancel,
            child: const Text('취소'),
          ),
        ],
        if (progress.isCompleted) ...[
          const Icon(Icons.check_circle, color: Colors.green, size: 48),
          const SizedBox(height: 8),
          const Text('다운로드 완료!'),
          if (progress.savedPath != null)
            Text(
              progress.savedPath!,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
        ],
        if (progress.hasError) ...[
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const SizedBox(height: 8),
          Text(
            progress.errorMessage ?? '오류가 발생했습니다.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('재시도'),
          ),
        ],
        if (progress.isCancelled)
          const Text('다운로드가 취소되었습니다.'),
      ],
    );
  }
}
