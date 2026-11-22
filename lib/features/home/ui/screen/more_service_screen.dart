
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/model/quick_access_model.dart';
import '../../data/provider/quick_access_provider.dart';
import '../navigation/quick_access_navigation.dart';

class MoreServicesScreen extends ConsumerStatefulWidget {
  const MoreServicesScreen({super.key});

  @override
  ConsumerState<MoreServicesScreen> createState() =>
      _MoreServicesScreenState();
}

class _MoreServicesScreenState
    extends ConsumerState<MoreServicesScreen> {
  static const Color blue = Color(0xFF2585F5);

  final ScrollController _scrollController = ScrollController();

  final List<GlobalKey> _sectionKeys =
  List.generate(6, (_) => GlobalKey());

  final List<String> categories = QuickAccessData.categories;

  int selectedCategory = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool _handleScrollNotification(
      ScrollNotification notification,
      ) {
    if (notification.depth != 0) return false;

    final viewportTop =
        MediaQuery.of(context).padding.top +
            kToolbarHeight +
            46;

    int currentIndex = 0;

    for (int i = 0; i < _sectionKeys.length; i++) {
      final sectionContext = _sectionKeys[i].currentContext;

      if (sectionContext == null) continue;

      final renderObject = sectionContext.findRenderObject();

      if (renderObject is! RenderBox || !renderObject.hasSize) {
        continue;
      }

      final sectionTop =
          renderObject.localToGlobal(Offset.zero).dy;

      if (sectionTop <= viewportTop + 20) {
        currentIndex = i;
      }
    }

    if (notification.metrics.pixels >=
        notification.metrics.maxScrollExtent - 2) {
      currentIndex = _sectionKeys.length - 1;
    }

    if (mounted && selectedCategory != currentIndex) {
      setState(() {
        selectedCategory = currentIndex;
      });
    }

    return false;
  }

  void _scrollToSection(int index) {
    final sectionContext = _sectionKeys[index].currentContext;

    if (sectionContext == null) return;

    setState(() {
      selectedCategory = index;
    });

    Scrollable.ensureVisible(
      sectionContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      alignment: 0.05,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedIds = ref.watch(quickAccessProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: const Text(
          'More Services',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: NestedScrollView(
        controller: _scrollController,
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: _buildQuickAccess(theme, selectedIds),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _CategoryTabDelegate(
                child: _buildCategoryTabs(theme),
              ),
            ),
          ];
        },
        body: NotificationListener<ScrollNotification>(
          onNotification: _handleScrollNotification,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection(0, 'Trade', _tradeItems, theme),
                _buildSection(1, 'Rewards', _rewardItems, theme),
                _buildSection(
                  2,
                  'Common Functions',
                  _commonItems,
                  theme,
                ),
                _buildSection(3, 'Earn', _earnItems, theme),
                // _buildSection(4, 'Assets', _assetItems, theme),
                _buildSection(
                  5,
                  'Help & Support',
                  _helpItems,
                  theme,
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Service catalog

  List<QuickAccessModel> get _tradeItems =>
      QuickAccessData.allServices
          .where((item) => item.category == 'Trade')
          .toList();

  List<QuickAccessModel> get _rewardItems =>
      QuickAccessData.allServices
          .where((item) => item.category == 'Rewards')
          .toList();

  List<QuickAccessModel> get _commonItems =>
      QuickAccessData.allServices
          .where((item) => item.category == 'Common Functions')
          .toList();

  List<QuickAccessModel> get _earnItems =>
      QuickAccessData.allServices
          .where((item) => item.category == 'Earn')
          .toList();

  List<QuickAccessModel> get _assetItems =>
      QuickAccessData.allServices
          .where((item) => item.category == 'Assets')
          .toList();

  List<QuickAccessModel> get _helpItems =>
      QuickAccessData.allServices
          .where((item) => item.category == 'Help & Support')
          .toList();

  // Quick Access

  Widget _buildQuickAccess(
      ThemeData theme,
      List<String> selectedIds,
      ) {
    final selectedServices =
    QuickAccessData.getServicesByIds(selectedIds);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Quick Access',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            InkWell(
              onTap: _editQuickAccess,
              child: const Row(
                children: [
                  Icon(Icons.edit_outlined, size: 16, color: blue),
                  SizedBox(width: 5),
                  Text(
                    'Edit',
                    style: TextStyle(
                      color: blue,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            border: Border.all(
              color: theme.dividerColor.withValues(alpha: 0.5),
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: selectedServices.map((service) {
              return Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(service.icon, color: blue, size: 23),
                    const SizedBox(height: 6),
                    Text(
                      service.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // Edit Quick Access

  Future<void> _editQuickAccess() async {
    final currentIds = List<String>.from(
      ref.read(quickAccessProvider),
    );

    final tempSelected = List<String>.from(currentIds);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final theme = Theme.of(context);

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Edit Quick Access',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${tempSelected.length}/7',
                          style: const TextStyle(
                            color: blue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Select 3 to 7 services',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Flexible(
                      child: SingleChildScrollView(
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics:
                          const NeverScrollableScrollPhysics(),
                          itemCount:
                          QuickAccessData.allServices.length,
                          gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 8,
                            childAspectRatio: 0.85,
                          ),
                          itemBuilder: (context, index) {
                            final service =
                            QuickAccessData.allServices[index];

                            final isSelected =
                            tempSelected.contains(service.id);

                            return InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                setSheetState(() {
                                  if (isSelected) {
                                    if (tempSelected.length > 3) {
                                      tempSelected.remove(service.id);
                                    }
                                  } else {
                                    if (tempSelected.length < 7) {
                                      tempSelected.add(service.id);
                                    }
                                  }
                                });
                              },
                              child: Column(
                                children: [
                                  Container(
                                    height: 48,
                                    width: 48,
                                    decoration: BoxDecoration(
                                      color: blue.withValues(
                                        alpha: isSelected ? 0.16 : 0.08,
                                      ),
                                      borderRadius:
                                      BorderRadius.circular(14),
                                      border: isSelected
                                          ? Border.all(color: blue)
                                          : null,
                                    ),
                                    child: Icon(
                                      service.icon,
                                      color: blue,
                                      size: 23,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    service.title,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(fontSize: 10),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: tempSelected.length < 3 ||
                            tempSelected.length > 7
                            ? null
                            : () async {
                          try {
                            await ref
                                .read(quickAccessProvider.notifier)
                                .saveSelection(tempSelected);

                            if (sheetContext.mounted) {
                              Navigator.pop(sheetContext);
                            }
                          } catch (e) {
                            if (sheetContext.mounted) {
                              ScaffoldMessenger.of(sheetContext)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(e.toString()),
                                ),
                              );
                            }
                          }
                        },
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Sticky category tabs

  Widget _buildCategoryTabs(ThemeData theme) {
    return Container(
      height: 46,
      color: theme.scaffoldBackgroundColor,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 22),
        itemBuilder: (context, index) {
          final selected = selectedCategory == index;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _scrollToSection(index),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  categories[index],
                  style: TextStyle(
                    color: selected
                        ? blue
                        : theme.textTheme.bodyMedium?.color,
                    fontSize: 13,
                    fontWeight: selected
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 7),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 2,
                  width: selected ? 24 : 0,
                  decoration: BoxDecoration(
                    color: blue,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Category section

  Widget _buildSection(
      int index,
      String title,
      List<QuickAccessModel> items,
      ThemeData theme,
      ) {
    return Container(
      key: _sectionKeys[index],
      child: Padding(
        padding: const EdgeInsets.only(top: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            _buildGrid(items, theme),
          ],
        ),
      ),
    );
  }

  // Service grid

  Widget _buildGrid(
      List<QuickAccessModel> items,
      ThemeData theme,
      ) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: items.length,
      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 20,
        crossAxisSpacing: 8,
        childAspectRatio: 0.9,
      ),
      itemBuilder: (context, index) {
        final item = items[index];

        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            QuickAccessNavigation.navigate(context, item);
          },
          child: Column(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: blue.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  item.icon,
                  color: blue,
                  size: 24,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryTabDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _CategoryTabDelegate({required this.child});

  @override
  double get minExtent => 46;

  @override
  double get maxExtent => 46;

  @override
  Widget build(
      BuildContext context,
      double shrinkOffset,
      bool overlapsContent,
      ) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: child,
    );
  }

  @override
  bool shouldRebuild(
      covariant _CategoryTabDelegate oldDelegate,
      ) {
    return oldDelegate.child != child;
  }
}
