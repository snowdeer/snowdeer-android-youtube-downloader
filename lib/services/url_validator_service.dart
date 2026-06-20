class UrlValidatorService {
  static final RegExp _youtubeWatchPattern = RegExp(
    r'^https?://(www\.|m\.)?youtube\.com/watch\?.*v=[a-zA-Z0-9_-]{11}',
  );
  static final RegExp _youtubeShortPattern = RegExp(
    r'^https?://youtu\.be/[a-zA-Z0-9_-]{11}',
  );
  static final RegExp _youtubeShortsPattern = RegExp(
    r'^https?://(www\.)?youtube\.com/shorts/[a-zA-Z0-9_-]{11}',
  );
  static final RegExp _playlistPattern = RegExp(
    r'youtube\.com/playlist\?',
  );

  bool isValid(String url) {
    if (url.trim().isEmpty) return false;
    if (isPlaylist(url)) return false;
    return _youtubeWatchPattern.hasMatch(url) ||
        _youtubeShortPattern.hasMatch(url) ||
        _youtubeShortsPattern.hasMatch(url);
  }

  bool isPlaylist(String url) {
    return _playlistPattern.hasMatch(url);
  }
}
