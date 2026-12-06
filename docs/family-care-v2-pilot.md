# Family Care V2: pilot acceptance

Family Care is the family-facing Care360 service. Workforce is separate: recruitment, vetting, training eligibility and approval happen behind the scenes. The Patient release candidate includes a public informational Coming soon entry only. It requests no data and does not activate Family Care.

| Stage | What families can do | What must pass before enabling |
| --- | --- | --- |
| 0: Coming soon in Patient | Explore pregnancy and birth, after birth, newborn care, first-time parents and partners, recovery at home, and older-adult care. | From More Care360 services, Family Care opens the six paths. All six open and return on a small screen and with larger text. No forms, purchases, partner links or clinical guidance. |
| 1: Guidance | Read practical, age/stage-appropriate content and understand where to seek professional help. | Content has a named clinical reviewer, source, locale, approval date, review due date and withdrawal control. Draft/expired entries stay hidden. Confirm locally appropriate escalation routes before publishing. |
| 2: Referrals | Choose an approved service and see who provides it, what's included, area, cost if confirmed, and next step. | Confirm availability, scope, and service owner. Mama Care is proposed, not confirmed. Agree routing, support ownership and any data-sharing arrangement first. Do not pass identity or records in URLs, tracking, or by default. Unavailable routes must not imply a request was sent. |
| 3: Home-care booking | Book available, vetted help for recovery or older-adult care; view, reschedule or cancel safely. | Verify provider identity, credentials, opt-in, scope, eligible slots, rates and cancellations. Clinical visits are routed only to appropriately qualified professionals. Workforce eligibility is not a booking credential; course completion is not certification. |

## Safety and acceptance checks

- Test booking for self versus on behalf of another person. Show the minimum necessary information. Separate booking permission from access to records, and verify authority/consent for minors and dependents. Revalidate access when consent changes; test unrelated accounts cannot retrieve details.
- Test an unavailable or expired service, unsupported region, rejected referral, unavailable provider, stale slot and missed/cancelled visit. Keep language clear and provide an approved fallback. Never route emergency cases into a routine request queue.
- Review Patient copy and tested locales; do not machine-publish clinical content. Test real data only after the privacy and operational gates are approved. Use synthetic fixtures for staging.
- Before launch, assign who reviews guidance, owns each referral, verifies caregiver credentials and handles escalations. Publish only accepted service paths, not all paths by default.

Targeted preview test: `flutter test test/family_care/family_care_preview_test.dart`. No Family Care service activation, new API, partner outreach, booking or separate APK from this branch.
