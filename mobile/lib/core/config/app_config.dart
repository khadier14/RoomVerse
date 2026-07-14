import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static const String appName = 'RoomVerse AI';
  static const String version = '1.0.0';
  static const String buildNumber = '1';
  
  // API Configuration
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.roomverse.ai/v1',
  );
  
  static const String wsUrl = String.fromEnvironment(
    'WS_BASE_URL',
    defaultValue: 'wss://api.roomverse.ai/ws',
  );
  
  // Supabase Configuration
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://your-project.supabase.co',
  );
  
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'your-anon-key',
  );
  
  // AI Services
  static const String aiServiceUrl = String.fromEnvironment(
    'AI_SERVICE_URL',
    defaultValue: 'https://ai.roomverse.ai',
  );
  
  static const String arServiceUrl = String.fromEnvironment(
    'AR_SERVICE_URL',
    defaultValue: 'https://ar.roomverse.ai',
  );
  
  // Feature Flags
  static const bool enableAR = bool.fromEnvironment('ENABLE_AR', defaultValue: true);
  static const bool enableAI = bool.fromEnvironment('ENABLE_AI', defaultValue: true);
  static const bool enableSocial = bool.fromEnvironment('ENABLE_SOCIAL', defaultValue: true);
  static const bool enableMarketplace = bool.fromEnvironment('ENABLE_MARKETPLACE', defaultValue: true);
  static const bool enableAnalytics = bool.fromEnvironment('ENABLE_ANALYTICS', defaultValue: true);
  static const bool enableCrashlytics = bool.fromEnvironment('ENABLE_CRASHLYTICS', defaultValue: true);
  
  // Storage Keys
  static const String themeModeKey = 'theme_mode';
  static const String languageKey = 'language';
  static const String onboardingCompletedKey = 'onboarding_completed';
  static const String userPreferencesKey = 'user_preferences';
  static const String scanCacheKey = 'scan_cache';
  static const String offlineProjectsKey = 'offline_projects';
  
  // Scan Configuration
  static const int maxScanDurationSeconds = 300;
  static const int minScanFrames = 50;
  static const double minRoomAreaM2 = 2.0;
  static const double maxRoomAreaM2 = 200.0;
  
  // AR Configuration
  static const double arPlaneDetectionConfidence = 0.7;
  static const int arMaxAnchors = 100;
  static const bool arEnableLightEstimation = true;
  static const bool arEnablePlaneDetection = true;
  
  // AI Configuration
  static const int aiMaxRetries = 3;
  static const Duration aiRequestTimeout = Duration(seconds: 60);
  static const int aiBatchSize = 4;
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Cache
  static const Duration cacheExpiration = Duration(days: 7);
  static const int maxCacheSizeMB = 500;
  
  // Localization
  static const List<Locale> supportedLocales = [
    Locale('en', 'US'),
    Locale('es', 'ES'),
    Locale('fr', 'FR'),
    Locale('de', 'DE'),
    Locale('ja', 'JP'),
    Locale('ko', 'KR'),
    Locale('zh', 'CN'),
  ];
  
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
  }
  
  static SharedPreferences? _prefs;
  
  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw StateError('AppConfig not initialized. Call AppConfig.initialize() first.');
    }
    return _prefs!;
  }
  
  static bool get isDebug => kDebugMode;
  static bool get isRelease => kReleaseMode;
  static bool get isProfile => kProfileMode;
}