# Patient locale release draft — 22 December 2026

Linguistically unapproved draft stacked on the existing consolidated Patient acceptance candidate. Fills ordinary app-owned screen labels, account/permission/navigation/error/transaction status messages, and booking field prompts in the four selectable non-English languages. It does not translate user-entered patient information, backend medical records, medication instructions or legal claims. No existing nonblank translation was changed. Existing Patient and prior Plus catalogues supplied 48 exact-English unambiguous reused entries (12 per locale). Other new entries are draft translations for fluent native review. Brand labels may remain unchanged.

**Release gate:** native Hausa, Igbo, Yorùbá and French reviewers must verify all new copy in context, including payment status, button meaning, health field prompts, Unicode, layout and untranslated hardcoded or backend-supplied strings. Source-level coverage is not device or linguistic acceptance. Spanish and Arabic remain bundled rather than enabled in the standard picker.

The six deliberately excluded English strings contain medication directions or legal/account-deletion consent/disclaimer text. They must be handled by appropriate native and clinical/legal owners before localization acceptance. This draft neither creates new medication guidance nor alters legal terms.

English source unchanged, existing #114 consolidated branch; prior Plus source for reused copy: 946fc9c. Remaining keys per selectable non-English locale: myPrescription_medicineAfterMeal, myPrescription_notTakeMedicine, myPrescription_note, myPrescription_takeMedicine, signUp_text, you_will_lose_all_the_data_and_wont_be_able_to_log_back_in
