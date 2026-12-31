#!/usr/bin/env bash
# Blender'ı Python paketi olarak kurar (yalnız modelleme kartlarında).
set -euo pipefail
python3 -c "import bpy" 2>/dev/null && { echo "Blender hazır"; exit 0; }
python3 -c 'import sys; assert sys.version_info[:2]==(3,13), "bpy 5.3.1 Python 3.13 ister; sürüm: "+sys.version'
pip install --quiet --break-system-packages -r "$(dirname "$0")/requirements.txt" 2>&1 | grep -v WARNING | tail -2 || true
python3 -c "import bpy; print('Kuruldu:', bpy.app.version_string)"
