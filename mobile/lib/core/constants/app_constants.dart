import 'package:flutter/material.dart';

class AppConstants {
  // App info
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
  
  // Supabase
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://your-project.supabase.co',
  );
  
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'your-anon-key',
  );
  
  // Feature Flags
  static const bool enableAR = bool.fromEnvironment('ENABLE_AR', defaultValue: true);
  static const bool enableAI = bool.fromEnvironment('ENABLE_AI', defaultValue: true);
  static const bool enableSocial = bool.fromEnvironment('ENABLE_SOCIAL', defaultValue: true);
  static const bool enableMarketplace = bool.fromEnvironment('ENABLE_MARKETPLACE', defaultValue: true);
  static const bool enableAnalytics = bool.fromEnvironment('ENABLE_ANALYTICS', defaultValue: true);
  static const bool enableCrashlytics = bool.fromEnvironment('ENABLE_CRASHLYTICS', defaultValue: true);
  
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
  
  // Storage Keys
  static const String themeModeKey = 'theme_mode';
  static const String languageKey = 'language';
  static const String onboardingCompletedKey = 'onboarding_completed';
  static const String userPreferencesKey = 'user_preferences';
  static const String scanCacheKey = 'scan_cache';
  static const String offlineProjectsKey = 'offline_projects';
  
  // Animations
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationMedium = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
  
  // Dimensions
  static const double minTapTarget = 48.0;
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double extraLargePadding = 32.0;
  
  // Border Radius
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusXLarge = 24.0;
  static const double borderRadiusCircular = 999.0;
  
  // Elevations
  static const double elevationLow = 1.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;
  
  // Debug
  static const bool isDebug = true;
}