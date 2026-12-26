---
description: Patch a .NET assembly: change a method body (IL), rename, add or remove members, then save it.
argument-hint: "<assembly.dll> <what to change>"
skills: dnspy
---

Patch a .NET assembly with the `dnspy` MCP server. Follow the `dnspy` skill's editing rules:

$ARGUMENTS

1. `load_assembly` the file and `get_type` / `decompile` the member to see what it is now.
2. For a body change: `decompile` the method with `language: "IL"`, edit that text (labels `IL_xxxx:` are symbolic, instructions can be inserted or removed), then `edit_method_body(module, member, il)`. For other changes use `rename_member`, `edit_method`, `edit_field`, `edit_type`, `set_attributes`, `add_method`, `add_field`, `add_type`, `delete_member`.
3. Read the `warnings` of the result. Then `decompile` the member with `language: "C#"` and show the user what the code is now.
4. Save with `save_module`. Without `outFile` the **original file is overwritten and no backup is made** — unless the user explicitly asked for an in-place edit, save to a copy (`outFile`) or ask first. Strong-named assemblies need `options: {"strongNameKeyFile": "..."}`.
5. Report: the exact change, the saved path, the new tokens, and the `warnings` / `placeholderRows` of the save result.

If the IL can't be assembled or the writer reports an error, the original file is not changed: show the error line and fix the IL instead of retrying blindly.
