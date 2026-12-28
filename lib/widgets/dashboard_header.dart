import 'package:flutter/material.dart';

import 'package:vide/theme.dart';
import 'package:vide/widgets/focus_timer_header_control.dart';
import 'package:vide/widgets/app_icon.dart';
import 'package:vide/widgets/app_pressable.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.onMenuTap,
    this.onTitleTap,
    this.trailing,
    this.showSessionDetails = true,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onMenuTap;
  final VoidCallback? onTitleTap;
  final Widget? trailing;
  final bool showSessionDetails;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: AppSizes.headerHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space16),
          child: Row(
            children: [
              SizedBox(
                width: AppSizes.focusTimerHeaderSlotWidth,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: HeaderIcon(
                    icon: AppIcons.menu,
                    semanticLabel: 'Open menu',
                    onTap: onMenuTap,
                  ),
                ),
              ),
              Expanded(
                child: showSessionDetails
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (onTitleTap == null)
                            _buildTitle(colors)
                          else
                            AppPressable(
                              onTap: onTitleTap,
                              semanticLabel: 'Rename study session',
                              minimumWidth: 0,
                              minimumHeight: 0,
                              child: _buildTitle(colors),
                            ),
                          const SizedBox(height: AppSpacing.space1),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.uiCaption.copyWith(
                              color: colors.gray,
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
              SizedBox(
                key: const ValueKey('dashboard-header-timer-slot'),
                width: AppSizes.focusTimerHeaderSlotWidth,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: trailing ?? const FocusTimerHeaderControl(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(AppColors colors) {
    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: AppTextStyles.dashboardTitle.copyWith(color: colors.green),
    );
  }
}

class HeaderIcon extends StatelessWidget {
  const HeaderIcon({
    super.key,
    required this.icon,
    this.color,
    this.onTap,
    this.semanticLabel,
  });

  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content = SizedBox(
      width: AppSizes.buttonMinTapTarget,
      height: AppSizes.buttonMinTapTarget,
      child: Center(
        child: AppIcon(
          icon,
          size: AppSizes.navIcon,
          color: color ?? AppColors.of(context).green,
        ),
      ),
    );
    if (onTap == null) return content;

    return AppPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: content,
    );
  }
}
