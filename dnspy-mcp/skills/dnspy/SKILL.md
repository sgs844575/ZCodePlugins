---
name: dnspy
description: Decompile, browse, analyze and edit .NET assemblies (.dll/.exe) with the headless dnSpy MCP server (dnSpy.Mcp). Use when the user wants to see C#/IL/VB code of a .NET assembly without source, find where a type or member is used, search strings or names, extract resources, export a project, or patch an assembly (rename, edit IL, add members, save). Triggers: decompile, 反编译, dnSpy, IL, .NET assembly, dll/exe analysis, find references, patch method body.
---

# dnSpy (headless) — decompile and edit .NET assemblies

The MCP server `dnspy` (tools are named `mcp__dnspy-mcp_dnspy__<tool>`, e.g. `load_assembly`,
`decompile`, `get_type`, `find_references`, `edit_method_body`, `save_module`) is dnSpy's
decompiler and assembly editor without the GUI. It works on any .NET assembly: .NET Framework,
.NET (Core), C#, VB, F#, managed C++. There is no debugger.

## Workflow

1. **Load**: `load_assembly(path)` → returns a `module` id (a number). Every other tool takes
   `module` (the id, the path or the file name). Dependencies are resolved from the file's
   directory, the .NET reference packs, the GAC and `add_search_path` directories.
2. **Orient**: `list_namespaces`, `list_types` (use `filter`/`regex`), `get_type` (all members
   with tokens), `get_module_info` (references, target framework), `list_resources`.
3. **Read**: `decompile` with `type`, `member`, `namespace`, or `token`. Language `C#`
   (default), `IL`, `VB`, `IL with C#`. Output is truncated at `maxChars` (default 60000):
   call again with `offset = nextOffset`, or write to `outFile`. `export_project` writes a
   whole Visual Studio project.
4. **Analyze**: `find_references` (who uses a member/type), `find_derived_types`,
   `search` (names and string literals, `kinds: ["string"]` for ldstr/const strings,
   `regex: true` for regular expressions), `resolve_token` (what a token like `0x06000001` is).
5. **Edit** (if not read-only): edits are **in memory** until `save_module`. After an edit,
   `decompile` the member with `language: "C#"` to check it, then `save_module` (overwrites the
   original unless `outFile` is given; tokens of new members become valid only after saving).

Pick members by `token` (exact, from `get_type`/`resolve_token`) or by name: `type` =
`Namespace.Type` (nested: `Outer.Inner` or `Outer/Inner`), `member` = `Namespace.Type::Member`,
overloads with parameters `Type::Foo(int32, string)`. Name matching ignores case.

## Editing rules

- **Bodies are IL.** `decompile` the method with `language: "IL"`, change the text, and send it
  back with `edit_method_body(module, member, il)`. Labels (`IL_0000:`) are symbolic: insert or
  remove instructions without renumbering. Short branches (`br.s`, `leave.s`) are
  automatically widened. Exception handlers: `.try { ... } catch Type { ... }`, `finally`,
  `fault`, `filter { ... } catch { ... }`. Directives: `.maxstack`, `.locals init (...)`.
  The method header (`.method ... cil managed`) and `//` comments are accepted and ignored.
- **Types in IL syntax**: `int32`, `string`, `float64`, `class [System.Runtime]System.String`,
  `Ns.Type`1<int32>`, arrays `int32[]`, byrefs `int32&`, generic variables `!0`/`!!0` or
  `!T`/`!!T`. Members: `call void [System.Console]System.Console::WriteLine(string)`,
  `ldfld int32 Namespace.Type::field`, `newobj instance void [Asm]Ns.Type::.ctor(int32)`.
- **New members**: `add_type`, `add_method` (`declaration: "public static int32 Add(int32 a,
  int32 b)"`, `il: "ldarg.0\nldarg.1\nadd\nret"`), `add_field` (`fieldType`, optional
  `constant`). Modifiers with `edit_type`/`edit_method`/`edit_field` (`visibility`, `addFlags`,
  `removeFlags`, `addImplFlags`), `set_attributes`, `rename_member`, `delete_member`.
- **Saving**: `save_module(module)` keeps tokens stable by default (`preserveTokens`); deleted
  members become placeholder rows (`dummy` types) that the result reports. Save with
  `options: {"preserveTokens": false}` to drop them. Strong-named assemblies lose their
  signature unless `options: {"strongNameKeyFile": "key.snk"}` is given. `writePdb` is off by
  default, so local variable names from the PDB are lost after an in-place save.
- The result of every edit has a `warnings` array. Read it: it reports ignored directives,
  calculated `maxstack`, and references written with the wrong assembly (the reference was
  corrected to the assembly that defines the type).

## Tips

- Prefer `get_type` for an overview (cheap) over `decompile` of a big type.
- For big decompiles use `maxChars` and `offset`, or `outFile` and read the file.
- When a type can't be resolved (`Can't resolve the type ...`), `load_assembly` the assembly
  that defines it or `add_search_path` its directory.
- Edits are not undoable except by `unload_assembly` + `load_assembly` again **before saving**.
  Work on a copy of the assembly when the user wants to keep the original.
- The CLI does the same outside MCP: `dnSpy.Mcp decompile app.dll --typeNs.Type` — see
  `${ZCODE_PLUGIN_ROOT}/README.md`.

## Example

```
load_assembly(path="C:/app/MyApp.dll")                 → module id 1
list_types(module=1, filter="License")
get_type(module=1, type="MyApp.LicenseChecker")        → members + tokens
decompile(module=1, member="MyApp.LicenseChecker::Validate")
find_references(module=1, member="MyApp.LicenseChecker::Validate")
decompile(module=1, member="MyApp.LicenseChecker::Validate", language="IL")
edit_method_body(module=1, member="MyApp.LicenseChecker::Validate", il="ldc.i4.1\nret")
decompile(module=1, member="MyApp.LicenseChecker::Validate", language="C#")
save_module(module=1)
```
