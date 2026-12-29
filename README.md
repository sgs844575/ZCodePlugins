# ZCode 插件仓库

本仓库用于开发、维护和分发 ZCode 插件。仓库根目录的 `marketplace.json` 是本地插件市场清单，每个插件拥有独立目录。

## 目录结构

```text
ZCodePluginsProjects/
├── marketplace.json
├── README.md
├── .gitignore
└── <plugin-name>/
    ├── .zcode-plugin/
    │   └── plugin.json
    ├── skills/
    │   └── <skill-name>/
    │       └── SKILL.md
    ├── commands/
    │   └── <command-name>.md
    ├── hooks/
    │   └── hooks.json
    ├── .mcp.json
    └── README.md
```

每个插件直接放在仓库根目录下的同名目录中，不使用 `plugins/` 子目录。

只创建插件实际需要的组件，不需要预置空目录或无效资源声明。

## 插件列表

| 插件 | 说明 | 组件 |
| --- | --- | --- |
| [dnspy-mcp](dnspy-mcp/) | 无头 dnSpy：反编译、浏览、分析和编辑 .NET 程序集（C#、IL、VB）。内置 `dnSpy.Mcp.exe`（net48，无需额外运行时） | MCP 服务器 `dnspy`（29 个工具）、技能 `dnspy`、命令 `/dnspy-decompile`、`/dnspy-analyze`、`/dnspy-patch` |
| [studio-mcp](studio-mcp/) | 无头 Studio（AssetStudio 分支）：加载 Unity 游戏文件，浏览、读取和导出资源。内置 `AssetStudio.CLI.exe`（需要 .NET 11 运行时） | MCP 服务器 `studio`（6 个工具）、技能 `studio`、命令 `/studio-export`、`/studio-inspect` |

## 添加插件

1. 在仓库根目录的 `<plugin-name>/` 下创建插件源码。
2. 插件目录名必须与 `.zcode-plugin/plugin.json` 中的 `name` 一致。
3. 在根目录 `marketplace.json` 的 `plugins` 数组中添加条目，`source` 使用相对仓库根目录的路径。
4. 保持市场条目中的 `version` 和 `description` 与插件清单一致。

示例市场条目：

```json
{
  "name": "my-plugin",
  "source": "./my-plugin",
  "version": "0.1.0",
  "description": "插件功能说明",
  "displayName": "我的插件",
  "displayName_i18n": {
    "zh-CN": "我的插件"
  },
  "description_i18n": {
    "zh-CN": "插件功能说明"
  },
  "category": "productivity"
}
```

## 本地安装

在 ZCode 中打开 **插件市场 → 添加 → 添加插件市场**，添加本仓库根目录：

```text
D:\Projects\ZCodePluginsProjects
```

添加后，在 **个人** 页面选择对应市场中的插件进行安装。已安装插件可在 **设置 → 插件** 中管理。
