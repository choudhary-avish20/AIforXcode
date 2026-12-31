# Contributing to AIForXcode

Start with the [setup instructions](readme.md#run-from-source) and [v1 scope](docs/v1-scope.md). The companion helps people read a single Swift selection. Keep source files untouched and model requests local.

## Make a change

1. Fork the repository, clone your fork and create a focused branch from `main`.
2. Open `AIForXcode.xcodeproj` in Xcode. Use your own development team and matching App Group for local testing. Keep personal signing changes out of the pull request.
3. Run `bash Tests/run.sh` from the repository root. Add a regression check for behavior changes.
4. Build **AI Companion** and **AIForXcode** for My Mac. The second scheme embeds **AIForXcodeExtension**. For changes to the handoff, also try the editor command in Xcode.
5. Review `git diff --check` and the staged changes. Submit a pull request describing the user-visible change, how you tested it and any known limitations. For UI changes, include light and dark screenshots with disposable snippets.

## Code map

| Directory | Responsibility |
| --- | --- |
| `AI Companion/` | SwiftUI windows, menu bar, onboarding, settings and conversation state |
| `AIForXcode/` | Extension host and setup window |
| `AIForXcodeExtension/` | XcodeKit selection handoff |
| `Shared/` | Selection transport, prompt construction, Ollama client and persistence |
| `Tests/` | Standalone Swift regression suite |
| `Examples/` | Small Swift snippets for manual verification |

## Reporting a problem

Include macOS, Xcode, Ollama and model versions, a minimal reproducible snippet, steps and expected behavior. Remove private code, paths, signing information and conversation data from reports. Use disposable data for deletion tests. The two apps share history across builds with the same App Group.
