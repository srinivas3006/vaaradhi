import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/theme/theme_cubit.dart';
import 'package:varadhi/core/state/notification_cubit.dart';
import 'package:varadhi/core/state/saved_articles_cubit.dart';
import 'package:varadhi/core/state/preferences_cubit.dart';
import 'package:varadhi/core/state/auth_cubit.dart';
import 'package:varadhi/core/state/location_cubit.dart';
import 'features/onboarding/presentation/pages/splash_screen.dart';
import 'features/onboarding/presentation/pages/permissions_screen.dart';
import 'core/navigation/main_navigation.dart';
import 'features/news/presentation/pages/top_news_feed_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/pages/signup_screen.dart';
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

import 'package:varadhi/core/services/firebase_service.dart';
import 'package:varadhi/core/services/notification_service.dart';
import 'core/di/injection.dart';
import 'package:firebase_core/firebase_core.dart' hide FirebaseService;
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseService.init();
  await NotificationService().init();
  setupLocator();
  runApp(
    const ProviderScope(
      child: VaradhiApp(),
    ),
  );
}

class VaradhiApp extends StatelessWidget {
  const VaradhiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NewsBloc>(
          create: (context) => NewsBloc(articleRepository: sl()),
        ),
        BlocProvider<ThemeCubit>(
          create: (context) => ThemeCubit(),
        ),
        BlocProvider<NotificationCubit>(
          create: (context) => NotificationCubit(),
        ),
        BlocProvider<SavedArticlesCubit>(
          create: (context) => SavedArticlesCubit(repository: sl(), secureStorage: sl()),
        ),
        BlocProvider<AuthCubit>(
          create: (context) => AuthCubit(authRepository: sl()),
        ),
        BlocProvider<LocaleCubit>(
          create: (context) => LocaleCubit(),
        ),
        BlocProvider<PreferencesCubit>(
          create: (context) => PreferencesCubit(),
        ),
        BlocProvider<LocationCubit>(
          create: (context) => LocationCubit(),
        ),
        BlocProvider<EpaperCubit>(
          create: (context) => EpaperCubit(repository: sl()),
        ),
        BlocProvider<ReelsCubit>(
          create: (context) => ReelsCubit(repository: sl()),
        ),
        BlocProvider<NewsUploadCubit>(
          create: (context) => NewsUploadCubit(repository: sl()),
        ),
        BlocProvider<ArticleDetailCubit>(
          create: (context) => ArticleDetailCubit(repository: sl()),
        ),
        BlocProvider<SearchCubit>(
          create: (context) => SearchCubit(repository: sl()),
        ),
        BlocProvider<PollsCubit>(
          create: (context) => PollsCubit(repository: sl()),
        ),
      ],
      child: BlocListener<AuthCubit, AuthState>(
        listenWhen: (previous, current) => previous.user != current.user && current.user != null,
        listener: (context, state) {
          final user = state.user;
          if (user != null) {
            if (user.preferredLanguage != null) {
              context.read<LocaleCubit>().changeLanguage(Locale(user.preferredLanguage!));
            }
            if (user.theme != null) {
              context.read<ThemeCubit>().setThemeMode(user.theme!);
            }
          }
        },
        child: BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) {
          return BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
          return MaterialApp(
            title: 'Varadhi',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode, // Reactive Theme Mode
            locale: locale, // Reactive Locale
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
              '/top_news': (context) => const TopNewsFeedScreen(),
              '/main': (context) => const MainNavigation(),
              '/search': (context) => const SearchScreen(),
              '/polls': (context) => const PollsScreen(),
            },
          );
        },
      );
    },
  ),
  ),
);
  }
}
