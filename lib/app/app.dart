import 'package:crypto_app/app/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/theme_provider.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // debugPrint('[STARTUP] MyApp build START');

    ref.watch(themeProvider);
    final themeNotifier = ref.read(themeProvider.notifier);
    final router = ref.watch(routerProvider);
    // debugPrint('[STARTUP] Theme and Router initialized');
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        // debugPrint('[STARTUP] ScreenUtil builder called');
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeNotifier.themeMode,
          routerConfig: router,

        );
      },
    );
  }
}
