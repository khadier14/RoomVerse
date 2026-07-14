import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:drift/drift.dart';
import 'package:riverpod/riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../core/config/app_config.dart';
import '../core/services/auth/auth_service.dart';
import '../core/services/storage/storage_service.dart';
import '../core/services/network/network_service.dart';
import '../core/services/ar/ar_service.dart';
import '../core/services/ai/ai_service.dart';
import '../core/services/notification/notification_service.dart';
import '../core/services/analytics/analytics_service.dart';
import '../core/services/cache/cache_service.dart';
import '../core/services/media/media_service.dart';
import '../core/services/location/location_service.dart';
import '../core/services/biometric/biometric_service.dart';
import '../core/services/connectivity/connectivity_service.dart';
import '../data/datasources/remote/api_client.dart';
import '../data/datasources/remote/supabase_client.dart';
import '../data/datasources/local/local_database.dart';
import '../data/datasources/local/hive_storage.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/room_repository_impl.dart';
import '../data/repositories/project_repository_impl.dart';
import '../data/repositories/design_repository_impl.dart';
import '../data/repositories/social_repository_impl.dart';
import '../data/repositories/profile_repository_impl.dart';
import '../data/repositories/marketplace_repository_impl.dart';
import '../data/repositories/chat_repository_impl.dart';
import '../data/repositories/challenge_repository_impl.dart';
import '../data/repositories/notification_repository_impl.dart';
import '../data/repositories/admin_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/room_repository.dart';
import '../domain/repositories/project_repository.dart';
import '../domain/repositories/design_repository.dart';
import '../domain/repositories/social_repository.dart';
import '../domain/repositories/profile_repository.dart';
import '../domain/repositories/marketplace_repository.dart';
import '../domain/repositories/chat_repository.dart';
import '../domain/repositories/challenge_repository.dart';
import '../domain/repositories/notification_repository.dart';
import '../domain/repositories/admin_repository.dart';
import '../domain/usecases/auth/login_usecase.dart';
import '../domain/usecases/auth/register_usecase.dart';
import '../domain/usecases/auth/logout_usecase.dart';
import '../domain/usecases/auth/refresh_token_usecase.dart';
import '../domain/usecases/auth/send_otp_usecase.dart';
import '../domain/usecases/auth/verify_otp_usecase.dart';
import '../domain/usecases/auth/reset_password_usecase.dart';
import '../domain/usecases/room/scan_room_usecase.dart';
import '../domain/usecases/room/process_scan_usecase.dart';
import '../domain/usecases/room/get_room_usecase.dart';
import '../domain/usecases/room/save_room_usecase.dart';
import '../domain/usecases/room/export_room_usecase.dart';
import '../domain/usecases/design/generate_design_usecase.dart';
import '../domain/usecases/design/optimize_layout_usecase.dart';
import '../domain/usecases/design/apply_theme_usecase.dart';
import '../domain/usecases/design/preview_paint_usecase.dart';
import '../domain/usecases/design/preview_wallpaper_usecase.dart';
import '../domain/usecases/design/project_image_usecase.dart';
import '../domain/usecases/design/get_furniture_catalog_usecase.dart';
import '../domain/usecases/design/place_furniture_usecase.dart';
import '../domain/usecases/design/simulate_lighting_usecase.dart';
import '../domain/usecases/design/chat_with_ai_usecase.dart';
import '../domain/usecases/project/create_project_usecase.dart';
import '../domain/usecases/project/get_projects_usecase.dart';
import '../domain/usecases/project/update_project_usecase.dart';
import '../domain/usecases/project/delete_project_usecase.dart';
import '../domain/usecases/project/duplicate_project_usecase.dart';
import '../domain/usecases/project/export_project_usecase.dart';
import '../domain/usecases/social/create_post_usecase.dart';
import '../domain/usecases/social/get_feed_usecase.dart';
import '../domain/usecases/social/like_post_usecase.dart';
import '../domain/usecases/social/comment_post_usecase.dart';
import '../domain/usecases/social/share_post_usecase.dart';
import '../domain/usecases/social/follow_user_usecase.dart';
import '../domain/usecases/social/get_explore_usecase.dart';
import '../domain/usecases/social/remix_design_usecase.dart';
import '../domain/usecases/profile/get_profile_usecase.dart';
import '../domain/usecases/profile/update_profile_usecase.dart';
import '../domain/usecases/profile/get_followers_usecase.dart';
import '../domain/usecases/profile/get_following_usecase.dart';
import '../domain/usecases/profile/get_saved_designs_usecase.dart';
import '../domain/usecases/profile/get_achievements_usecase.dart';
import '../domain/usecases/marketplace/get_marketplace_items_usecase.dart';
import '../domain/usecases/marketplace/purchase_item_usecase.dart';
import '../domain/usecases/marketplace/list_item_usecase.dart';
import '../domain/usecases/chat/send_message_usecase.dart';
import '../domain/usecases/chat/get_conversations_usecase.dart';
import '../domain/usecases/chat/get_messages_usecase.dart';
import '../domain/usecases/challenge/get_challenges_usecase.dart';
import '../domain/usecases/challenge/join_challenge_usecase.dart';
import '../domain/usecases/challenge/submit_entry_usecase.dart';
import '../domain/usecases/notification/get_notifications_usecase.dart';
import '../domain/usecases/notification/mark_read_usecase.dart';
import '../domain/usecases/admin/get_users_usecase.dart';
import '../domain/usecases/admin/moderate_content_usecase.dart';
import '../domain/usecases/admin/get_analytics_usecase.dart';

