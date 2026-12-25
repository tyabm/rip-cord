import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../platform/rip_cord_platform.dart';

/// Shared app-bar actions: About (?) and Exit (X).
/// iOS does not let an app quit itself, so Exit is omitted there.
List<Widget> ripCordAppBarActions(BuildContext context) {
  return [
    IconButton(
      tooltip: 'About',
      onPressed: () => showAboutRipCordDialog(context),
      icon: const Icon(Icons.help_outline),
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    if (!ripCordIsIos)
      IconButton(
        tooltip: 'Exit',
        onPressed: () => exitRipCordApp(context),
        icon: const Icon(Icons.close),
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
  ];
}

Future<void> showAboutRipCordDialog(BuildContext context) {
  final theme = Theme.of(context);
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        icon: Icon(Icons.bolt, color: theme.colorScheme.primary, size: 36),
        title: const Text('About Rip-Cord'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Establish good habits and break out of negative thinking patterns.',
                style: TextStyle(fontSize: 16, height: 1.4),
              ),
              SizedBox(height: 12),
              Text(
                'Pull the ripcord.',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              SizedBox(height: 16),
              Text(
                'When an urge hits: interrupt, do one short competing response, '
                'then put the phone down. All data stays on this device.',
                style: TextStyle(height: 1.4),
              ),
              SizedBox(height: 12),
              Text(
                'You can note what you hoped the habit would get you, then rate '
                'whether giving in delivered it. See if it was worth it. '
                'Those notes stay on this phone.',
                style: TextStyle(height: 1.4),
              ),
              SizedBox(height: 12),
              Text(
                'If you save a trusted person\'s number, it stays on this device. '
                'Rip-Cord does not read your contacts or send messages for you.',
                style: TextStyle(height: 1.4),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

/// Leaves the app on Android. On iOS, returns Home so the user can put the
/// phone down; Apple does not allow apps to quit themselves.
void exitRipCordApp([BuildContext? context]) {
  if (ripCordIsIos) {
    if (context != null && context.mounted) {
      GoRouter.maybeOf(context)?.go('/');
    }
    return;
  }
  SystemNavigator.pop();
}

/// App-bar close control. Hidden on the main tabs on iOS.
Widget? ripCordExitButton({
  required VoidCallback? onPressed,
}) {
  return IconButton(
    tooltip: ripCordIsIos ? 'Close' : 'Exit',
    onPressed: onPressed,
    icon: const Icon(Icons.close),
  );
}
