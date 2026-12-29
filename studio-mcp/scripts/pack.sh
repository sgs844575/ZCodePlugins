#!/bin/bash
# Publishes AssetStudio.CLI (Release) from the Studio repository and copies it into this plugin's bin/.
# Run it after changing the Studio repository:  bash scripts/pack.sh [path-to-Studio-repo]
# The server runs as a 64-bit process, so the x86 native libraries are left out.
set -e
REPO="${1:-D:/Projects/VisualStudioProjects/Studio}"
PLUGIN="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$REPO/AssetStudio.CLI/bin/Release/net11.0-windows/publish"

echo "Publishing AssetStudio.CLI (Release) in $REPO"
dotnet publish "$REPO/AssetStudio.CLI" -c Release -v q -nologo
[ -f "$OUT/AssetStudio.CLI.exe" ] || { echo "Publish output not found: $OUT/AssetStudio.CLI.exe" >&2; exit 1; }

rm -rf "$PLUGIN/bin"
mkdir -p "$PLUGIN/bin"
cp -r "$OUT"/. "$PLUGIN/bin/"
rm -rf "$PLUGIN/bin/x86" "$PLUGIN/bin/runtimes/win-x86" "$PLUGIN/bin/AssetStudio.CLI.pdb"
echo "Copied $(find "$PLUGIN/bin" -type f | wc -l) files, $(du -sm "$PLUGIN/bin" | cut -f1) MB"

"$PLUGIN/bin/AssetStudio.CLI.exe" --version
# One MCP message through stdin proves the server answers
echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"pack","version":"0"}}}' \
  | "$PLUGIN/bin/AssetStudio.CLI.exe" mcp 2>/dev/null | grep -q '"serverInfo":{"name":"AssetStudio.CLI"' && echo "MCP server answers"
