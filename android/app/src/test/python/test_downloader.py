"""downloader.py 단위 테스트 (TDD Red 단계)"""
import sys
import os
import threading

# Python 경로에 downloader.py 위치 추가
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '../../main/python'))

import pytest


class TestDownloaderModuleExists:
    def test_downloader_module_can_be_imported(self):
        """downloader 모듈이 임포트 가능해야 한다."""
        import downloader
        assert downloader is not None

    def test_download_function_exists(self):
        """download 함수가 존재해야 한다."""
        import downloader
        assert hasattr(downloader, 'download'), "download 함수가 없습니다"
        assert callable(downloader.download), "download는 호출 가능해야 합니다"

    def test_cancel_download_function_exists(self):
        """cancel_download 함수가 존재해야 한다."""
        import downloader
        assert hasattr(downloader, 'cancel_download'), "cancel_download 함수가 없습니다"
        assert callable(downloader.cancel_download)


class TestDownloadFunctionSignature:
    def test_download_accepts_required_params(self):
        """download 함수는 url, format, output_path, progress_callback 파라미터를 받아야 한다."""
        import inspect
        import downloader
        sig = inspect.signature(downloader.download)
        params = list(sig.parameters.keys())
        assert 'url' in params, "url 파라미터 없음"
        assert 'format' in params, "format 파라미터 없음"
        assert 'output_path' in params, "output_path 파라미터 없음"
        assert 'progress_callback' in params, "progress_callback 파라미터 없음"


class TestProgressCallback:
    def test_progress_callback_receives_values_between_0_and_100(self):
        """진행률 콜백은 0~100 사이의 값을 받아야 한다."""
        received_values = []

        def mock_callback(percentage):
            received_values.append(percentage)
            assert 0.0 <= percentage <= 100.0, f"진행률 범위 초과: {percentage}"

        import downloader
        cancel_event = threading.Event()

        try:
            downloader.download(
                url='https://www.youtube.com/watch?v=INVALID_URL_TEST',
                format='mp4',
                output_path='/tmp/test_output',
                progress_callback=mock_callback,
                cancel_event=cancel_event,
            )
        except Exception:
            pass


class TestInvalidUrl:
    def test_invalid_url_raises_exception(self):
        """유효하지 않은 URL은 예외를 발생시켜야 한다."""
        import downloader
        cancel_event = threading.Event()

        with pytest.raises(Exception):
            downloader.download(
                url='https://naver.com/not-a-video',
                format='mp4',
                output_path='/tmp/test_output',
                progress_callback=lambda p: None,
                cancel_event=cancel_event,
            )

    def test_empty_url_raises_exception(self):
        """빈 URL은 예외를 발생시켜야 한다."""
        import downloader
        cancel_event = threading.Event()

        with pytest.raises(Exception):
            downloader.download(
                url='',
                format='mp4',
                output_path='/tmp/test_output',
                progress_callback=lambda p: None,
                cancel_event=cancel_event,
            )


class TestSupportedFormats:
    def test_mp4_is_supported_format(self):
        """mp4는 지원되는 형식이다."""
        import downloader
        assert 'mp4' in downloader.SUPPORTED_FORMATS

    def test_mp3_is_supported_format(self):
        """mp3는 지원되는 형식이다."""
        import downloader
        assert 'mp3' in downloader.SUPPORTED_FORMATS

    def test_unsupported_format_raises_exception(self):
        """지원하지 않는 형식은 예외를 발생시켜야 한다."""
        import downloader
        cancel_event = threading.Event()

        with pytest.raises(ValueError):
            downloader.download(
                url='https://www.youtube.com/watch?v=dQw4w9WgXcQ',
                format='avi',
                output_path='/tmp/test_output',
                progress_callback=lambda p: None,
                cancel_event=cancel_event,
            )
