# AIForXcode · v1 roadmap

**Goal** — Ship a local, read-only Swift companion that works for daily use, a short portfolio demo and an open-source installation.

The [v1 scope](v1-scope.md) defines the release. Finish each milestone before starting the next.

| Milestone | Work | Done when |
| --- | --- | --- |
| [x] M0 · Define v1 | Agree on the audience, three actions and exclusions. | The scope and acceptance walkthrough are in the repository. |
| [x] M1 · Recover the existing app | Fix the companion build, saved questions, stale responses and selection switching. Add regression tests for conversation handling. | Both schemes build. Two snippets retain separate follow-ups, including after a restart and a switch during generation. |
| [ ] M2 · Complete the reading workflow | Deliver Explain, Walkthrough and Review. Add model selection, streaming, cancellation, retry and history controls. | The three actions work on a real Swift selection with local Ollama. Cancellation, offline recovery and data deletion pass the scope checks. |
| [ ] M3 · Polish the Mac app | Finish onboarding, window behavior, menu bar, shortcuts, settings, typography, code rendering, app icon and appearance support. | A new user can get from launch to an answer without coaching. Verify setup, resizing and keyboard use in both appearances. |
| [ ] M4 · Prepare the public release | Verify a clean build and installation. Document supported versions, setup, local storage, limitations and contribution steps. Choose a license, package the app and capture screenshots and a short demo. | The full acceptance walkthrough passes on the packaged build. A contributor can run the project from the README. |

**M2 in progress** — Explain, Walkthrough and Review passed live verification. See [improvements after M2](improvements.md). Connection status and model selection passed live verification. Streaming passed live verification. Cancellation and retry passed live verification. Verify clearing one conversation and deleting all history after relaunch.
