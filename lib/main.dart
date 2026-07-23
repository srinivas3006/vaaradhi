import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/theme/theme_cubit.dart';
import 'package:varadhi/core/state/notification_cubit.dart';
import 'package:varadhi/core/state/saved_articles_cubit.dart';
import 'package:varadhi/core/state/preferences_cubit.dart';
import 'package:varadhi/features/auth/auth_controller.dart';
import 'package:varadhi/core/state/location_cubit.dart';
import 'features/auth/presentation/pages/signup_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/onboarding/presentation/pages/splash_screen.dart';
import 'features/onboarding/presentation/pages/permissions_screen.dart';
import 'core/navigation/main_navigation.dart';
import 'features/news/presentation/bloc/news_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:varadhi/core/state/locale_cubit.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/features/epaper/presentation/bloc/epaper_cubit.dart';
import 'package:varadhi/features/reels/presentation/bloc/reels_cubit.dart';
import 'package:varadhi/features/news/presentation/bloc/news_upload_cubit.dart';
import 'package:varadhi/features/news/presentation/bloc/article_detail_cubit.dart';
import 'package:varadhi/features/search/presentation/bloc/search_cubit.dart';
import 'package:varadhi/features/search/presentation/pages/search_screen.dart';
import 'package:varadhi/features/polls/presentation/bloc/polls_cubit.dart';
import 'package:varadhi/features/polls/presentation/pages/polls_screen.dart';
import 'features/admin/presentation/pages/admin_ugc_screen.dart';
import 'features/home/presentation/screens/posters_screen.dart';
import 'features/home/presentation/screens/quotes_screen.dart';
import 'features/home/presentation/screens/feed_mode_selection_screen.dart';

import 'package:varadhi/core/services/firebase_service.dart';
import 'package:varadhi/core/services/notification_service.dart';

import 'providers/home_providers.dart';
import 'providers/search_providers.dart';
import 'providers/polls_providers.dart';
import 'providers/reels_providers.dart';
import 'providers/epaper_providers.dart';
import 'providers/ugc_providers.dart';
import 'providers/bookmarks_providers.dart';
import 'providers/core_providers.dart';
import 'package:firebase_core/firebase_core.dart' hide FirebaseService;
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      await FirebaseService.init();
      await NotificationService().init();
    } catch (error) {
      // Push must never stop readers from opening the app.
      debugPrint('Firebase is unavailable: $error');
    }
  } else {
    debugPrint('Firebase is not configured; push notifications are disabled.');
  }
  runApp(const ProviderScope(child: VaradhiApp()));
}

class VaradhiApp extends ConsumerWidget {
  const VaradhiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NewsBloc>(
          create: (context) =>
              NewsBloc(repository: ref.watch(homeRepositoryProvider)),
        ),
        BlocProvider<ThemeCubit>(create: (context) => ThemeCubit()),
        BlocProvider<NotificationCubit>(
          create: (context) =>
              NotificationCubit(apiClient: ref.watch(apiClientProvider)),
        ),
        BlocProvider<SavedArticlesCubit>(
          create: (context) => SavedArticlesCubit(
            repository: ref.watch(bookmarksRepositoryProvider),
          ),
        ),
        BlocProvider<LocaleCubit>(create: (context) => LocaleCubit()),
        BlocProvider<PreferencesCubit>(create: (context) => PreferencesCubit()),
        BlocProvider<LocationCubit>(create: (context) => LocationCubit()),
        BlocProvider<EpaperCubit>(
          create: (context) =>
              EpaperCubit(repository: ref.watch(epaperRepositoryProvider)),
        ),
        BlocProvider<ReelsCubit>(
          create: (context) =>
              ReelsCubit(repository: ref.watch(videoRepositoryProvider)),
        ),
        BlocProvider<NewsUploadCubit>(
          create: (context) =>
              NewsUploadCubit(repository: ref.watch(ugcRepositoryProvider)),
        ),
        BlocProvider<ArticleDetailCubit>(
          create: (context) =>
              ArticleDetailCubit(repository: ref.watch(homeRepositoryProvider)),
        ),
        BlocProvider<SearchCubit>(
          create: (context) =>
              SearchCubit(repository: ref.watch(searchRepositoryProvider)),
        ),
        BlocProvider<PollsCubit>(
          create: (context) =>
              PollsCubit(repository: ref.watch(pollsRepositoryProvider)),
        ),
      ],
      child: Consumer(
        builder: (context, innerRef, child) {
          innerRef.listen<AuthState>(authNotifierProvider, (previous, current) {
            final user = current.user;
            if (previous?.user != user && user != null) {
              if (user.preferredLanguage != null) {
                context.read<LocaleCubit>().changeLanguage(
                  Locale(user.preferredLanguage!),
                );
              }
              if (user.theme != null) {
                context.read<ThemeCubit>().setThemeMode(user.theme!);
              }
            }
          });

          return BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) {
              return BlocBuilder<ThemeCubit, ThemeMode>(
                builder: (context, themeMode) {
                  return MaterialApp(
                    title: 'Varadhi',
                    theme: AppTheme.lightTheme,
                    darkTheme: AppTheme.darkTheme,
                    themeMode: themeMode,
                    locale: locale,
                    supportedLocales: const [
                      Locale('te'),
                      Locale('en'),
                      Locale('hi'),
                    ],
                    localizationsDelegates: const [
                      AppLocalizationsDelegate(),
                      GlobalMaterialLocalizations.delegate,
                      GlobalWidgetsLocalizations.delegate,
                      GlobalCupertinoLocalizations.delegate,
                    ],
                    debugShowCheckedModeBanner: false,
                    initialRoute: '/',
                    routes: {
                      '/': (context) => const SplashScreen(),
                      '/permissions': (context) => const PermissionsScreen(),
                      '/login': (context) => const LoginScreen(),
                      '/register': (context) => const SignUpScreen(),
                      '/main': (context) => const MainNavigation(),
                      '/feed-mode': (context) =>
                          const FeedModeSelectionScreen(),
                      '/search': (context) => const SearchScreen(),
                      '/polls': (context) => const PollsScreen(),
                      '/posters': (context) => const PostersScreen(),
                      '/quotes': (context) => const QuotesScreen(),
                      '/admin_ugc': (context) => const AdminUgcScreen(),
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
