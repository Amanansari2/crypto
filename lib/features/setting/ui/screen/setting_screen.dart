import 'package:crypto_app/app/router/route_names.dart';
import 'package:crypto_app/core/theme/theme_provider.dart';
import 'package:crypto_app/core/utils/enums/app_theme_type.dart';
import 'package:crypto_app/features/authentication/data/providers/logout_provider.dart';
import 'package:crypto_app/shared/providers/app_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/utils/constants/app_colors.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const Color blue = Color(0xFF0878FF);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider);
    final selectedTheme = ref.watch(themeProvider);

    final firstName = user?['first_name']?.toString() ?? '';
    final lastName = user?['last_name']?.toString() ?? '';
    final name = '$firstName $lastName'.trim();
    final uid = user?['uid']?.toString() ?? '';
    final isLoggedIn = user != null &&
        user['uid'] != null &&
        user['uid'].toString().isNotEmpty;



    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
      ),
      body: Column(
        children: [
          // WAVE PROFILE HEADER
          Padding(
            padding: EdgeInsets.fromLTRB(35.w, 10.h, 20.w, 35.h),
            child: Row(
              children: [
                Container(
                  width: 66.w,
                  height: 66.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark
                        ? AppColors.white.withOpacity(0.16)
                        : AppColors.black.withOpacity(0.16),
                    border: Border.all(
                      color: isDark
                          ? AppColors.white.withOpacity(0.8)
                          : AppColors.black.withOpacity(0.8),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Icons.person_rounded,
                    size: 42.sp,
                    color: isDark ? AppColors.white : AppColors.black,
                  ),
                ),

                SizedBox(width: 15.w),

                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if(isLoggedIn)...[
                      Text(
                        name.isEmpty ? 'User' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isDark ? AppColors.white : AppColors.black,
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      SizedBox(height: 6.h),

                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'UID: ${uid.isEmpty ? '--' : uid}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isDark ?AppColors.white.withOpacity(0.9) : AppColors.black.withOpacity(0.9),
                                fontSize: 11.sp,
                              ),
                            ),
                          ),

                          if (uid.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: uid));

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('UID copied'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: EdgeInsets.only(left: 7.w),
                                child: Icon(
                                  Icons.copy_rounded,
                                  color: isDark? AppColors.white : AppColors.black,
                                  size: 13.sp,
                                ),
                              ),
                            ),
                        ],
                      ),
                ]else  GestureDetector(
                        onTap: () {
                          context.pushNamed(RouteNames.signInName);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Login',
                                style: TextStyle(
                                  color: isDark ? AppColors.white : AppColors.black,
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Tap here to login',
                                style: TextStyle(
                                  color: isDark ? AppColors.white : AppColors.black,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // SETTINGS OPTIONS
          Padding(
            padding: EdgeInsets.fromLTRB(10.w, 8.h, 16.w, 25.h),
            child: Column(
              children: [
                _sectionTitle('PREFERENCES', isDark),

                _settingsTile(
                  context,
                  icon: Icons.wb_sunny_rounded,
                  title: 'Appearance',
                  subtitle: 'Light, Dark or System theme',
                  trailing: _themeLabel(selectedTheme),
                  isDark: isDark,
                  onTap: () => _showAppearanceSheet(context, ref),
                ),

                SizedBox(height: 16.h),

                _sectionTitle('INFORMATION', isDark),

                _settingsTile(
                  context,
                  icon: Icons.description_rounded,
                  title: 'Legal & Policy',
                  subtitle: 'Terms, privacy and other policies',
                  isDark: isDark,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PoliciesLegalScreen(),
                      ),
                    );
                  },
                ),


                _settingsTile(
                  context,
                  icon: Icons.info_outline_rounded,
                  title: 'About Us',
                  subtitle: 'Learn more about Terminal',
                  isDark: isDark,
                  onTap: () {
                    context.pushNamed(RouteNames.aboutUsName);
                  },
                ),



                if(isLoggedIn)
                _settingsTile(
                  context,
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  subtitle: 'Sign out from your account',
                  isDark: isDark,
                  isLogout: true,
                  onTap: () => _logout(context, ref),
                ),
              ],
            ),
          ),

          const Spacer(),

          Padding(
            padding: EdgeInsets.only(
              left: 16.w,
              bottom: 16.h,
            ),
            child: FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox.shrink();
                }

                return Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Version ${snapshot.data!.version}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, bool isDark) {
    return Padding(
      padding: EdgeInsets.only(left: 5.w, bottom: 5.h),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            color: isDark ? AppColors.white : AppColors.black,
            fontSize: 11.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  Widget _settingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
    required VoidCallback onTap,
    String? trailing,
    bool isLogout = false,
  }) {
    final theme = Theme.of(context);

    final iconColor = isLogout ? Colors.red : blue;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(15.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 10.h),

          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 20.sp),

              SizedBox(width: 13.w),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: isLogout
                            ? Colors.red
                            : theme.colorScheme.onSurface,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 10.sp,
                      ),
                    ),
                  ],
                ),
              ),

              if (trailing != null)
                Text(
                  trailing,
                  style: const TextStyle(
                    color: blue,
                    fontWeight: FontWeight.w600,
                    fontSize: 10
                  ),
                ),

              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
                size: 20.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAppearanceSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 8.h),

                const Text('Choose how the app looks.'),

                SizedBox(height: 12.h),

                ...AppThemeType.values.map((option) {
                  final selected = ref.read(themeProvider) == option;

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(_themeIcon(option), color: blue),
                    title: Text(_themeLabel(option)),
                    trailing: selected
                        ? const Icon(Icons.check_circle_rounded, color: blue)
                        : null,
                    onTap: () async {
                      await ref.read(themeProvider.notifier).setTheme(option);

                      if (sheetContext.mounted) {
                        Navigator.pop(sheetContext);
                      }
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final localStorage = ref.read(localStorageProvider);

    final neverShowAgain =
    localStorage.getNeverShowLogoutConfirmation();

    if (!neverShowAgain) {
      final confirmed = await _showLogoutConfirmation(
        context: context,
        onNeverShowAgain: () async {
          await localStorage.setNeverShowLogoutConfirmation(true);
        },
      );

      if (!confirmed || !context.mounted) return;
    }

    try {
      await ref.read(logoutProvider.notifier).logout();

      if (!context.mounted) return;

      ref.invalidate(currentUserProvider);
      context.goNamed(RouteNames.signInName);
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  Future<bool> _showLogoutConfirmation({
    required BuildContext context,
    required Future<void> Function() onNeverShowAgain,
  }) async {
    bool neverShowAgain = false;
    final dark = Theme.of(context).brightness == Brightness.dark;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              actionsPadding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 20.h),
              buttonPadding: EdgeInsets.zero,
              title: const Text('Logout'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Are you sure you want to logout from your account?',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Checkbox(
                        value: neverShowAgain,
                        onChanged: (value) {
                          setDialogState(() {
                            neverShowAgain = value ?? false;
                          });
                        },
                      ),
                      const Expanded(
                        child: Text('Never show this again'),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: dark
                                  ? const Color(0xFF383838)
                                  : const Color(0xFFE5E5E5),
                              foregroundColor: dark
                                  ? AppColors.white
                                  : AppColors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: EdgeInsets.zero,
                              minimumSize: Size(double.infinity, 48.h),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.standard,
                              textStyle: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                                height: 1.3,
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(dialogContext, false);
                            },
                            child: Text(
                              'Cancel',
                              style: TextStyle(fontSize: 12.sp),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size(double.infinity, 48.h),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.standard,
                              textStyle: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                                height: 1.3,
                              ),
                              backgroundColor: Colors.blue,
                              foregroundColor: dark
                                  ? AppColors.white
                                  : AppColors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () async {
                              if (neverShowAgain) {
                                await onNeverShowAgain();
                              }

                              if (dialogContext.mounted) {
                                Navigator.pop(dialogContext, true);
                              }
                            },
                            child: const Text('Logout'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    return result ?? false;
  }

  String _themeLabel(AppThemeType theme) {
    return switch (theme) {
      AppThemeType.light => 'Light',
      AppThemeType.dark => 'Dark',
      AppThemeType.system => 'System',
    };
  }

  IconData _themeIcon(AppThemeType theme) {
    return switch (theme) {
      AppThemeType.light => Icons.light_mode_rounded,
      AppThemeType.dark => Icons.dark_mode_rounded,
      AppThemeType.system => Icons.settings_suggest_rounded,
    };
  }
}

// POLICIES & LEGAL SCREEN

class PoliciesLegalScreen extends StatelessWidget {
  const PoliciesLegalScreen({super.key});

  static const Color blue = Color(0xFF0878FF);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final policies = [
      {
        'title': 'Terms & Conditions',
        'subtitle': 'Read our terms and conditions',
        'icon': Icons.description_rounded,
        'route': RouteNames.termsConditionName,
      },
      {
        'title': 'Privacy Policy',
        'subtitle': 'How we collect and use your data',
        'icon': Icons.shield_rounded,
        'route': RouteNames.privacyPolicyName,
      },
      {
        'title': 'Refund Policy',
        'subtitle': 'Our refund and cancellation policy',
        'icon': Icons.sync_rounded,
        'route': RouteNames.refundPolicyName,
      },
      {
        'title': 'Rewards & Referral Policy',
        'subtitle': 'Learn about rewards and referrals',
        'icon': Icons.card_giftcard_rounded,
        'route': RouteNames.rewardReferralPolicyName,
      },
      {
        'title': 'Subscriptions Policy',
        'subtitle': 'Details about subscription plans',
        'icon': Icons.receipt_long_rounded,
        'route': RouteNames.subscriptionPolicyName,
      },
      {
        'title': 'FAQ',
        'subtitle': 'Frequently asked questions',
        'icon': Icons.help_outline_rounded,
        'route': RouteNames.faqName,
      },
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Policies & Legal'), centerTitle: true),
      body: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        itemCount: policies.length,
        separatorBuilder: (_, __) => SizedBox(height: 0.h),
        itemBuilder: (context, index) {
          final policy = policies[index];

          return Material(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(15.r),
            child: InkWell(
              borderRadius: BorderRadius.circular(15.r),
              onTap: () {
                context.pushNamed(policy['route'] as String);
              },
              child: Container(
                padding: EdgeInsets.all(14.w),

                child: Row(
                  children: [
                    Icon(policy['icon'] as IconData, color: blue, size: 18,),

                    SizedBox(width: 13.w),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            policy['title'] as String,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.sp,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            policy['subtitle'] as String,
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(Icons.chevron_right_rounded, color: blue),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
