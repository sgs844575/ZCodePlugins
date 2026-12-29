---
description: Load Unity game files with the headless Studio MCP server and show what is inside: counts by type, asset names, and the content or image of the assets asked for.
argument-hint: "<file or folder> <game preset> [type or name regex]"
skills: studio
---

Inspect Unity game files with the `studio` MCP server:

$ARGUMENTS

- Arguments: the file or folder to load, the game preset (`list_games` shows them; `Normal` for unencrypted Unity files), optionally what to look at (a class name like `MonoBehaviour`, or a name regex).
- `load_assets(path, game)` and report `files`, `objects` and `byType`. `files: 0` or "Game type mismatch" in the errors: the preset doesn't fit, say so and try the likely one once.
- Without a filter: show the counts by type and `list_assets` a sample of the exportable types. With a filter: list up to 50 matches with their containers.
- `read_asset` the assets asked for (first 5 at most): textures and sprites as images, MonoBehaviour and Material as JSON, TextAsset and Shader as text. MonoBehaviours without a TypeTree need `load_assets` again with `dummy_dlls` when the folder is known; otherwise say that only the header is visible.
- Summarize what the files contain; don't dump long JSON into the chat, point at the ids so the user can ask for more.
