import 'package:flutter/material.dart';

/// Removes the native map surface before Flutter draws a detail route.
/// Keeping it mounted behind an opaque route can leave it composited above
/// the new screen on some Android graphics implementations.
Future<void> openNearbyDetail({
  required BuildContext context,
  required VoidCallback suspendMap,
  required VoidCallback resumeMap,
  required WidgetBuilder builder,
}) async {
  final navigator = Navigator.of(context);
  suspendMap();
  try {
    await WidgetsBinding.instance.endOfFrame;
    if (!context.mounted || !navigator.mounted) return;
    await navigator.push<void>(MaterialPageRoute<void>(builder: builder));
  } finally {
    if (context.mounted) resumeMap();
  }
}