final getIt = GetIt.instance;

@InjectableInit()
Future<void> initializeDependencies() async {
  await _registerCoreServices();
  await _registerDataSources();
  await _registerRepositories();
  await _registerUseCases();
  await _registerPresentation();
}

Future<void> _registerCoreServices() async {
  // External dependencies
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);
  
  await Hive.initFlutter();
  getIt.registerSingleton<HiveInterface>(Hive);
  
  final connectivity = Connectivity();
  getIt.registerSingleton<Connectivity>(connectivity);
  
  // Supabase
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );
  getIt.registerSingleton<SupabaseClient>(Supabase.instance.client);
  
  // Dio
  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 60),
    headers: {'Content-Type': 'application/json'},
  ));
  
  if (AppConfig.isDebug) {
    dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
    ));
  }
  
  getIt.registerSingleton<Dio>(dio);
  
  // Core Services
  getIt.registerLazySingleton<AuthService>(() => AuthServiceImpl());
  getIt.registerLazySingleton<StorageService>(() => StorageServiceImpl());
  getIt.registerLazySingleton<NetworkService>(() => NetworkServiceImpl());
  getIt.registerLazySingleton<ARService>(() => ARServiceImpl());
  getIt.registerLazySingleton<AIService>(() => AIServiceImpl());
  getIt.registerLazySingleton<NotificationService>(() => NotificationServiceImpl());
  getIt.registerLazySingleton<AnalyticsService>(() => AnalyticsServiceImpl());
  getIt.registerLazySingleton<CacheService>(() => CacheServiceImpl());
  getIt.registerLazySingleton<MediaService>(() => MediaServiceImpl());
  getIt.registerLazySingleton<LocationService>(() => LocationServiceImpl());
  getIt.registerLazySingleton<BiometricService>(() => BiometricServiceImpl());
  getIt.registerLazySingleton<ConnectivityService>(() => ConnectivityServiceImpl());
}

Future<void> _registerDataSources() async {
  getIt.registerLazySingleton<ApiClient>(() => ApiClient(getIt<Dio>()));
  getIt.registerLazySingleton<SupabaseDataSource>(() => SupabaseDataSourceImpl());
  getIt.registerLazySingleton<LocalDatabase>(() => LocalDatabase());
  getIt.registerLazySingleton<HiveStorage>(() => HiveStorageImpl());
}

