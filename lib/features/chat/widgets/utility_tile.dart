import 'package:flutter/material.dart';

import 'package:vide/core/theme/theme.dart';
import 'package:vide/shared/widgets/app_icon.dart';
import 'package:vide/shared/widgets/app_pressable.dart';
import 'package:vide/features/chat/data/models/attach_action.dart';

class UtilityTile extends StatelessWidget {
  const UtilityTile({super.key, required this.action});

  final AttachAction action;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressable(
      onTap: action.onTap,
      semanticLabel: '${action.label}, attach ${action.label.toLowerCase()}',
      minimumWidth: AppSizes.buttonMinTapTarget,
      minimumHeight: AppSizes.buttonMinTapTarget,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.attachSheetUtilityPadding,
        ),
        decoration: BoxDecoration(
          color: colors.hover,
          borderRadius: AppRadii.attachSheetPill,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AppIcon(
              action.icon,
              size: AppSizes.attachSheetTileIcon,
              color: colors.green,
            ),
            const SizedBox(width: AppSpacing.attachSheetUtilityIconGap),
            Flexible(
              child: Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.attachSheetActionLabel.copyWith(
                  color: colors.green,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
