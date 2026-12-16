import 'package:crypto_app/core/utils/constants/app_colors.dart';
import 'package:flutter/material.dart';

class TradeButtons extends StatelessWidget {
  final VoidCallback? onBuy;
  final VoidCallback? onSell;
  final bool isLoading;


  const TradeButtons({
    super.key,
    this.onBuy,
    this.onSell,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _TradeButton(
          label: 'Long',
          color: AppColors.green,
          onTap: isLoading ? null : onBuy,
          isLoading: isLoading,
        ),
        const SizedBox(height: 10),
        _TradeButton(
          label: 'Short',
          color: AppColors.red,
          onTap: isLoading ? null : onSell,
          isLoading: isLoading,
        ),
      ],
    );
  }
}

class _TradeButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool isLoading;

  const _TradeButton({
    required this.label,
    required this.color,
    this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.blue,
            ),
          )
              : Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ),
      ),
    );
  }
}
