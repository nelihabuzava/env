#!/bin/bash
# Stable indirection for the caveman plugin's statusline script.
# Plugin cache dirs are content-hash-named and change on every plugin update
# (${CLAUDE_PLUGIN_ROOT} only expands inside plugin.json hooks, not here in
# settings.json), so resolve whichever hash dir currently exists at run time
# instead of hardcoding one.
real=$(ls -dt "$HOME"/.claude/plugins/cache/caveman/caveman/*/src/hooks/caveman-statusline.sh 2>/dev/null | head -1)
[ -n "$real" ] && exec bash "$real"
