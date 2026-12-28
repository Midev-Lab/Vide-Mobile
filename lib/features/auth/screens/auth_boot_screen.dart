import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:vide/theme.dart';
import 'package:vide/widgets/full_screen_texture_background.dart';

class AuthBootScreen extends StatelessWidget {
  const AuthBootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: colors.green,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const FullScreenTextureBackground(),
            Center(
              child: Image.asset(
                AppAssets.authWordmark,
                width: AppSizes.wordmarkWidth,
                height: AppSizes.wordmarkHeight,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
