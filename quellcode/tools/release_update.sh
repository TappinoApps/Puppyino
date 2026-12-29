#!/bin/sh
# Baut ein signiertes Update. Vorher in version.json "build" und "name" erhoehen.
# Aufruf: GODOT=/pfad/godot KEY=/pfad/update-privat.pem tools/release_update.sh ZIELORDNER [kleinste noetige App-Build-Nummer]
set -e
cd "$(dirname "$0")/.."; OUT=$(realpath -m "$1"); MIN=${2:-2}; mkdir -p "$OUT"
B=$(python3 -c "import json;print(json.load(open('version.json'))['build'])")
"$GODOT" --headless --path . --export-pack "Android Test" "$OUT/$B.pck" >/dev/null 2>&1
test -s "$OUT/$B.pck"
OUT="$OUT" B="$B" MIN="$MIN" python3 - <<'P'
import json,os,hashlib,subprocess,base64
o,b=os.environ['OUT'],os.environ['B']; v=json.load(open('version.json'))
p=json.dumps(dict(build=v['build'],name=v['name'],min_base=int(os.environ['MIN']),sha256=hashlib.sha256(open(f'{o}/{b}.pck','rb').read()).hexdigest()))
s=subprocess.run(['openssl','dgst','-sha256','-sign',os.environ['KEY']],input=p.encode(),capture_output=True,check=True).stdout
json.dump(dict(payload=p,signature=base64.b64encode(s).decode()),open(f'{o}/version.json','w'))
P
echo "Update $B: $OUT"
