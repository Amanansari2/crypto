
import 'package:flutter/material.dart';

import '../../../../app/router/route_names.dart';

class QuickAccessModel {
  final String id;
  final String title;
  final String category;
  final IconData icon;
  final String? routeName;
  final bool isTabRoute;


  const QuickAccessModel({
    required this.id,
    required this.title,
    required this.category,
    required this.icon,
    this.routeName,
    this.isTabRoute = false,
  });
}

class QuickAccessData {
  static const List<String> categories = [
    'Trade',
    'Rewards',
    'Common Functions',
    'Earn',
    'Assets',
    'Help & Support',
  ];

  static const List<QuickAccessModel> allServices = [
    // Trade
    QuickAccessModel(
      id: 'trade_crypto',
      title: 'Trade Crypto',
      category: 'Trade',
      icon: Icons.currency_exchange,
      routeName: RouteNames.tradeName,
      isTabRoute: true
    ),

    QuickAccessModel(
      id: 'coin_m',
      title: 'Coin-M',
      category: 'Trade',
      icon: Icons.monetization_on_outlined,
      routeName: RouteNames.marketName,
      isTabRoute: true
    ),
    // QuickAccessModel(
    //   id: 'price_alert',
    //   title: 'Price Alert',
    //   category: 'Trade',
    //   icon: Icons.notifications_active_outlined,
    // ),
    QuickAccessModel(
      id: 'order_center',
      title: 'Order Center',
      category: 'Trade',
      icon: Icons.receipt_long_outlined,
      routeName: RouteNames.orderCenterName
    ),

    // Rewards
    QuickAccessModel(
      id: 'rewards_hub',
      title: 'Rewards Hub',
      category: 'Rewards',
      icon: Icons.card_giftcard,
      routeName: RouteNames.rewardsName
    ),
    // QuickAccessModel(
    //   id: 'coupon',
    //   title: 'Coupon',
    //   category: 'Rewards',
    //   icon: Icons.confirmation_number_outlined,
    // ),

    // Common Functions
    // QuickAccessModel(
    //   id: 'subscription_common',
    //   title: 'Subscription',
    //   category: 'Common Functions',
    //   icon: Icons.workspace_premium_outlined,
    // ),
    QuickAccessModel(
      id: 'security',
      title: 'Security',
      category: 'Common Functions',
      icon: Icons.security_outlined,
    ),
    // QuickAccessModel(
    //   id: 'news',
    //   title: 'News',
    //   category: 'Common Functions',
    //   icon: Icons.newspaper_outlined,
    // ),

    // Earn
    QuickAccessModel(
      id: 'referral',
      title: 'Referral',
      category: 'Earn',
      icon: Icons.people_alt_outlined,
      routeName: RouteNames.referralName
    ),

    // QuickAccessModel(
    //   id: 'earn',
    //   title: 'Earn',
    //   category: 'Earn',
    //   icon: Icons.trending_up_rounded,
    // ),

    // Assets
    // QuickAccessModel(
    //   id: 'subscription_assets',
    //   title: 'Subscription',
    //   category: 'Assets',
    //   icon: Icons.workspace_premium_outlined,
    // ),
    // QuickAccessModel(
    //   id: 'withdrawal',
    //   title: 'Withdrawal',
    //   category: 'Assets',
    //   icon: Icons.account_balance_wallet_outlined,
    // ),

    // Help & Support
    QuickAccessModel(
      id: 'customer_service',
      title: 'Customer Service',
      category: 'Help & Support',
      icon: Icons.support_agent,
      routeName: RouteNames.contactUsName
    ),
    QuickAccessModel(
      id: 'faq',
      title: 'FAQ',
      category: 'Help & Support',
      icon: Icons.help_outline,
      routeName: RouteNames.faqName
    ),
  ];

  // Proposed default 7 services
  static const List<String> defaultSelectedIds = [
    'trade_crypto',
    'coin_m',
    'rewards_hub',
    'referral',
    // 'earn',
    'order_center',
    'customer_service'
  ];

  static List<QuickAccessModel> getServicesByIds(List<String> ids) {
    return allServices
        .where((service) => ids.contains(service.id))
        .toList();
  }
}
