# Patient localization backlog

**Scope:** Patient app-owned UI only. This does not cover provider names, entered clinical records, uploaded files, or server response text that is not yet represented by a stable, safe application message code. Do not mass-replace English with unreviewed clinical or legal translations. Keep readable fallback for unfinished text; a fallback hit is not a translated pass.

## Current measurable catalogue gate

- Shipped language pickers: English, Hausa, Igbo, Yorùbá, French. Spanish and Arabic assets are bundled but are not newly offered by these patches.
- On top of #106, this slice fills 54 previously missing keys per Hausa, Igbo, Yorùbá and French asset. **317 of 460** nonblank English keys still lack copy in each of the four. Required UI literals are additional. A catalog count does not certify screen coverage or linguistic quality.
- From the Patient root, use `python3 scripts/localization_coverage.py ha ig yo fr --literals` to enumerate exact absent/blank keys, English-identical entries needing review and candidate literal file/line references. Spanish/Arabic can be listed separately for a future selection decision. Some abbreviations and names may legitimately match English.
- Use `rg 'AppString\.<key>|<key>' lib --glob '*.dart'` (replace `<key>` with the reported key) to confirm the real UI location. Retire dead keys only after caller review; do not mark them translated.

## Work queue

Backports outside this stack need their own localization pass. #105 adds map provider/status labels and #107 adds partner-banner labels such as Sponsored, Partner, and Explore service. None of those labels is counted as translated here.

| Priority | Screens / field context | Key groups and examples | Exit evidence |
| --- | --- | --- | --- |
| 1 | Sign-up consent and app-owned option labels; credentials and settings | Sign-up has five untranslated keys: `signUp_text`, `signUp_selectGender_hint`, `signUp_selectGender_validator`, `signUp_male`, `signUp_female`. Also `changePassword_*` (8: old/new/confirm fields, validations), `profile_*` (11: name, birth date, gender, contact and save), `setting_*` (3: General, About and Privacy Policy label) and `login`. | Legal/consent copy and selected terms reviewed; sign-in, sign-up, reset/verification, edit profile and Settings tested on Android for each selectable locale. |
| 2 | Home tabs, sidebar/go-back, list/search/filter, empty/loading/error/permission labels | `home_*` (32), `specialist_*` (6), `showLocation_*` (10), `addLocation_*` (8), `courses_*` (9), `favoriteDoctor_*` (4), plus literal report. | Home → Nearby → Search → details → Back, training, and loading/empty/failure each checked using synthetic fixtures including long text. |
| 3 | Bookings, appointment status and provider details | `bookAppointment_*` (55), `doctorDetail_*` (22), `appointment_*` (6), `reviewAppointment_*` (7), `bookSuccess_*` (3). Separate neutral action text from pricing, service eligibility and clinical instructions. | Approved translator verifies UI phrasing; medical/safety copy separately reviewed; representative states and cancellations visible without changing behavior. |
| 4 | Medicine order, checkout and history | `medicineDescription_*` (18), `medicinePayment_*` (15), `AddToCart_*` (11), `medicineOrderDetail_*` (10), `pharamacy_*` (9), `medicineOrder_*` (4). Do not translate catalogue products, amounts, prescriptions or order identifiers. | Synthetic review, errors and recovery tested; no real payment. |
| 5 | Clinical records, alerts, chat and video | `myPrescription_*` (13), `chats_*` (4), `call_*` (3), `videoCall_*` (2), `healthTips_*` (3), remaining direct literals. Separate safe app labels from clinical text and provider/user content. | Approved clinical review where needed. Verify display-only localization, not recording or delivery changes. |

## Final sweep

For every selectable locale, test from first opening through changing language in Settings and the persistent picker, force-stop and reopen, sign out/back in, then reach each route in both empty and populated synthetic states. Check field validation, accessible names, dialogs, system date/permission fallback, text scaling and narrow Android screens. Arabic needs whole-screen RTL, not merely a delegate unit test, before any launch decision. Never include real patient data or private identifiers in evidence.
