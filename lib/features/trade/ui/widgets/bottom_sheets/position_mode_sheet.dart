
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/constants/app_colors.dart';

class PositionModeSheet extends StatefulWidget {
  final String initialMode;
  final bool initialMultiPosition;
  final Function(String mode, bool multiPosition)? onConfirm;

  const PositionModeSheet({
    super.key,
    this.initialMode = 'Hedge Mode',
    this.initialMultiPosition = false,
    this.onConfirm,
  });

  @override
  State<PositionModeSheet> createState() =>
      _PositionModeSheetState();
}

class _PositionModeSheetState extends State<PositionModeSheet> {
  late String selectedMode;
  late bool multiPosition;

  @override
  void initState() {
    super.initState();
    selectedMode = widget.initialMode;
    multiPosition = widget.initialMultiPosition;
  }

  @override
  Widget build(BuildContext context) {
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    final background =
    dark ? AppColors.darkBg : AppColors.white;

    final textColor =
    dark ? AppColors.white : AppColors.black;

    // final cardColor = dark
    //     ? const Color(0xFF222222)
    //     : const Color(0xFFF2F2F2);



    final secondaryColor =
    textColor.withOpacity(.55);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 20.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // Drag Handle
            Container(
              width: 38.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: secondaryColor.withOpacity(.5),
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),

            SizedBox(height: 18.h),

            // TITLE

                Text(
                  'Position Mode',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),



            SizedBox(height: 20.h),

            // HEDGE MODE
            _buildModeCard(
              title: 'Hedge Mode',
              description:
              'You can hold long and short positions of the same symbol at the same time',
              selected: selectedMode == 'Hedge Mode',
              dark: dark,
              textColor: textColor,
              onTap: () {
                setState(() {
                  selectedMode = 'Hedge Mode';
                });
              },
            ),

            SizedBox(height: 22.h),

            // ONE WAY MODE
            _buildModeCard(
              title: 'One-way Mode',
              description:
              'You can only hold long or short positions of the same symbol',
              selected: selectedMode == 'One-way Mode',
              dark: dark,
              textColor: textColor,
              onTap: () {
                setState(() {
                  selectedMode = 'One-way Mode';
                });
              },
            ),

            SizedBox(height: 25.h),

            // INFORMATION
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "This setting applies to all contracts and can't be changed if you have open orders or positions",
                style: TextStyle(
                  fontSize: 11.sp,
                  color: secondaryColor,
                  height: 1.4,
                ),
              ),
            ),

            SizedBox(height: 16.h),

            Divider(
              height: 1,
              color: textColor.withOpacity(.12),
            ),

            SizedBox(height: 17.h),



            // CANCEL & CONFIRM
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48.h,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: dark
                            ? const Color(0xFF383838)
                            : const Color(0xFFE5E5E5),
                        foregroundColor: textColor,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(10.r),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                ),

                SizedBox(width: 10.w),

                Expanded(
                  child: SizedBox(
                    height: 48.h,
                    child: ElevatedButton(
                      onPressed: () {
                        widget.onConfirm?.call(
                          selectedMode,
                          multiPosition,
                        );
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: Colors.blue,
                        foregroundColor: textColor,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(10.r),
                        ),
                      ),
                      child: const Text(
                        'Confirm',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeCard({
    required String title,
    required String description,
    required bool selected,
    required bool dark,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: dark
              ? AppColors.blue.withOpacity(0.08)
              : AppColors.white,
          borderRadius: BorderRadius.circular(11.r),
          border: Border.all(
            color: selected
                ? (dark ? Colors.white : Colors.black)
                : dark
                ? AppColors.blue.withOpacity(0.4)
                : Colors.grey.withOpacity(0.4),
            width: selected ? 1.4 : 0,
          ),
        ),
        child: Row(
          children: [
            _buildModeIllustration(),

            SizedBox(width: 14.w),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),

                  SizedBox(height: 7.h),

                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: textColor.withOpacity(.55),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: 8.w),

            Icon(
              selected
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              size: 19.sp,
              color: selected
                  ? (dark ? Colors.white : Colors.black)
                  : textColor.withOpacity(.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeIllustration() {
    return Container(
      width: 64.w,
      height: 88.h,
      padding: EdgeInsets.all(7.w),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _bar(Colors.green.shade300),
          _bar(const Color(0xFF444444)),
          _bar(const Color(0xFF444444)),
          _bar(const Color(0xFF54C58A)),
          _bar(const Color(0xFFD95769)),
        ],
      ),
    );
  }

  Widget _bar(Color color) {
    return Container(
      height: 9.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(1.r),
      ),
    );
  }
}
