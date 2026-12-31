# AIForXcode · Final v1 roadmap

**v1 is distributed as source code on GitHub.** The [v1 scope](v1-scope.md) defines what ships. M3 delivered all three [deferred improvements](improvements.md).

| Milestone | Status | Exit criteria |
| --- | --- | --- |
| M0 · Product definition | Complete | Local, read-only Swift understanding is the release focus. |
| M1 · Recovery | Complete | Both schemes build and snippet conversations survive switching and relaunch. |
| M2 · Reading workflow | Complete | Both data controls passed the cross-process relaunch checks below. |
| M3 · UI overhaul | Complete | The redesigned companion passed the checks below. |
| M4 · Source publication | Complete | Source, setup instructions, screenshots, licensing and contribution guidance are available on GitHub. |

## M2 · Close out data controls

Previous live checks passed for Explain, Walkthrough, Review, connection status, model selection, streaming, cancellation and retry. Both data controls are implemented. Verified with disposable conversations across three separate processes in `bash Tests/run.sh` using the app’s stores, watcher and view model with simulated replies.

- [x] Save chats A and B. Clear A, relaunch and confirm its old messages stay gone, B remains intact and A accepts a fresh question.
- [x] Delete all history, relaunch and confirm no chats or retained selection return. Send a new selection to verify recovery.

## M3 · UI overhaul

The following checks cover the companion and extension host.

- [x] **Window and layout.** Replace the fixed 580 × 620 layout with a resizable native window, collapsible sidebar, compact snippet preview, scrolling transcript and pinned composer. Check narrow and wide layouts with long code.
- [x] **History and suggestions.** Resume chats without Xcode, including after relaunch. Verify selection identity, draft preservation, visible action prompts and isolation during streaming. Repeat both M2 checks with the sidebar visible.
- [x] **Reading experience.** Render Markdown and highlight Swift. Verify streaming, indentation, copying, cancellation and retry with a multiline response. Check saved replies after relaunch.
- [x] **Window activation and floating.** Verified launching, bringing forward, unhiding, restoring from minimized, toggling the pin and reopening the same snippet from Xcode.
- [x] **Menu bar and keyboard shortcuts.** Verified menu bar access and keyboard shortcuts.
- [x] **Settings and onboarding.** Check extension guidance, model selection, local data controls and setup recovery.
- [x] **Visual finish.** Verified the shared app icon, extension setup window, keyboard focus, light and dark appearances, and first launch with Ollama offline.

## M4 · Source publication

- [x] Verify a clean checkout, both builds and regression tests.
- [x] Document the development environment, signing, setup, local storage, limitations and troubleshooting in the [README](../readme.md).
- [x] Add [MIT licensing](../LICENSE), [contribution instructions](../CONTRIBUTING.md) and light and dark screenshots.

Binary distribution and its packaged [acceptance walkthrough](v1-scope.md#acceptance-walkthrough) are outside this source publication.
