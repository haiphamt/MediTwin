# MediTwin chatbot upgrade: validation status

Updated 2026-10-07. This records implementation checks, not a production release.

## Completed

- Backend uses `gemini-3.1-flash-lite` by default. The `GEMINI_MODEL` setting can
  select a supported alternative; failures do not trigger a more expensive model.
- `POST /api/chat` retains its original request and response fields and accepts
  optional language, returning evidence sources, lookup state, ambiguous drug
  choices and image transcription separately.
- Read-only lookup is release-pinned and filters approved official source
  manifests. Verified clinical claims require the exact quotation and hashes.
  Missing topics alone go to Google Search; redirect destinations, domains and
  retrieved original documents are checked before excerpts are shown.
- The Flutter response shows source links, inline citations, missing evidence,
  ambiguity choices and text read from images. Retry calls the real endpoint with
  the original image and current prescription-sharing preference. Sharing starts
  disabled, and a revoked preference clears prescription access before sending.
- The image path enforces JPEG/PNG/WebP, 10 MB and file-content checks. Voice
  entry previews editable text, supports stop/cancel and reports permission,
  language and recognition failures. It does not upload audio files.
- Updated the visible chatbot prompts and feature labels to describe supported
  lookups, image reading and voice input. Unsupported lab sharing is disabled.

## Checks run

- Backend: `pytest -q` — 41 passed. Coverage includes database-first behavior,
  search only for missing evidence, denied/internal releases, look-alike drugs,
  exact evidence, domain/redirect policy, image formats and limits, consent,
  retry/API compatibility and failure messages.
- Drug DB: 13 unit tests passed; 7 PostgreSQL contract tests skipped because the
  configured PostgreSQL service was unreachable. A contract now verifies that
  `meditwin_drug_reader` can read the reference-source view and normalization
  function without raw ingest access when PostgreSQL is available.
- The upstream DAV adapter preflight scanned 54,661 current records and found
  121 duplicate registration rows, with no fatal findings. Its report remains
  under ignored `database/.local/`.
- Flutter chatbot suite: 9 widget/repository tests passed, including image retry,
  consent revocation, editable/stopped/cancelled voice input, missing Vietnamese
  speech locale, recognition failure and source citations.
- `flutter analyze` passed for the chatbot feature. The Flutter Web build
  completed, and a local Web preview successfully sent a greeting through the
  API and displayed the professional response.
- One public medication lookup reached Gemini successfully. Google Search
  grounding returned HTTP 429 `RESOURCE_EXHAUSTED`; the chatbot reports that
  search quota is exhausted and returns no unsupported replacement claim.

## Release gates still open

- The DAV manifest approves internal import, but sets
  `approved_for_release: false`. PostgreSQL on port 55433 was unreachable, so
  migration `drug_0002` and an isolated DAV import were not applied. No public
  release was created. Complete licensing and clinical-evidence review before
  publishing a release.
- A real Google Search result still needs validation after billing/quota is
  enabled for the configured Google project.
- Android SDK and a connected Android device/emulator are unavailable here, so
  the APK and Android microphone permission flow could not be exercised. The
  widget tests simulate the speech plugin's platform callbacks.
- The available browser was Codex's embedded Chromium. The production Chrome or
  Edge profiles and a real microphone permission/session were not available for
  this run.
