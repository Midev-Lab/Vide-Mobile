import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DebugScreenGalleryScreen extends StatelessWidget {
  const DebugScreenGalleryScreen({
    super.key,
    required this.routes,
    required this.onResetIntro,
    required this.onSimulateAbsence,
  });

  final List<({String title, String routeName})> routes;
  final Future<void> Function() onResetIntro;
  final Future<void> Function() onSimulateAbsence;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Debug screen gallery')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Reset intro flow'),
            onTap: onResetIntro,
          ),
          ListTile(
            title: const Text('Simulate 8-day absence'),
            onTap: onSimulateAbsence,
          ),
          for (final route in routes)
            ListTile(
              title: Text(route.title),
              onTap: () => context.goNamed(route.routeName),
            ),
        ],
      ),
    );
  }
}
