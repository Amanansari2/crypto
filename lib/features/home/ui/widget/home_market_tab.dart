



import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../shared/providers/app_provider.dart';
import '../../../market/provider/market_provider.dart';
import '../../../market/ui/widgets/coin_view.dart';

class HomeMarketTabBar extends StatelessWidget {
  final TabController controller;
  final bool isDark;
  final ValueChanged<int> onTap;

  const HomeMarketTabBar({
    super.key,
    required this.controller,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: TabBar(
        controller: controller,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        labelColor: Colors.blue,
        indicatorColor: Colors.blue,
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        unselectedLabelColor: Colors.grey,
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(
            color: Colors.blue,
            width: 1.3,
          ),
          insets: EdgeInsets.zero,
        ),
        onTap: onTap,
        tabs: const [
          Tab(text: 'Favourite'),
          Tab(text: 'Futures'),
          Tab(text: 'Gainers'),
          Tab(text: 'Losers'),
          Tab(text: 'New'),
        ],
      ),
    );
  }
}

class HomeMarketTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  HomeMarketTabBarDelegate({required this.child});

  @override
  double get minExtent => 48;

  @override
  double get maxExtent => 48;

  @override
  Widget build(
      BuildContext context,
      double shrinkOffset,
      bool overlapsContent,
      ) {
    return SizedBox(
      height: 48,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant HomeMarketTabBarDelegate oldDelegate) {
    return oldDelegate.child != child;
  }
}

class HomeMarketCoinsTab extends ConsumerWidget {
  final bool isDark;
  final bool enablePagination;

  const HomeMarketCoinsTab({
    super.key,
    required this.isDark,
    this.enablePagination = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(marketProvider);

    return AsyncCoinsView(
      isDark: isDark,
      state: state,
      enablePagination: enablePagination,
      onLoadMore: enablePagination
          ? () {
        ref.read(marketProvider.notifier).loadMore();
      }
          : null,
      onRetry: () async {
        await ref.read(marketProvider.notifier).refresh();
      },
    );
  }
}

class HomeFavoriteCoinsTab extends ConsumerWidget {
  final bool isDark;

  const HomeFavoriteCoinsTab({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Login state ko listen karo.
    ref.watch(currentUserProvider);

    final storage = ref.read(localStorageProvider);
    final token = storage.getToken();

    final isLoggedIn = token != null && token
        .trim()
        .isNotEmpty;


    if (!isLoggedIn) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: IntrinsicHeight(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: Container(
                        color: Theme.of(context).scaffoldBackgroundColor,
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(
                            sigmaX: 5,
                            sigmaY: 5,
                          ),
                          child: Container(
                            color: Colors.black.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.favorite_border_rounded,
                              size: 38,
                              color: Colors.blue,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Save your favourite coins',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Sign in to manage your favourites',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(160, 48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                context.pushNamed(RouteNames.signInName);
                              },
                              child: const Text('Sign In'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }



    final state = ref.watch(favoriteCoinsProvider);

    return AsyncCoinsView(
      isDark: isDark,
      state: state,
      onRetry: () async {
        ref.invalidate(favoriteCoinsProvider);
        await ref.read(favoriteCoinsProvider.future);
      },
    );
  }
}