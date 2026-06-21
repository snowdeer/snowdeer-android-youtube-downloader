# Chaquopy: Python에서 호출되는 Java/Kotlin 인터페이스는 난독화하면 안 됨
-keep interface com.snowdeer.snowdeer_youtube_downloader.ProgressCallback {
    void onProgress(double);
}
