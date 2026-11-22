
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/model/quick_access_model.dart';
import '../../../data/provider/quick_access_provider.dart';
import '../../navigation/quick_access_navigation.dart';

class HomeQuickAccess extends ConsumerWidget {
  final VoidCallback onMoreTap;

  const HomeQuickAccess({
    super.key,
    required this.onMoreTap,
  });

  static const Color _blue = Color(0xFF2585F5);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIds = ref.watch(quickAccessProvider);

    final selectedServices =
    QuickAccessData.getServicesByIds(selectedIds);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: selectedServices.length + 1,
        gridDelegate:
        const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 18,
          crossAxisSpacing: 8,
          childAspectRatio: 1.25,
        ),
        itemBuilder: (context, index) {
          // More is always the last item.
          if (index == selectedServices.length) {
            return _buildItem(
              context,
              Icons.grid_view_rounded,
              'More',
              onMoreTap,
            );
          }

          final item = selectedServices[index];

          return _buildItem(
            context,
            item.icon,
            item.title,
                () => QuickAccessNavigation.navigate(context, item),
          );
        },
      ),
    );
  }

  Widget _buildItem(
      BuildContext context,
      IconData icon,
      String title,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: _blue,
            size: 23,
          ),
          const SizedBox(height: 7),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }


}
