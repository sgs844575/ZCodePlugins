---
description: Export assets (textures, sprites, models, audio, text...) of Unity game files with the headless Studio MCP server.
argument-hint: "<file or folder> <game preset> [type or name regex] [output folder]"
skills: studio
---

Export assets from Unity game files with the `studio` MCP server:

$ARGUMENTS

- Arguments: the file or folder to load, the game preset (`list_games` shows them; `Normal` for unencrypted Unity files), optionally a filter (a class name like `Texture2D`, or a name regex) and the output folder.
- `load_assets(path, game)` first. Prefer the folder over a single file: objects reference each other across files. If the user asked for models, add `types: ["GameObject", "Texture2D", "Material"]` (plus `Animator` for rigged ones).
- `list_assets` with the filter to see what there is (and the `byType` counts of the load); show a few names when there are many and confirm the scope before exporting thousands of files.
- `read_asset` on one or two of them to check the result before the bulk export (textures and sprites come back as images).
- `export_assets(ids or types/name, output_dir)`. Default `output_dir`: a new folder under the project directory named after the game and the filter. Existing files are not overwritten.
- Report the folder, the number of files written and the `errors` of the load (wrong preset → "Game type mismatch": ask before retrying with another game).
