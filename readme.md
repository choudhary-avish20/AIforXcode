<img src="AI%20Companion/Assets.xcassets/AppIcon.appiconset/icon_128x128%402x.png" alt="AIForXcode app icon" width="96">

# AIForXcode

Select Swift code in Xcode and ask questions about it in a floating Mac companion. AIForXcode uses [Ollama](https://ollama.com/download/mac) on your Mac. The extension reads your selection and leaves the source file unchanged.

**Status** · The v1 companion and UI are complete through M3. Build from source until the packaged release is available. See the [roadmap](docs/roadmap.md) and [v1 scope](docs/v1-scope.md).

## How it works

A new selection opens AI Companion and starts **Explain**. You can send another suggested prompt or type a follow-up in the same conversation.

| Action | What you get |
| --- | --- |
| Explain | A concise description of purpose, inputs, results and side effects. |
| Walkthrough | A step-by-step account of control flow, data and Swift concepts. |
| Review | Potential bugs, edge cases and readability concerns tied to the selected code. |

Replies stream into the conversation. Stop a response or retry an interrupted request without repeating the question. Markdown, Swift highlighting and **Copy code** work in replies with fenced code blocks. You can also copy the full selection from the expandable preview.

The resizable window supports light and dark appearances. Pin it above Xcode, browse saved chats in the sidebar or close the window and reopen it from the menu bar.

## Run from source

The project's deployment target is macOS 15.7. The development Mac runs macOS 27.2.1 with Xcode 27.3 and Ollama 0.40.26. Compatibility with earlier tool versions has not been verified.

### 1. Prepare a local model

Install and open [Ollama for Mac](https://ollama.com/download/mac). In Terminal, download the default model and check the installed models.

```sh
ollama pull qwen3:1.7b
ollama list
```

If you use the CLI without the Ollama app, start `ollama serve` in a separate terminal first. AI Companion connects to `http://127.0.0.1:11434`. You can choose another installed text model during setup or in **Settings → Model**.

### 2. Open the project and configure signing

```sh
git clone https://github.com/choudhary-avish20/AIforXcode.git
cd AIforXcode
open AIForXcode.xcodeproj
```

Select **My Mac** as the destination. In **Signing & Capabilities**, select your development team for all three targets if the checked-in team is unavailable.

- **AIForXcode** hosts the editor extension and shows setup instructions.
- **AIForXcodeExtension** reads the selection through XcodeKit.
- **AI Companion** displays the selection, talks to Ollama and manages conversations.

The extension and companion must share an App Group. If your team needs a different group, update both entitlements and [SharedContainer.swift](Shared/Configuration/SharedContainer.swift). If you change the companion bundle identifier, update the launch identifier in [ContentView.swift](AIForXcode/ContentView.swift) and [SourceEditorCommand.swift](AIForXcodeExtension/SourceEditorCommand.swift) too.

### 3. Enable the extension and launch the companion

1. Run the **AIForXcode** scheme with **⌘R** to register the extension host.
2. In **System Settings → General → Login Items & Extensions**, find **Xcode Source Editor** and enable **AIForXcodeExtension**. Restart Xcode if the command is missing.
3. Run the **AI Companion** scheme once with **⌘R** so macOS can locate it. Follow the setup guide and select a model. You can reopen the guide in **Settings → General**.
4. Select a single contiguous Swift snippet, then choose **Editor → AIForXcodeExtension → Source Editor Command**. Subsequent invocations launch or bring forward the companion automatically.

Try selecting `firstItem` in [test.swift](AIForXcode/test.swift) and asking “What happens if the array is empty?”

## Keyboard shortcuts

| Action | Shortcut |
| --- | --- |
| Show or hide the companion while it is running, from any app | ⌃⌥Space |
| Toggle history | ⌃⌘S |
| Toggle Keep on Top | ⇧⌘F |
| Focus the message field | ⌘L |
| Send a question | Return |
| Stop generation | ⌘. |
| Open Settings | ⌘, |
| Quit the companion | ⌘Q |

The global shortcut toggles the window. To send code, use the Xcode editor command. Closing the companion window keeps the menu bar controls available.

## Privacy and history

AIForXcode sends the selection and conversation context to local Ollama. It requires no account. It does not scan the project, edit files or send code to a cloud provider. Answers can miss context outside the selection.

**Identical selection text shares one chat across projects.** Edited text starts a new chat. An empty selection leaves the current conversation alone. Reopen an existing chat from History without selecting code again.

The App Group container (`group.com.AvishC.AIForXcode` by default) stores the retained selection in `selected_code.json` and conversations in `Sessions/`. These JSON files can contain source code, questions and completed replies.

- **Settings → History → Clear This Conversation** removes the messages and keeps the snippet available.
- **Delete All History** removes every saved conversation and the retained selection. Model and window preferences remain.

## Troubleshooting

| Symptom | What to try |
| --- | --- |
| Editor command missing or greyed out | Run the **AIForXcode** host scheme, confirm the extension is enabled, restart Xcode and select text in a focused Swift editor. |
| macOS cannot find the companion | Run the **AI Companion** scheme once. Check the launch identifiers if you changed signing settings. |
| Ollama offline or no model listed | Start Ollama, check `ollama list`, then click **Refresh** in **Settings → Model**. Embedding-only models cannot answer questions. |
| Generation fails | Check Ollama and the selected model, then choose **Retry** in the conversation. |
| Global shortcut unavailable | Reopen from the menu bar. Check for another app using ⌃⌥Space and relaunch the companion. |

## Development checks

From the repository root with Xcode selected as the active developer directory, run the regression suite and build both schemes.

```sh
bash Tests/run.sh
xcodebuild -project AIForXcode.xcodeproj -scheme "AI Companion" -configuration Debug build
xcodebuild -project AIForXcode.xcodeproj -scheme AIForXcode -configuration Debug build
```

The tests use disposable chats, simulated replies and an isolated pasteboard. They cover setup, conversation recovery, streaming, cancellation, retry, Markdown, copying and deletion across launches. For live Xcode and Ollama checks, follow the [acceptance walkthrough](docs/v1-scope.md#acceptance-walkthrough).
