import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'app/routes/app_pages.dart';
import 'services/fullscreen_service.dart';
import 'core/services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize fullscreen service before app starts
  await FullScreenService.initialize();
  
  // Check authentication status
  final authService = await AuthService.getInstance();
  final isLoggedIn = await authService.isLoggedIn();
  
  // Set initial route based on auth status
  if (isLoggedIn) {
    AppPages.INITIAL = '/home';
  } else {
    AppPages.INITIAL = '/login';
  }
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _connectivitySub = Connectivity().onConnectivityChanged.listen(_onConnectivityChanged);
    _checkInitialConnectivity();
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  Future<void> _checkInitialConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    _handleConnectivity(results, isInitial: true);
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    _handleConnectivity(results);
  }

  void _handleConnectivity(List<ConnectivityResult> results, {bool isInitial = false}) {
    final hasConnection = results.any((r) => r != ConnectivityResult.none);

    if (!hasConnection && !_isOffline) {
      _isOffline = true;
      _showConnectivitySnackBar(
        'Network connection lost',
        isError: true,
      );
    } else if (hasConnection && (_isOffline || isInitial)) {
      final wasOffline = _isOffline;
      _isOffline = false;
      if (wasOffline) {
        _showConnectivitySnackBar(
          'Connected to network',
          isError: false,
        );
      }
    }
  }

  void _showConnectivitySnackBar(String message, {required bool isError}) {
    Get.snackbar(
      isError ? 'No Internet' : 'Connected',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: isError
          ? Colors.red.withValues(alpha: 0.85)
          : Colors.green.withValues(alpha: 0.85),
      colorText: Colors.white,
      margin: const EdgeInsets.only(top: 10, left: 16, right: 16),
      duration: const Duration(seconds: 3),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FullScreenWrapper(
      enabled: true,
      child: GetMaterialApp(
        title: 'ENC',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFFD700)),
          scaffoldBackgroundColor: Colors.white,
          textTheme: GoogleFonts.aBeeZeeTextTheme(),
          useMaterial3: true,
        ),
        initialRoute: AppPages.INITIAL,
        getPages: AppPages.routes,
      ),
    );
  }
}
