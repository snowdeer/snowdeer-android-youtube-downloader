"""yt-dlp 기반 YouTube 다운로더 모듈"""
import threading
import os

SUPPORTED_FORMATS = ['mp4', 'm4a']

_cancel_event = threading.Event()


def download(url, format, output_path, progress_callback, cancel_event=None):
    """
    YouTube 동영상을 다운로드한다.

    Args:
        url: YouTube 동영상 URL
        format: 저장 형식 ('mp4' 또는 'm4a')
        output_path: 저장 디렉토리 경로
        progress_callback: 진행률 콜백 함수 (percentage: float)
        cancel_event: 취소 시그널 (threading.Event)

    Returns:
        str: 저장된 파일의 절대 경로

    Raises:
        ValueError: 지원하지 않는 형식
        Exception: URL이 비어있거나 다운로드 실패
    """
    if not url or not url.strip():
        raise ValueError("URL이 비어 있습니다.")

    if format not in SUPPORTED_FORMATS:
        raise ValueError(f"지원하지 않는 형식: {format}. 지원 형식: {SUPPORTED_FORMATS}")


    try:
        import yt_dlp
    except ImportError:
        raise ImportError("yt-dlp가 설치되어 있지 않습니다.")

    event = cancel_event or threading.Event()

    def _progress_hook(d):
        if event.is_set():
            raise Exception("다운로드가 취소되었습니다.")

        if d.get('status') == 'downloading':
            total = d.get('total_bytes') or d.get('total_bytes_estimate')
            downloaded = d.get('downloaded_bytes', 0)
            if total and total > 0:
                percentage = min((downloaded / total) * 100.0, 100.0)
                if progress_callback:
                    progress_callback.onProgress(percentage)

        elif d.get('status') == 'finished':
            if progress_callback:
                progress_callback.onProgress(100.0)

    # android/ios 클라이언트는 YouTube의 봇 감지를 우회해 403 오류를 방지
    extractor_args = {'youtube': {'player_client': ['android', 'ios']}}

    common_opts = {
        'outtmpl': os.path.join(output_path, '%(title)s.%(ext)s'),
        'progress_hooks': [_progress_hook],
        'quiet': True,
        'no_warnings': True,
        'extractor_args': extractor_args,
        'noplaylist': True,  # list= 파라미터가 있어도 단일 영상만 다운로드
    }

    if format == 'mp4':
        # best[ext=mp4] downloads a pre-merged single-stream MP4 (up to ~720p), no ffmpeg needed
        ydl_opts = {
            **common_opts,
            'format': 'best[ext=mp4]/best',
        }
    else:
        # Download raw audio as m4a (YouTube native AAC format, no re-encoding needed)
        ydl_opts = {
            **common_opts,
            'format': 'bestaudio[ext=m4a]/bestaudio[ext=webm]/bestaudio/best',
        }

    saved_path = [None]

    def _postprocessor_hook(d):
        if d.get('status') == 'finished':
            saved_path[0] = d.get('info_dict', {}).get('filepath') or d.get('filename')

    ydl_opts['postprocessor_hooks'] = [_postprocessor_hook]

    with yt_dlp.YoutubeDL(ydl_opts) as ydl:
        try:
            info = ydl.extract_info(url, download=True)
            if saved_path[0] is None and info:
                saved_path[0] = ydl.prepare_filename(info)
        except yt_dlp.utils.DownloadError as e:
            raise Exception(f"다운로드 실패: {str(e)}")

    return saved_path[0]


def cancel_download():
    """진행 중인 다운로드를 취소한다."""
    _cancel_event.set()


def reset_cancel():
    """취소 이벤트를 초기화한다."""
    _cancel_event.clear()