Future<void> _registerRepositories() async {
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt<SupabaseDataSource>(),
      localDataSource: getIt<HiveStorage>(),
      authService: getIt<AuthService>(),
    ),
  );
  
  getIt.registerLazySingleton<RoomRepository>(
    () => RoomRepositoryImpl(
      remoteDataSource: getIt<ApiClient>(),
      localDataSource: getIt<LocalDatabase>(),
      arService: getIt<ARService>(),
      aiService: getIt<AIService>(),
    ),
  );
  
  getIt.registerLazySingleton<ProjectRepository>(
    () => ProjectRepositoryImpl(
      remoteDataSource: getIt<ApiClient>(),
      localDataSource: getIt<LocalDatabase>(),
    ),
  );
  
  getIt.registerLazySingleton<DesignRepository>(
    () => DesignRepositoryImpl(
      remoteDataSource: getIt<ApiClient>(),
      localDataSource: getIt<LocalDatabase>(),
      aiService: getIt<AIService>(),
    ),
  );
  
  getIt.registerLazySingleton<SocialRepository>(
    () => SocialRepositoryImpl(
      remoteDataSource: getIt<ApiClient>(),
      localDataSource: getIt<LocalDatabase>(),
      realtimeClient: getIt<SupabaseClient>(),
    ),
  );
  
  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      remoteDataSource: getIt<ApiClient>(),
      localDataSource: getIt<HiveStorage>(),
    ),
  );
  
  getIt.registerLazySingleton<MarketplaceRepository>(
    () => MarketplaceRepositoryImpl(
      remoteDataSource: getIt<ApiClient>(),
      localDataSource: getIt<LocalDatabase>(),
    ),
  );
  
  getIt.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      remoteDataSource: getIt<ApiClient>(),
      realtimeClient: getIt<SupabaseClient>(),
    ),
  );
  
  getIt.registerLazySingleton<ChallengeRepository>(
    () => ChallengeRepositoryImpl(
      remoteDataSource: getIt<ApiClient>(),
    ),
  );
  
  getIt.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(
      remoteDataSource: getIt<ApiClient>(),
      notificationService: getIt<NotificationService>(),
    ),
  );
  
  getIt.registerLazySingleton<AdminRepository>(
    () => AdminRepositoryImpl(
      remoteDataSource: getIt<ApiClient>(),
    ),
  );
}

