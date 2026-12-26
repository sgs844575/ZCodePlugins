---
description: Decompile a type, method or whole assembly of a .NET assembly to C# (or IL / VB).
argument-hint: "<assembly.dll> [Type or Type::Member] [--il]"
skills: dnspy
---

Decompile .NET code with the `dnspy` MCP server (load the assembly first with `load_assembly`):

$ARGUMENTS

- If only an assembly is given: `list_namespaces` and `list_types` first, show the types, then decompile the entry point or the most interesting type.
- If a type is given (`Namespace.Type`, nested with `.` or `/`): `decompile` with `type`.
- If a member is given (`Namespace.Type::Member`): `decompile` with `member`.
- `--il` / `IL`: use `language: "IL"` (the text can be edited and sent back with `edit_method_body`), `--vb`: Visual Basic.
- Output longer than `maxChars` is truncated: continue with `offset = nextOffset` until `truncated` is false, or write to `outFile`.
- Show the code in a code block with the language tag (`csharp`, `cil`, `vbnet`). Don't summarize it away unless asked.
