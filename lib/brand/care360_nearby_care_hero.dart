import 'package:flutter/material.dart';
import 'care360_navigation_copy.dart';

/// A calm, Nigerian-first entry to existing nearby-care discovery.
/// This widget never reads patient location, health data or authentication.
/// The host chooses whether and where to navigate when it is tapped.
class Care360NearbyCareHero extends StatelessWidget {
  const Care360NearbyCareHero({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final title = care360NavigationText(context, 'care360_nearby_title',
      'Care closer to home');
    final description = care360NavigationText(context, 'care360_nearby_intro',
      'Find nearby doctors, care providers and facilities.');
    final action = care360NavigationText(context, 'care360_nearby_action',
      'Find nearby care');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: LayoutBuilder(builder: (context, constraints) {
        final showPhoto = constraints.maxWidth >= 322 &&
            MediaQuery.textScalerOf(context).scale(16) <= 21;
        return Material(
          color: const Color(0xFF123E4D),
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF123E4D), Color(0xFF125C62)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
            ),
            child: InkWell(
              key: const Key('home-find-nearby-care'),
              onTap: onExplore,
              splashColor: Colors.white24,
              focusColor: Colors.white24,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('CARE360', style: TextStyle(
                          color: Color(0xFFBDEAE0), fontSize: 12,
                          letterSpacing: 1.1, fontWeight: FontWeight.w800,
                        )),
                        const SizedBox(height: 8),
                        Text(title, style: const TextStyle(
                          color: Colors.white, fontSize: 24,
                          height: 1.16, fontWeight: FontWeight.w800,
                        )),
                        const SizedBox(height: 7),
                        Text(description, style: const TextStyle(
                          color: Color(0xFFE2F0EF), fontSize: 14, height: 1.4,
                        )),
                        const SizedBox(height: 15),
                        // One accessible hit target: the entire card. The
                        // action visual is a cue, not a nested button.
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFFDDF6EF),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 11),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.location_on_outlined,
                                  color: Color(0xFF123E4D), size: 20),
                                const SizedBox(width: 7),
                                Flexible(child: Text(action,
                                  style: const TextStyle(
                                    color: Color(0xFF123E4D), fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ))),
                                const SizedBox(width: 6),
                                const Icon(Icons.arrow_forward_rounded,
                                  color: Color(0xFF123E4D), size: 18),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )),
                    if (showPhoto) ...[
                      const SizedBox(width: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset(
                          'assets/images/care360_clinician_team.webp',
                          width: 100, height: 155,
                          fit: BoxFit.cover, excludeFromSemantics: true,
                          errorBuilder: (_, __, ___) => const SizedBox(
                            width: 100, height: 155,
                            child: Icon(Icons.health_and_safety_outlined,
                              color: Colors.white, size: 38),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
