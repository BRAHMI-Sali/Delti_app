import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_style.dart';

class ProviderHeader extends StatelessWidget {
  final String title;
  final IconData? rightIcon;
  final VoidCallback? onRightTap;

  const ProviderHeader({
    super.key,
    required this.title,
    this.rightIcon,
    this.onRightTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                if (Navigator.canPop(context)) Navigator.pop(context);
              },
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: AppColors.secondaryColor,
              ),
            ),
          ),
          const Spacer(),
          Text(title, style: AppTextStyle.brandTitle),
          const Spacer(),
          if (rightIcon != null)
            Container(
              height: 40,
              width: 40,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: onRightTap,
                icon: Icon(
                  rightIcon,
                  size: 20,
                  color: AppColors.secondaryColor,
                ),
              ),
            )
          else
            const SizedBox(width: 40),
        ],
      ),
    );
  }
}