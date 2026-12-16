
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/constants/app_colors.dart';

class TradeFeaturesSheet extends StatelessWidget {
  final VoidCallback? onCalculatorTap;
  final VoidCallback? onPositionModeTap;

  const TradeFeaturesSheet({
    super.key,
    this.onCalculatorTap,
    this.onPositionModeTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    final background =
    dark ? AppColors.darkBg : AppColors.white;

    final textColor =
    dark ? AppColors.white : AppColors.black;

    final iconBackground = dark
        ? Colors.white.withOpacity(0.08)
        : Colors.black.withOpacity(0.06);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: 12.h,
        bottom: 30.h,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Drag Handle
          Center(
            child: Container(
              width: 38.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: textColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          ),

          SizedBox(height: 18.h),



          // Features Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Expanded(
                child: _buildFeature(
                  icon: Icons.tune,
                  title: 'Position Mode',
                  textColor: textColor,
                  iconBackground: iconBackground,
                  onTap: onPositionModeTap,
                ),
              ),

              Expanded(
                child: _buildFeature(
                  icon: Icons.calculate_outlined,
                  title: 'Calculator',
                  textColor: textColor,
                  iconBackground: iconBackground,
                  onTap: onCalculatorTap,
                ),
              ),



            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeature({
    required IconData icon,
    required String title,
    required Color textColor,
    required Color iconBackground,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          Container(
            width: 35.w,
            height: 35.w,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(13.r),
            ),
            child: Icon(
              icon,
              size: 26.sp,
              color: textColor,
            ),
          ),

          SizedBox(height: 9.h),

          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),

        ],
      ),
    );
  }
}
