# AIForXcode · v1 scope

**Status — Locked for v1** · [Release roadmap](roadmap.md)

AIForXcode helps a developer understand a Swift snippet without leaving their Xcode workflow. The developer controls what the model sees. The companion reads one selection, answers questions locally and leaves the source untouched.

## Who it serves

Build for daily use first. A Swift developer returning to an old project, reviewing a teammate’s work or checking AI-generated code should be able to explain the snippet in their own words after using the companion.

The same workflow should make a compelling portfolio demo and be easy for another developer to build, run and contribute to from a public repository.

## The everyday workflow

1. Select Swift code in Xcode and invoke the editor command, optionally using an assigned shortcut.
2. The companion comes forward beside Xcode with the selection visible. A new snippet starts in **Explain**. A known snippet restores its conversation without generating another answer.
3. Read the response as it streams, switch modes or ask a follow-up. Stop generation at any time.
4. Dismiss the window and return to Xcode. The source stays unchanged.

## Three actions

| Action | What the developer gets |
| --- | --- |
| **Explain** | A short account of the snippet’s purpose, inputs, outcomes and relevant side effects. |
| **Walkthrough** | A step-by-step account of how control and data move through the snippet, with Swift concepts explained where they appear. |
| **Review** | Potential bugs, edge cases and readability concerns, each tied to visible code. Explain the consequence and flag uncertainty. A review can find no clear issue. |

All three actions use only the selection and its conversation. If an answer depends on unseen code, say what information is missing. Follow-ups can clarify behavior and trade-offs. Generating implementations, patches and replacement code is outside v1.

## Release requirements

- **Xcode handoff.** Support one contiguous Swift selection per invocation. An empty selection leaves the current conversation intact. Repeated invocations work without relaunching either app.
- **Conversation continuity.** Save questions and completed answers locally. Restore them across launches. Let the user clear the current conversation and start fresh. Switching snippets during generation must never display or save an answer under the wrong snippet.
- **Local inference.** Use Ollama on localhost. Show connection status, let users choose an installed model, stream answers and support cancellation. Explain how to recover when Ollama is unavailable, no model is installed or a request fails.
- **Local data.** Explain during onboarding that selections and conversations are saved on the Mac. Provide a way to delete saved history and the retained selection. The app sends no code or conversations to cloud services and requires no account.
- **macOS experience.** Provide a resizable floating window, menu bar access, keyboard access, light and dark appearances, readable Markdown and highlighted code. Include setup guidance for Ollama and the extension, minimal settings and clear empty, loading and error states.

### Snippet identity

For v1, identical Swift selection text shares one conversation, even across projects. Edited text starts a separate conversation. Make this behavior visible so users know when to start fresh. The extension currently supplies a placeholder filename, so the app cannot reliably distinguish files.

## Boundaries

- No source edits, autocomplete, code generation actions, automated fixes or autonomous agents.
- No project scans, multi-file context, indexing, embeddings, Git or terminal access.
- No cloud providers, accounts, sync, automated conversation summaries or custom workflows.
- No additional languages, editors or platforms.

## Acceptance walkthrough

Use a small Swift function with a visible edge case, such as indexing an array without checking its bounds.

1. From a fresh install, follow the published setup instructions, enable the extension and choose a local model.
2. Invoke the companion on the function. Confirm that Explain describes its purpose, Walkthrough traces the index access and Review identifies the bounds risk.
3. Ask “What happens if the array is empty?” Confirm the response uses the snippet. Start another request and switch to a different selection before it finishes. Verify the conversations stay separate.
4. Quit and reopen the app. Reselect the original function and verify the saved question and completed answer appear without another request.
5. Cancel a response, stop Ollama, then retry after restarting it. Confirm that the UI recovers and the source file is unchanged.
6. Clear saved data, relaunch and verify that the old selection and conversations are gone.

## Scope changes

Use this document as the release checklist. New ideas go to the backlog. To expand v1, first record the user need, the acceptance check it changes and which existing commitment will move out of v1.
