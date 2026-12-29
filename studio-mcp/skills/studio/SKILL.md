---
name: studio
description: Load Unity game files (bundles, .assets, block/blk files) with the headless Studio MCP server (an AssetStudio fork with 39 game presets), then browse, read and export the assets — textures, sprites, FBX models, audio, shaders, text, MonoBehaviour and materials. Use when the user wants to unpack, extract or export a Unity game's assets, see what is inside a bundle or .assets file, inspect a MonoBehaviour or material, or preview a texture or sprite. Triggers: AssetStudio, Studio, Unity assets, 解包, 拆包, 导出贴图/模型/音频/立绘, bundle, UnityFS, .assets, MonoBehaviour, 资源提取.
---

# Studio (headless) — load, read and export Unity assets

The MCP server `studio` (tools are named `mcp__plugin_studio-mcp_studio__<tool>`, e.g. `load_assets`,
`list_assets`, `read_asset`, `export_assets`) is the AssetStudio fork of this workspace without the GUI.
It decrypts and parses the files of 39 game presets, lists every object of them, reads one inline, and
exports with the same exporters as the CLI (`AssetStudio.CLI.exe`). There is one session at a time.

## Workflow

1. **Pick the game**: `list_games` returns the presets and the UnityCN keys. `Normal` reads plain Unity
   files (PC builds, unencrypted `UnityFS` bundles, `.assets`, `level*`, `globalgamemanagers`). A game
   with its own encryption needs its preset by name: `GI` Genshin Impact, `SR` Honkai: Star Rail, `BH3`
   Honkai Impact 3rd, `ZZZ_CB1` Zenless Zone Zero, `TOT` Tears of Themis, `ArknightsEndfield`,
   `LoveAndDeepspace`, `ExAstris`, `Reverse1999`, `ProjectSekai`… `UnityCN` files also need the
   `key_index` of their game from `unityCNKeys`. When the user doesn't know, try `Normal` first and read
   the errors of the load.
2. **Load**: `load_assets(path, game)` → the counts by type. A folder is read recursively, split files are
   merged, so pass the folder that holds the bundles (for a PC build `<Game>_Data`), not a single file
   inside it: objects reference each other across files (a GameObject needs its Mesh and Texture2D files).
   Big folders take a while. Optional: `dummy_dlls` (folder with the DummyDlls, for MonoBehaviours whose
   files carry no TypeTree — the usual case for release builds), `unity_version`, `types`, `ai_file` and
   `bin_key` (Genshin Impact).
3. **Browse**: `list_assets(types, name, container, exportable, offset, limit)` → `id`, `name`, `type`,
   `container`, `sourceFile`, `pathId`, `size`. `name` and `container` are case-insensitive regexes.
   By default only the exportable assets are listed; `exportable: false` lists every object (Transform,
   MonoBehaviour headers, PlayerSettings…) — that list is long, filter it. `total` is the count after the
   filters, page with `offset`/`limit` (max 1000). The `byType` counts of `load_assets` tell what to look for.
4. **Read**: `read_asset(id)` returns the asset inline without writing a file. `view`:
   - `auto` (default): a PNG image for Texture2D and Sprite (`max_size` 1024 by default, the export
     writes the full size), the converted text for TextAsset, Shader, MonoBehaviour, Material and
     AnimationClip, JSON for everything else.
   - `text`: the converted text as the export writes it. `json`: the serialized fields (a MonoBehaviour
     is read through its TypeTree or the DummyDlls). `dump`: the TypeTree, when the file has one.
   - `image`: Texture2D and Sprite as PNG.
   Text longer than `max_chars` (60000) is cut: continue with `offset = nextOffset`.
5. **Export**: `export_assets(ids | types/name/container, output_dir, mode, group)` writes files with the
   CLI exporters. `mode convert`: PNG textures and sprites, FBX models, WAV audio, `.shader` and text
   files, JSON of MonoBehaviours and materials; `raw` the object bytes as `.dat`; `dump` the TypeTree;
   `json` the serialized fields. `group` `type` (default) / `container` / `source` / `none` picks the
   sub folders. Returns the files written. Files that exist are left alone and not counted.
6. **Done**: `unload` releases the files. `load_assets` does it on its own before the next load.

## Rules and pitfalls

- **Only `export_assets` writes files**, into `output_dir`; game files are only read. An absolute
  `output_dir` is taken as it is, a relative one hangs under the project directory (or the plugin's
  `out_dir` setting). Existing files are never overwritten.
- **One session at a time, ids are per session.** `load_assets` replaces what was loaded and every id
  changes. Don't run two loads "in parallel"; calls are queued and run one after another anyway.
- **"Game type mismatch" in `errors`** means the preset doesn't fit the files: `load_assets` again with
  another game. **`files: 0`** means nothing readable was found: wrong preset, wrong folder, or not Unity
  files. "Unable to load object" lines mean single objects were skipped, the rest is fine.
- **Models**: by default GameObjects are not exportable (the camera, lights etc. would all be exported).
  To export models, load with `types: ["GameObject", "Texture2D", "Material"]` (and `Animator` for rigged
  ones): a model type in `types` makes the texture and material switches follow the list, so list every
  type you want exportable. Without a model type in `types`, the other types keep their defaults.
  `merge_objects: true` exports the GameObjects of each file as one model.
- **MonoBehaviour**: when the file has no TypeTree and no DummyDlls are loaded, `read_asset` returns only
  the header (`m_GameObject`, `m_Script`, `m_Name`) and says so in `note`. Load again with `dummy_dlls`
  pointing at the game's DummyDll folder (made with AssetStudio's "Export DummyDll" or AssetRipper).
- **Textures** that are 0×0 or empty (the "Font Texture" of dynamic fonts) have no image; that's normal,
  the error says so. Sprites need their atlas texture in the loaded files.
- **Containers**: the `container` path (like `assets/ui/atlas.png`) comes from the AssetBundle or
  ResourceManager objects; plain `.assets` files have mostly empty containers.
- **Big games**: loading a whole game's data folder can take minutes and gigabytes. Prefer the sub folder
  the user names, filter with `types`/`name` before exporting, and keep `limit` reasonable.
- `types` entries are class names (`Texture2D`, `Sprite`, `AudioClip`, `TextAsset`, `MonoBehaviour`,
  `Material`, `Shader`, `AnimationClip`, `Mesh`, `Font`, `VideoClip`, `GameObject`, `Animator`…) and, on
  `load_assets` only, may carry `:Parse`, `:Export` or `:Both`. Unknown names and bad regexes are errors.
- The logs of a call come back as `warnings` and `errors` next to the result. Read them before telling the
  user that everything worked.

## Example

```
list_games()                                                 → presets and UnityCN keys
load_assets(path="D:/Games/Foo/Foo_Data", game="Normal")    → files, objects, byType, productName
list_assets(types=["Texture2D"], name="icon", limit=20)     → ids and names
read_asset(id=412)                                           → the PNG, inline
export_assets(ids=[412, 413], output_dir="export/icons")    → files: ["Texture2D\\icon_01.png", ...]
read_asset(id=900, view="text")                              → a MonoBehaviour as JSON
unload()
```

Outside MCP the same binary is a command line: `${ZCODE_PLUGIN_ROOT}/bin/AssetStudio.CLI.exe <input>
<output> --game <game> [--types …] [--export_type Convert|Dump|JSON|Raw]`, see `${ZCODE_PLUGIN_ROOT}/README.md`.
