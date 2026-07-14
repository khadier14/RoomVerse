import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/auth/forgot_password_screen.dart';
import '../../presentation/screens/auth/verify_otp_screen.dart';
import '../../presentation/screens/auth/welcome_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/scan/scan_room_screen.dart';
import '../../presentation/screens/scan/processing_screen.dart';
import '../../presentation/screens/scan/room_detail_screen.dart';
import '../../presentation/screens/design/design_editor_screen.dart';
import '../../presentation/screens/design/ai_designer_screen.dart';
import '../../presentation/screens/design/furniture_catalog_screen.dart';
import '../../presentation/screens/design/paint_picker_screen.dart';
import '../../presentation/screens/design/wallpaper_picker_screen.dart';
import '../../presentation/screens/design/lighting_screen.dart';
import '../../presentation/screens/design/ar_preview_screen.dart';
import '../../presentation/screens/projects/projects_screen.dart';
import '../../presentation/screens/projects/project_detail_screen.dart';
import '../../presentation/screens/social/feed_screen.dart';
import '../../presentation/screens/social/explore_screen.dart';
import '../../presentation/screens/social/post_detail_screen.dart';
import '../../presentation/screens/social/create_post_screen.dart';
import '../../presentation/screens/social/profile_screen.dart';
import '../../presentation/screens/social/followers_screen.dart';
import '../../presentation/screens/social/messages_screen.dart';
import '../../presentation/screens/social/chat_screen.dart';
import '../../presentation/screens/social/challenges_screen.dart';
import '../../presentation/screens/social/challenge_detail_screen.dart';
import '../../presentation/screens/marketplace/marketplace_screen.dart';
import '../../presentation/screens/marketplace/item_detail_screen.dart';
import '../../presentation/screens/marketplace/seller_dashboard_screen.dart';
import '../../presentation/screens/profile/settings_screen.dart';
import '../../presentation/screens/profile/edit_profile_screen.dart';
import '../../presentation/screens/profile/achievements_screen.dart';
import '../../presentation/screens/profile/saved_designs_screen.dart';
import '../../presentation/screens/admin/admin_dashboard_screen.dart';
import '../../presentation/screens/admin/user_management_screen.dart';
import '../../presentation/screens/admin/content_moderation_screen.dart';
import '../../presentation/screens/admin/analytics_screen.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  return GoRouter(
    initialLocation: '/welcome',
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/verify-otp',
        name: 'verifyOtp',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'] ?? '';
          final type = state.uri.queryParameters['type'] ?? 'email';
          return VerifyOtpScreen(email: email, type: type);
        },
      ),
      ShellRoute(
        builder: (context, state, child) => HomeScreen(child: child),
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            builder: (context, state) => const HomeTabScreen(),
          ),
          GoRoute(
            path: '/scan',
            name: 'scan',
            builder: (context, state) => const ScanRoomScreen(),
            routes: [
              GoRoute(
                path: 'processing',
                name: 'scanProcessing',
                builder: (context, state) {
                  final scanId = state.uri.queryParameters['scanId'] ?? '';
                  return ProcessingScreen(scanId: scanId);
                },
              ),
              GoRoute(
                path: 'detail',
                name: 'roomDetail',
                builder: (context, state) {
                  final roomId = state.uri.queryParameters['roomId'] ?? '';
                  return RoomDetailScreen(roomId: roomId);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/projects',
            name: 'projects',
            builder: (context, state) => const ProjectsScreen(),
            routes: [
              GoRoute(
                path: ':projectId',
                name: 'projectDetail',
                builder: (context, state) {
                  final projectId = state.pathParameters['projectId']!;
                  return ProjectDetailScreen(projectId: projectId);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/feed',
            name: 'feed',
            builder: (context, state) => const FeedScreen(),
          ),
          GoRoute(
            path: '/explore',
            name: 'explore',
            builder: (context, state) => const ExploreScreen(),
          ),
          GoRoute(
            path: '/marketplace',
            name: 'marketplace',
            builder: (context, state) => const MarketplaceScreen(),
            routes: [
              GoRoute(
                path: ':itemId',
                name: 'marketplaceItemDetail',
                builder: (context, state) {
                  final itemId = state.pathParameters['itemId']!;
                  return ItemDetailScreen(itemId: itemId);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const ProfileScreen(),
            routes: [
              GoRoute(
                path: 'settings',
                name: 'settings',
                builder: (context, state) => const SettingsScreen(),
              ),
              GoRoute(
                path: 'edit',
                name: 'editProfile',
                builder: (context, state) => const EditProfileScreen(),
              ),
              GoRoute(
                path: 'achievements',
                name: 'achievements',
                builder: (context, state) => const AchievementsScreen(),
              ),
              GoRoute(
                path: 'saved',
                name: 'savedDesigns',
                builder: (context, state) => const SavedDesignsScreen(),
              ),
              GoRoute(
                path: 'followers',
                name: 'followers',
                builder: (context, state) {
                  final userId = state.uri.queryParameters['userId'] ?? '';
                  return FollowersScreen(userId: userId);
                },
              ),
              GoRoute(
                path: 'following',
                name: 'following',
                builder: (context, state) {
                  final userId = state.uri.queryParameters['userId'] ?? '';
                  return FollowingScreen(userId: userId);
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/design/:projectId',
        name: 'designEditor',
        builder: (context, state) {
          final projectId = state.pathParameters['projectId']!;
          return DesignEditorScreen(projectId: projectId);
        },
        routes: [
          GoRoute(
            path: 'ai-designer',
            name: 'aiDesigner',
            builder: (context, state) {
              final projectId = state.pathParameters['projectId']!;
              return AIDesignerScreen(projectId: projectId);
            },
          ),
          GoRoute(
            path: 'furniture',
            name: 'furnitureCatalog',
            builder: (context, state) {
              final projectId = state.pathParameters['projectId']!;
              return FurnitureCatalogScreen(projectId: projectId);
            },
          ),
          GoRoute(
            path: 'paint',
            name: 'paintPicker',
            builder: (context, state) {
              final projectId = state.pathParameters['projectId']!;
              final wallId = state.uri.queryParameters['wallId'] ?? '';
              return PaintPickerScreen(projectId: projectId, wallId: wallId);
            },
          ),
          GoRoute(
            path: 'wallpaper',
            name: 'wallpaperPicker',
            builder: (context, state) {
              final projectId = state.pathParameters['projectId']!;
              final wallId = state.uri.queryParameters['wallId'] ?? '';
              return WallpaperPickerScreen(projectId: projectId, wallId: wallId);
            },
          ),
          GoRoute(
            path: 'lighting',
            name: 'lighting',
            builder: (context, state) {
              final projectId = state.pathParameters['projectId']!;
              return LightingScreen(projectId: projectId);
            },
          ),
          GoRoute(
            path: 'ar-preview',
            name: 'arPreview',
            builder: (context, state) {
              final projectId = state.pathParameters['projectId']!;
              return ARPreviewScreen(projectId: projectId);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/post/:postId',
        name: 'postDetail',
        builder: (context, state) {
          final postId = state.pathParameters['postId']!;
          return PostDetailScreen(postId: postId);
        },
      ),
      GoRoute(
        path: '/create-post',
        name: 'createPost',
        builder: (context, state) => const CreatePostScreen(),
      ),
      GoRoute(
        path: '/user/:userId',
        name: 'userProfile',
        builder: (context, state) {
          final userId = state.pathParameters['userId']!;
          return UserProfileScreen(userId: userId);
        },
      ),
      GoRoute(
        path: '/messages',
        name: 'messages',
        builder: (context, state) => const MessagesScreen(),
      ),
      GoRoute(
        path: '/chat/:conversationId',
        name: 'chat',
        builder: (context, state) {
          final conversationId = state.pathParameters['conversationId']!;
          return ChatScreen(conversationId: conversationId);
        },
      ),
      GoRoute(
        path: '/challenges',
        name: 'challenges',
        builder: (context, state) => const ChallengesScreen(),
      ),
      GoRoute(
        path: '/challenge/:challengeId',
        name: 'challengeDetail',
        builder: (context, state) {
          final challengeId = state.pathParameters['challengeId']!;
          return ChallengeDetailScreen(challengeId: challengeId);
        },
      ),
      GoRoute(
        path: '/seller-dashboard',
        name: 'sellerDashboard',
        builder: (context, state) => const SellerDashboardScreen(),
      ),
      GoRoute(
        path: '/admin',
        name: 'adminDashboard',
        builder: (context, state) => const AdminDashboardScreen(),
        routes: [
          GoRoute(
            path: 'users',
            name: 'adminUsers',
            builder: (context, state) => const UserManagementScreen(),
          ),
          GoRoute(
            path: 'moderation',
            name: 'adminModeration',
            builder: (context, state) => const ContentModerationScreen(),
          ),
          GoRoute(
            path: 'analytics',
            name: 'adminAnalytics',
            builder: (context, state) => const AnalyticsScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.error?.toString() ?? 'Unknown error',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
}