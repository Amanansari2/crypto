import 'package:crypto_app/core/utils/constants/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../market/provider/market_provider.dart';
import '../widget/dashboard/home_market_overview_card.dart';
import '../widget/dashboard/home_quick_access.dart';
import '../widget/dashboard/home_total_value_card.dart';
import '../widget/drawer/home_drawer.dart';
import '../widget/home_market_tab.dart';
import '../widget/home_search_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  int _lastLoadedIndex = 0;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: 5,
      vsync: this,
    );

    _tabController.addListener(_handleTabChange);
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) return;

    _loadHomeTab(_tabController.index);
  }

  void _loadHomeTab(int index) {
    if (index == 0 || index == _lastLoadedIndex) return;

    _lastLoadedIndex = index;

    final notifier = ref.read(marketProvider.notifier);

    switch (index) {
      case 1:
        notifier.loadAll();
        break;
      case 2:
        notifier.loadGainers();
        break;
      case 3:
        notifier.loadLosers();
        break;
      case 4:
        notifier.loadNewCoins();
        break;
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
       // drawer: const HomeDrawer(),
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(
          "Terminal",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Colors.blue
          ),
        ),
        centerTitle: true,
        leading: GestureDetector(
          onTap: (){
            // Scaffold.of(context).openDrawer();
            context.pushNamed(RouteNames.settingsName);
          },
          child: Center(
            child: Image.asset(
              AppImages.logoHome,
              width: 100.w,
              height: 100.h,
              fit: BoxFit.contain,
            ),
          ),
        )
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 6,
                  top: 6,
                  right: 6,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HomeSearchBar(
                      isDark: isDark,
                      onTap: () {
                        context.pushNamed(RouteNames.marketSearchName);
                      },
                    ),
                    SizedBox(height: 8.h),
                    const HomeTotalValueCard(),
                    SizedBox(height: 4.h),

                    HomeQuickAccess(
                      onMoreTap: () {
                        context.pushNamed(RouteNames.moreServicesName);
                      },
                    ),
                    SizedBox(height: 8.h),
                    const HomeMarketOverviewCard(),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: HomeMarketTabBarDelegate(
                child: HomeMarketTabBar(
                  controller: _tabController,
                  isDark: isDark,
                  onTap: _loadHomeTab,
                ),
              ),
            ),
          ];
        },
        body: SizedBox.expand(
          child: TabBarView(
            controller: _tabController,
            physics: const BouncingScrollPhysics(),
            children: [
              HomeFavoriteCoinsTab(isDark: isDark),
              HomeMarketCoinsTab(
                isDark: isDark,
                enablePagination: true,
              ),
              HomeMarketCoinsTab(isDark: isDark),
              HomeMarketCoinsTab(isDark: isDark),
              HomeMarketCoinsTab(isDark: isDark),
            ],
          ),
        ),
      ),
    );
  }
}
