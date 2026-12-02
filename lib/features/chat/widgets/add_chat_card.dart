import 'package:flutter/material.dart';

import 'package:vide/core/theme/theme.dart';
import 'package:vide/features/chat/data/models/chat_quota.dart';
import 'package:vide/shared/widgets/app_icon.dart';
import 'package:vide/shared/widgets/app_pressable.dart';

class AddChatCard extends StatelessWidget {
  const AddChatCard({
    super.key,
    required this.quota,
    required this.onAddChat,
    required this.onLimitReached,
  });

  final ChatQuota? quota;
  final VoidCallback onAddChat;
  final VoidCallback onLimitReached;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isLimited = quota?.remaining == 0;

    return AppPressable(
      semanticLabel: 'Add chat. Pick up a past chat.',
      onTap: isLimited ? onLimitReached : onAddChat,
      child: SizedBox(
        height: AppSizes.attachSheetAddChatHeight,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.attachSheetUtilityPadding,
          ),
          decoration: BoxDecoration(
            color: colors.yellow,
            borderRadius: AppRadii.composer,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: AppSizes.attachSheetAddChatIcon,
                height: AppSizes.attachSheetAddChatIcon,
                decoration: BoxDecoration(
                  color: colors.white,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: AppIcon(
                  AppIcons.chat,
                  size: AppSizes.iconMenu,
                  color: colors.green,
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add chat',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.attachSheetActionLabel.copyWith(
                        color: colors.green,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.attachSheetTitleGap),
                    Text(
                      'Pick up a past chat',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.attachSheetChatSubtitle.copyWith(
                        color: colors.green.withValues(
                          alpha: AppOpacity.attachSheetAddChatSubtitle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              AppIcon(
                AppIcons.caretRight,
                size: AppSizes.iconMenu,
                color: colors.green,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
