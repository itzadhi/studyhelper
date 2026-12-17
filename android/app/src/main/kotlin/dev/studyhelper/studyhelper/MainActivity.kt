package dev.studyhelper.studyhelper

import dev.studyhelper.studyhelper.bridge.StudyHelperHostApi
import dev.studyhelper.studyhelper.bridge.StudyHelperHostApiImpl
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        StudyHelperHostApi.setUp(
            flutterEngine.dartExecutor.binaryMessenger,
            StudyHelperHostApiImpl(this),
        )
    }
}
