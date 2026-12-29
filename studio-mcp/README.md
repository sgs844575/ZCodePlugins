# studio-mcp

无头 Studio 的 ZCode 插件：通过内置的 **AssetStudio.CLI**（`AssetStudio.CLI.exe mcp`，MCP 服务器 + 命令行）加载 Unity 游戏文件，浏览、读取和导出资源（贴图、Sprite、FBX 模型、音频、Shader、文本、MonoBehaviour、材质）。用的是 [RazTools/Studio](https://github.com/RazTools/Studio)（AssetStudio 的分支，39 个游戏预设）的解析与导出代码，没有图形界面。

## 内容

```text
studio-mcp/
├── .zcode-plugin/plugin.json   插件清单（userConfig：out_dir、no_export、log）
├── .mcp.json                   MCP 服务器 studio：bin/AssetStudio.CLI.exe mcp（stdio）
├── bin/                        AssetStudio.CLI 的 Release 发布产物（需要 .NET 11 运行时；只带 x64 原生库）
├── skills/studio/SKILL.md      工作流与坑（处理 Unity 资源时自动加载）
├── commands/
│   ├── studio-export.md        /studio-export <文件或文件夹> <游戏预设> [类型或名字正则] [输出目录]
│   └── studio-inspect.md       /studio-inspect <文件或文件夹> <游戏预设> [类型或名字正则]
└── scripts/pack.sh             发布 Studio 仓库的 CLI 并复制到 bin/
```

## MCP 工具（6 个）

| 工具 | 作用 |
| --- | --- |
| `list_games` | 列出 `load_assets` 接受的游戏预设，以及 UnityCN 的密钥下标 |
| `load_assets` | 用一个预设加载文件或文件夹（递归、合并 split 文件），替换当前会话；返回类型计数、产品名。可选 `types`（同 CLI `--types`）、`dummy_dlls`、`ai_file`、`bin_key`、`key_index`、`unity_version` |
| `list_assets` | 按类型、名字正则、容器正则列出已加载的资产及其 id，分页 |
| `read_asset` | 不写文件，内联读取一个资产：贴图 / Sprite 返回 PNG 图片，TextAsset / Shader / MonoBehaviour / Material 返回转换后的文本，其它返回 JSON；也有 `dump` 视图 |
| `export_assets` | 按 id 或筛选导出（`convert` / `raw` / `dump` / `json`，四种分组），返回写出的文件；已存在的文件不覆盖 |
| `unload` | 释放文件句柄，结束会话 |

同一时刻只有一个会话；工具调用严格串行（Studio 的全局状态是静态的）。只有 `export_assets` 写文件，且只写到 `output_dir`。

## 配置（插件设置 → 高级）

| 键 | 默认 | 说明 |
| --- | --- | --- |
| `out_dir` | 空 | `export_assets` 相对 `output_dir` 的基准目录；空 = 项目目录 |
| `no_export` | 空 | 设为 `1` / `true` 去掉 `export_assets`，服务器只读不写 |
| `log` | 空 | 服务器诊断日志文件；空 = 只写 stderr |

## 命令行

`bin/AssetStudio.CLI.exe` 也可以直接在终端使用：`AssetStudio.CLI.exe <input> <output> --game Normal --types Texture2D Sprite --export_type Convert`，参数与 Studio 仓库 README 的 CLI 段落一致。

## 重新构建

修改 Studio 仓库后：

```bash
bash scripts/pack.sh            # 默认仓库 D:/Projects/VisualStudioProjects/Studio
bash scripts/pack.sh /path/to/Studio
```

## 许可证

MIT，与 Studio / AssetStudio 相同。`bin/` 里的 fmod.dll（Firelight Technology）与其它原生库沿用各自的许可证。
