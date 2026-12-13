import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Production-ready FullScreenService for Android and iOS
/// Handles immersive mode on Android and status bar hiding on iOS
/// Automatically restores fullscreen after app lifecycle events
class FullScreenService {
  static final FullScreenService _instance = FullScreenService._internal();
  factory FullScreenService() => _instance;
  FullScreenService._internal();

  bool _isInitialized = false;
  bool _isFullScreen = false;

  /// Initialize the fullscreen service
  /// Call this in main() before runApp()
  static Future<void> initialize() async {
    if (_instance._isInitialized) return;
    
    _instance._isInitialized = true;
    
    // Set preferred orientations
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    
    // Apply fullscreen immediately
    await _instance.enterFullScreen();
  }

  /// Enter fullscreen mode
  /// Hides status bar and navigation bar on Android
  /// Hides status bar on iOS
  Future<void> enterFullScreen() async {
    if (_isFullScreen) return;
    
    if (Platform.isAndroid) {
      await _enterAndroidFullScreen();
    } else if (Platform.isIOS) {
      await _enterIOSFullScreen();
    }
    
    _isFullScreen = true;
  }

  /// Exit fullscreen mode
  /// Shows status bar and navigation bar
  Future<void> exitFullScreen() async {
    if (!_isFullScreen) return;
    
    if (Platform.isAndroid) {
      await _exitAndroidFullScreen();
    } else if (Platform.isIOS) {
      await _exitIOSFullScreen();
    }
    
    _isFullScreen = false;
  }

  /// Toggle fullscreen mode
  Future<void> toggleFullScreen() async {
    if (_isFullScreen) {
      await exitFullScreen();
    } else {
      await enterFullScreen();
    }
  }

  /// Check if currently in fullscreen mode
  bool get isFullScreen => _isFullScreen;

  // Android-specific implementations
  Future<void> _enterAndroidFullScreen() async {
    // Use SystemUiMode.immersiveSticky for Android 4.4+ (API 19+)
    // This mode hides both status bar and navigation bar
    // Sticky means the bars will temporarily reappear when swiped from edge
    // but will hide again automatically
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
      overlays: [], // Remove all overlays
    );
    
    // Additional system UI flags for maximum compatibility
    // This provides fallback for older Android versions
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    );
  }

  Future<void> _exitAndroidFullScreen() async {
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: SystemUiOverlay.values,
    );
  }

  // iOS-specific implementations
  Future<void> _enterIOSFullScreen() async {
    // Hide status bar on iOS
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: [], // Remove status bar overlay
    );
    
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
  }

  Future<void> _exitIOSFullScreen() async {
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: SystemUiOverlay.values,
    );
  }

  /// Restore fullscreen mode
  /// Call this after app resume, screen rotation, or navigation changes
  Future<void> restoreFullScreen() async {
    if (_isFullScreen) {
      await enterFullScreen();
    }
  }

  /// Dispose the service
  void dispose() {
    _isInitialized = false;
    _isFullScreen = false;
  }
}

/// Widget wrapper that automatically manages fullscreen mode
/// Use this as a wrapper around your main app widget
class FullScreenWrapper extends StatefulWidget {
  final Widget child;
  final bool enabled;

  const FullScreenWrapper({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  State<FullScreenWrapper> createState() => _FullScreenWrapperState();
}

class _FullScreenWrapperState extends State<FullScreenWrapper>
    with WidgetsBindingObserver {
  final FullScreenService _fullScreenService = FullScreenService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    if (widget.enabled) {
      _fullScreenService.enterFullScreen();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    // Restore fullscreen when app resumes
    if (state == AppLifecycleState.resumed && widget.enabled) {
      _fullScreenService.restoreFullScreen();
    }
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    // Restore fullscreen after screen rotation or configuration change
    if (widget.enabled) {
      _fullScreenService.restoreFullScreen();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
