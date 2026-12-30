# Improvements after M2

## Show reading actions as chat suggestions

Explain, Walkthrough and Review look like separate sections, but each adds a reply to the same conversation. Move them beside the message field and style them as suggested prompts. Clicking one should send a visible user prompt immediately, followed by the answer in the same thread. Preserve any unsent draft.

## Render Markdown in replies

Replies currently show raw Markdown or lose their formatting. Render headings, lists, emphasis, inline code and fenced Swift blocks in the conversation. Check that indentation survives and that copied code contains no Markdown fences.