Future<void> _registerUseCases() async {
  // Auth Use Cases
  getIt.registerLazySingleton(() => LoginUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => RegisterUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => LogoutUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => RefreshTokenUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => SendOTPUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => VerifyOTPUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => ResetPasswordUseCase(getIt<AuthRepository>()));
  
  // Room Use Cases
  getIt.registerLazySingleton(() => ScanRoomUseCase(getIt<RoomRepository>()));
  getIt.registerLazySingleton(() => ProcessScanUseCase(getIt<RoomRepository>()));
  getIt.registerLazySingleton(() => GetRoomUseCase(getIt<RoomRepository>()));
  getIt.registerLazySingleton(() => SaveRoomUseCase(getIt<RoomRepository>()));
  getIt.registerLazySingleton(() => ExportRoomUseCase(getIt<RoomRepository>()));
  
  // Design Use Cases
  getIt.registerLazySingleton(() => GenerateDesignUseCase(getIt<DesignRepository>()));
  getIt.registerLazySingleton(() => OptimizeLayoutUseCase(getIt<DesignRepository>()));
  getIt.registerLazySingleton(() => ApplyThemeUseCase(getIt<DesignRepository>()));
  getIt.registerLazySingleton(() => PreviewPaintUseCase(getIt<DesignRepository>()));
  getIt.registerLazySingleton(() => PreviewWallpaperUseCase(getIt<DesignRepository>()));
  getIt.registerLazySingleton(() => ProjectImageUseCase(getIt<DesignRepository>()));
  getIt.registerLazySingleton(() => GetFurnitureCatalogUseCase(getIt<DesignRepository>()));
  getIt.registerLazySingleton(() => PlaceFurnitureUseCase(getIt<DesignRepository>()));
  getIt.registerLazySingleton(() => SimulateLightingUseCase(getIt<DesignRepository>()));
  getIt.registerLazySingleton(() => ChatWithAIUseCase(getIt<DesignRepository>()));
  
  // Project Use Cases
  getIt.registerLazySingleton(() => CreateProjectUseCase(getIt<ProjectRepository>()));
  getIt.registerLazySingleton(() => GetProjectsUseCase(getIt<ProjectRepository>()));
  getIt.registerLazySingleton(() => UpdateProjectUseCase(getIt<ProjectRepository>()));
  getIt.registerLazySingleton(() => DeleteProjectUseCase(getIt<ProjectRepository>()));
  getIt.registerLazySingleton(() => DuplicateProjectUseCase(getIt<ProjectRepository>()));
  getIt.registerLazySingleton(() => ExportProjectUseCase(getIt<ProjectRepository>()));
  
  // Social Use Cases
  getIt.registerLazySingleton(() => CreatePostUseCase(getIt<SocialRepository>()));
  getIt.registerLazySingleton(() => GetFeedUseCase(getIt<SocialRepository>()));
  getIt.registerLazySingleton(() => LikePostUseCase(getIt<SocialRepository>()));
  getIt.registerLazySingleton(() => CommentPostUseCase(getIt<SocialRepository>()));
  getIt.registerLazySingleton(() => SharePostUseCase(getIt<SocialRepository>()));
  getIt.registerLazySingleton(() => FollowUserUseCase(getIt<SocialRepository>()));
  getIt.registerLazySingleton(() => GetExploreUseCase(getIt<SocialRepository>()));
  getIt.registerLazySingleton(() => RemixDesignUseCase(getIt<SocialRepository>()));
  
  // Profile Use Cases
  getIt.registerLazySingleton(() => GetProfileUseCase(getIt<ProfileRepository>()));
  getIt.registerLazySingleton(() => UpdateProfileUseCase(getIt<ProfileRepository>()));
  getIt.registerLazySingleton(() => GetFollowersUseCase(getIt<ProfileRepository>()));
  getIt.registerLazySingleton(() => GetFollowingUseCase(getIt<ProfileRepository>()));
  getIt.registerLazySingleton(() => GetSavedDesignsUseCase(getIt<ProfileRepository>()));
  getIt.registerLazySingleton(() => GetAchievementsUseCase(getIt<ProfileRepository>()));
  
  // Marketplace Use Cases
  getIt.registerLazySingleton(() => GetMarketplaceItemsUseCase(getIt<MarketplaceRepository>()));
  getIt.registerLazySingleton(() => PurchaseItemUseCase(getIt<MarketplaceRepository>()));
  getIt.registerLazySingleton(() => ListItemUseCase(getIt<MarketplaceRepository>()));
  
  // Chat Use Cases
  getIt.registerLazySingleton(() => SendMessageUseCase(getIt<ChatRepository>()));
  getIt.registerLazySingleton(() => GetConversationsUseCase(getIt<ChatRepository>()));
  getIt.registerLazySingleton(() => GetMessagesUseCase(getIt<ChatRepository>()));
  
  // Challenge Use Cases
  getIt.registerLazySingleton(() => GetChallengesUseCase(getIt<ChallengeRepository>()));
  getIt.registerLazySingleton(() => JoinChallengeUseCase(getIt<ChallengeRepository>()));
  getIt.registerLazySingleton(() => SubmitEntryUseCase(getIt<ChallengeRepository>()));
  
  // Notification Use Cases
  getIt.registerLazySingleton(() => GetNotificationsUseCase(getIt<NotificationRepository>()));
  getIt.registerLazySingleton(() => MarkNotificationReadUseCase(getIt<NotificationRepository>()));
  
  // Admin Use Cases
  getIt.registerLazySingleton(() => GetUsersUseCase(getIt<AdminRepository>()));
  getIt.registerLazySingleton(() => ModerateContentUseCase(getIt<AdminRepository>()));
  getIt.registerLazySingleton(() => GetAnalyticsUseCase(getIt<AdminRepository>()));
}

Future<void> _registerPresentation() async {
  // Providers will be registered via riverpod_generator
}