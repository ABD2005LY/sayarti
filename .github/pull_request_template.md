## What and why

<!-- One or two sentences. Link the requirement ID and the issue. -->

Requirement: <!-- e.g. MAINT-03 -->
Closes #<!-- issue number -->

## How it was verified

<!-- Tests added, manual checks, screenshots for UI changes (both locales). -->

## Review checklist (proposal Section 13)

- [ ] Layer rules respected: no Flutter or Firebase import in `domain/`; no Firebase in `presentation/`.
- [ ] I can explain every line, including any AI-assisted parts.
- [ ] New logic has tests, and all tests pass locally.
- [ ] No secrets, keys or personal data in code or logs.
- [ ] Errors return a `Failure` and show a clear message to the user.
- [ ] Comments explain why, not what; public APIs have `///` doc comments.
- [ ] All user-visible text is in the Arabic and English ARB files.
- [ ] Task note, journal entry and (if AI helped) `docs/ai-log.md` updated.
