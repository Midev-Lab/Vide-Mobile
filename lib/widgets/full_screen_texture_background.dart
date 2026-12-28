import 'package:flutter/material.dart';

import 'package:vide/theme.dart';

class FullScreenTextureBackground extends StatelessWidget {
  const FullScreenTextureBackground({super.key, this.imageKey});

  final Key? imageKey;

  @override
  Widget build(BuildContext context) {
    final green = AppColors.of(context).green;
    return Positioned.fill(
      child: ColoredBox(
        color: green,
        child: Image.asset(
          AppAssets.authBackground,
          key: imageKey ?? const ValueKey('auth-background-image'),
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (context, error, stackTrace) =>
              ColoredBox(color: green),
        ),
      ),
    );
  }
}
