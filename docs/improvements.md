# Improvements after M2

## Show reading actions as chat suggestions

Explain, Walkthrough and Review look like separate sections, but each adds a reply to the same conversation. Move them beside the message field and style them as suggested prompts. Clicking one should send a visible user prompt immediately, followed by the answer in the same thread. Preserve any unsent draft.

## Render Markdown in replies

Replies currently show raw Markdown or lose their formatting. Render headings, lists, emphasis, inline code and fenced Swift blocks in the conversation. Check that indentation survives and that copied code contains no Markdown fences.

## Browse and resume chats from a history sidebar

Show saved conversations in a sidebar so users can return to a chat without reselecting code in Xcode. Each new snippet sent from Xcode creates a chat. Sending identical selection text reopens the existing chat, while edited text starts a new one.

Selecting a chat restores its snippet, questions and completed answers without generating another response. Users can continue asking follow-ups in that thread, including after relaunching the companion. Deleting all history also empties the sidebar.
