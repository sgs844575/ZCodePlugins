# dnspy-mcp

无头 dnSpy 的 ZCode 插件：通过内置的 **dnSpy.Mcp**（MCP 服务器 + 命令行）反编译、浏览、分析和编辑 .NET 程序集（C#、IL、VB）。使用的是 dnSpyEx 的反编译器和 dnlib，所以反编译结果与 dnSpy 图形界面一致。不含调试器。

## 内容

```text
dnspy-mcp/
├── .zcode-plugin/plugin.json   插件清单（userConfig：read_only、lang、max_chars、out_dir、log）
├── .mcp.json                   MCP 服务器 dnspy：bin/dnSpy.Mcp.exe mcp（stdio）
├── bin/                        dnSpy.Mcp（net48，.NET Framework 4.8，Windows 10/11 自带，无需安装运行时）
├── skills/dnspy/SKILL.md       工作流与 IL 编辑规则（处理 .NET 程序集时自动加载）
├── commands/
│   ├── dnspy-decompile.md      /dnspy-decompile <dll> [Type 或 Type::Member] [--il]
│   ├── dnspy-analyze.md        /dnspy-analyze <dll> <成员 / 类型 / 文本>
│   └── dnspy-patch.md          /dnspy-patch <dll> <要改什么>
└── scripts/pack.sh             从 dnSpy 仓库重新构建并复制 bin/
```

## MCP 工具（29 个）

| 分组 | 工具 |
| --- | --- |
| 会话 | `load_assembly`、`unload_assembly`、`list_modules`、`add_search_path`、`get_module_info`、`list_languages` |
| 浏览 | `list_namespaces`、`list_types`、`get_type`、`get_member`、`resolve_token`、`list_resources`、`extract_resource` |
| 反编译 | `decompile`（C# / IL / VB / IL with C#，分页，写文件）、`export_project`（导出为 Visual Studio 工程） |
| 分析 | `find_references`、`find_derived_types`、`search`（名称与字符串字面量，支持正则） |
| 编辑 | `rename_member`、`edit_type`、`edit_method`、`edit_field`、`set_attributes`、`delete_member`、`add_type`、`add_method`、`add_field`、`edit_method_body`、`save_module` |

编辑都在内存中进行，`save_module` 才写盘：不带 `outFile` 时**覆盖原文件且不备份**。保存时保持成员 token 稳定（删除的成员以占位行代替，结果中会报告）；强命名程序集需要 `strongNameKeyFile`。

## 配置（插件设置 → 高级）

| 键 | 默认 | 说明 |
| --- | --- | --- |
| `read_only` | 空 | 设为 `1` 或 `true` 禁用所有修改程序集 / 写文件的工具 |
| `lang` | 空 | 默认语言：`csharp`、`il`、`vb`、`il-with-csharp` |
| `max_chars` | 空 | `decompile` 每次返回的字符上限（默认 60000） |
| `out_dir` | 空 | 相对输出路径（`export_project`、`extract_resource`）的基准目录 |
| `log` | 空 | 服务器诊断日志文件 |

## 命令行

`bin/dnSpy.Mcp.exe` 也可以直接在终端使用（`decompile`、`find-refs`、`search`、`export`、`rename`、`set-body`、`add-method` …），输出 JSON，退出码 0/1/2。完整说明见 dnSpy 仓库中的 `dnSpy/dnSpy.Mcp/README.md`。

## 重新构建

修改 dnSpy 仓库中的 `dnSpy/dnSpy.Mcp` 后：

```bash
bash scripts/pack.sh            # 默认仓库 D:/Projects/VisualStudioProjects/dnSpy
bash scripts/pack.sh /path/to/dnSpy
```

## 许可证

GPL-3.0，与 dnSpy 相同。
