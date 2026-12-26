---
description: Analyze a .NET assembly: find where a member is used, who inherits a type, search strings and names.
argument-hint: "<assembly.dll> <what to find: member, type, text or regex>"
skills: dnspy
---

Analyze a .NET assembly with the `dnspy` MCP server (load it with `load_assembly` first):

$ARGUMENTS

Choose the tool by what is asked:
- **Where is X used / who calls X**: `find_references` with `member` (or `type` for a type). Report the callers grouped by type, with the instruction and offset.
- **Who inherits / implements X**: `find_derived_types` (`includeIndirect: true` for the whole chain).
- **Find a name**: `list_types` with `filter`, or `search` with `kinds: ["type", "method", "field"]`.
- **Find text (passwords, URLs, messages, keys)**: `search` with `kinds: ["string"]`, `regex: true` for patterns. Report the literal, the member that contains it and its token.
- **What is token 0x…**: `resolve_token`.
- **Assembly overview**: `get_module_info` (references, target framework, entry point), `list_resources`.

Always start from `list_modules` to get the `module` id. Quote the exact results (names, tokens, signatures) in the answer; don't guess a member name, look it up with `get_type` / `get_member`.
