import 'package:flutter/material.dart';

/// Quiet clinical visual language shared by the Patient and Plus dashboards.
/// Presentation only: no session, location, appointment or network state.
class Care360DashboardStyle {
  static const ink = Color(0xFF123E4D);
  static const accent = Color(0xFF08766E);
  static const muted = Color(0xFF405E66);
  static const line = Color(0xFFD4E5E2);
  static const surface = Color(0xFFFFFFFF);
  static const iconSurface = Color(0xFFE4F3EF);
}

/// A responsive, naturally sized action surface. The route callback is owned
/// by the host screen so a design change cannot bypass access restrictions.
class Care360DashboardActionTile extends StatelessWidget {
  const Care360DashboardActionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    required this.compact,
    required this.actionKey,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool compact;
  final Key actionKey;

  @override
  Widget build(BuildContext context) {
    final symbol = Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Care360DashboardStyle.iconSurface,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: Care360DashboardStyle.accent, size: 24),
    );
    final labels = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(
          color: Care360DashboardStyle.ink,
          fontWeight: FontWeight.w800, fontSize: 16, height: 1.3,
        )),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(
          color: Care360DashboardStyle.muted,
          fontSize: 14, height: 1.35,
        )),
      ],
    );
    const arrow = Icon(Icons.arrow_forward_rounded,
      color: Care360DashboardStyle.accent, size: 19);
    return Material(
      color: Care360DashboardStyle.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Care360DashboardStyle.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: actionKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        splashColor: Care360DashboardStyle.accent.withValues(alpha: .12),
        focusColor: Care360DashboardStyle.accent.withValues(alpha: .12),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: compact
                ? Row(children: [
                    symbol, const SizedBox(width: 12),
                    Expanded(child: labels), const SizedBox(width: 5), arrow,
                  ])
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [symbol, const Spacer(), arrow]),
                      const SizedBox(height: 9), labels,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
