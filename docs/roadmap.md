# AIForXcode · Final v1 roadmap

**M3 is underway — finish Settings and first-launch onboarding next.** The [v1 scope](v1-scope.md) defines what ships. All three [deferred improvements](improvements.md) are included in M3.

| Milestone | Status | Exit criteria |
| --- | --- | --- |
| M0 · Product definition | Complete | Local, read-only Swift understanding is the release focus. |
| M1 · Recovery | Complete | Both schemes build and snippet conversations survive switching and relaunch. |
| M2 · Reading workflow | Complete | Both data controls passed the cross-process relaunch checks below. |
| M3 · UI overhaul | In progress | The redesigned companion passes all four checks below. |
| M4 · Release | Planned | The packaged app passes the [acceptance walkthrough](v1-scope.md#acceptance-walkthrough) and a contributor can build it from the README. |

## M2 · Close out data controls

Previous live checks passed for Explain, Walkthrough, Review, connection status, model selection, streaming, cancellation and retry. Both data controls are implemented. Verified with disposable conversations across three separate processes in `bash Tests/run.sh` using the app’s stores, watcher and view model with simulated replies.

- [x] Save chats A and B. Clear A, relaunch and confirm its old messages stay gone, B remains intact and A accepts a fresh question.
- [x] Delete all history, relaunch and confirm no chats or retained selection return. Send a new selection to verify recovery.

## M3 · UI overhaul

Build in this order so each change can be checked against the working conversation flow.

- [x] **Window and layout.** Replace the fixed 580 × 620 layout with a resizable native window, collapsible sidebar, compact snippet preview, scrolling transcript and pinned composer. Check narrow and wide layouts with long code.
- [x] **History and suggestions.** Resume chats without Xcode, including after relaunch. Verify selection identity, draft preservation, visible action prompts and isolation during streaming. Repeat both M2 checks with the sidebar visible.
- [x] **Reading experience.** Render Markdown and highlight Swift. Verify streaming, indentation, copying, cancellation and retry with a multiline response. Check saved replies after relaunch.
- [x] **Window activation and floating.** Verified launching, bringing forward, unhiding, restoring from minimized, toggling the pin and reopening the same snippet from Xcode.
- [x] **Menu bar and keyboard shortcuts.** Verified menu bar access and keyboard shortcuts.
- [ ] **Settings and onboarding.** Check extension guidance, model selection, local data controls and setup recovery.
- [ ] **Visual finish.** Finish the app icon and state design. Test keyboard navigation, both appearances and first launch without Ollama.

## M4 · Release

- [ ] Run regression tests and verify a clean build. Document tested macOS, Xcode and Ollama versions, setup, local storage, limitations and troubleshooting.
- [ ] Choose a license, add contribution instructions and verify the README from a fresh checkout.
- [ ] Package the app and extension. Run the full acceptance walkthrough on that build, then capture screenshots and a short demo of the shipped workflow.
