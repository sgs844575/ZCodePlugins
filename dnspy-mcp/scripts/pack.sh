#!/bin/bash
# Copies a Release build of dnSpy.Mcp (net48) from the dnSpy repository into this plugin's bin/.
# Run it after changing dnSpy/dnSpy.Mcp:  bash scripts/pack.sh [path-to-dnSpy-repo]
# The net48 build is bundled because it runs on every Windows with .NET Framework 4.8 (built
# into Windows 10/11) without installing a runtime. The net11.0-windows build needs the .NET 11
# Desktop Runtime.
set -e
REPO="${1:-D:/Projects/VisualStudioProjects/dnSpy}"
PLUGIN="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$REPO/dnSpy/dnSpy.Mcp/bin/Release/net48"

echo "Building dnSpy.Mcp (net48, Release) in $REPO"
dotnet build "$REPO/dnSpy/dnSpy.Mcp/dnSpy.Mcp.csproj" -c Release -f net48 -v q -nologo
[ -f "$SRC/dnSpy.Mcp.exe" ] || { echo "Build output not found: $SRC/dnSpy.Mcp.exe" >&2; exit 1; }

rm -rf "$PLUGIN/bin"
mkdir -p "$PLUGIN/bin"
cp "$SRC"/*.dll "$SRC/dnSpy.Mcp.exe" "$SRC/dnSpy.Mcp.exe.config" "$PLUGIN/bin/"
# The XML doc comments and pdb files aren't needed at runtime
echo "Copied $(ls "$PLUGIN/bin" | wc -l) files, $(du -sm "$PLUGIN/bin" | cut -f1) MB"
"$PLUGIN/bin/dnSpy.Mcp.exe" version
