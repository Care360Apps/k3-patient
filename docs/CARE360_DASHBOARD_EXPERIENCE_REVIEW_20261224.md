# Care360 Patient — task-first design candidate, 24 Dec 2026

This is a separate review branch built against Patient main `827b336e9802d455dbc849c53b1dad112bbc7d79`. It is **not** release acceptance or a production clinical test. The review is based on the actual Flutter widget tree and callbacks, checked-in branding assets, and existing widget tests. No signed-in physical-device recording or screenshots of the new branch were available here.

## Critical assessment

The existing navy/teal palette, local clinician image, service grid, authenticated partner boundary, and explicit destination callbacks are worth preserving. The main UX problem is information hierarchy rather than lack of features.

| Observed source evidence | User consequence | Design treatment in candidate |
|---|---|---|
| `Home.dart` placed authenticated partner carousel first, then nearby care, grid, Workforce and discovery before existing appointment records. | A returning patient must scroll past unrelated discovery to manage care already booked. | Nearby-care hero and existing appointment summary first, then six service destinations; partner and workforce remain available but subordinate. No booking/data predicates modified. |
| Location label width was 60% of entire screen plus two action buttons; text via two duplicate RichText blocks. | Narrow display and large text risk cramped controls and ambiguity. | Flexible address row, native Text, named cart/drawer tooltips, directional spacing, 48 logical-pixel location control, outlined search field. |
| Hero always reserved 73–112px for image, text as small as 10–12px and hard-coded English. | Preview art crowds critical navigation and translation never changes hero. | 24px heading, 14px description, distinct mint CTA and preserved entire-card callback, suppress decorative art for narrow/large type. Dedicated seven-locale keys, no clinical/legal copy changed. |
| Six repeated tall gradient tiles. | Large scroll burden and decorative emphasis competes with function. | Quiet white, 18px radiused action surfaces, contrast-led icons, 14px descriptions, visible focus/press, natural heights and compact single-column rows if width/text scale requires; retained exact route keys. |
| Pull to refresh was inside a default scroll view. | Refresh gesture may not work where the content fits. | Always scrollable vertical refresh surface. |

## Visual language

Use calm deep petrol `#123E4D` anchors, mint `#DDF6EF` for one primary call to action, restrained teal `#08766E`, neutral ink and borders. Calculated normal-text contrast on white: primary 11.53:1, secondary `#405E66` 6.97:1, teal 5.49:1; white on both gradient endpoint colors and pale text on the lighter endpoint exceed 4.5:1. This is an arithmetic palette check, not complete screen-level accessibility certification. Avoid overuse of frosted/glass decoration, which creates a distracting ambiguous hierarchy in healthcare. Real health information is not embedded in images or invented in the interface.

## Remaining design acceptance, separate from signing

- Physical Android: 320–430px, tablet width, real keyboard, location denied, slow network, screen reader/focus, RTL, font scaling 1x/1.6x/2x, high contrast and no app restart regressions.
- Verify seeded and real-approved synthetic appointments, guest/sign-in, partner visibility, directory navigation, payment and appointment/call states only in authorized isolated test environment.
- Review existing legacy treatment/doctor/pharmacy cards with fixed sizes, small percentage-based type, appointment carousel and drawer's long hierarchy. Follow with a unified component rollout to core booking, profile, directory and error/empty states after visual/device and clinical acceptance. Do not invent availability, diagnoses, bookings or wallet balances. Health Wallet records and Family Care pathways must stay accurately scoped rather than presented as working financial/family systems.
- New labels are simple nonclinical translation drafts; native speakers should review all displayed locales (especially Hausa/Igbo/Yoruba and Arabic RTL) before production.
- This branch is intentionally not merged into the urgent signed-build candidate. Existing tests cover all six route callbacks, small/large text and gate/source invariants; expanded tests cover the hierarchy and hero image suppression. CI and actual devices still required. No dependency, package, signing, environment, permission, endpoint or backend change.

