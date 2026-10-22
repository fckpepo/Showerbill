#!/bin/sh
# Xcode 26+ embeds companion watch apps in PlugIns, not Watch/.
set -e
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
proj="$root/Banho.xcodeproj/project.pbxproj"
[ -f "$proj" ] || exit 0
python3 - "$proj" <<'PY'
import pathlib, sys
path = pathlib.Path(sys.argv[1])
text = path.read_text()
old = 'dstPath = "$(CONTENTS_FOLDER_PATH)/Watch";'
new = 'dstPath = "";'
if old not in text:
    sys.exit(0)
text = text.replace(old, new)
# The watch copy phase is the one that used subfolder 16 (Products Directory / Watch).
text = text.replace("dstSubfolderSpec = 16;", "dstSubfolderSpec = 13;")
path.write_text(text)
PY
