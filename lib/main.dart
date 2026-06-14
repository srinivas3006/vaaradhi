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
import 'features/news/presentation/bloc/news_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:varadhi/core/state/locale_cubit.dart';
import 'package:varadhi/core/localization/app_localizations.dart';

void main() {
  runApp(const VaradhiApp());
}

class VaradhiApp extends StatelessWidget {
  const VaradhiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NewsBloc>(
          create: (context) => NewsBloc(),
        ),
        BlocProvider<ThemeCubit>(
          create: (context) => ThemeCubit(),
        ),
        BlocProvider<NotificationCubit>(
          create: (context) => NotificationCubit(),
        ),
        BlocProvider<SavedArticlesCubit>(
          create: (context) => SavedArticlesCubit(),
        ),
        BlocProvider<AuthCubit>(
          create: (context) => AuthCubit(),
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
      ],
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
              '/main': (context) => const MainNavigation(),
            },
          );
        },
      );
    },
  ),
);
  }
}
