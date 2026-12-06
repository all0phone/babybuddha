#!/bin/bash
# 새 게임 판을 GitHub Pages(all0phone/babybuddha)에 올린다. 수파베이스에는 올리지 않는다.
#   ./publish_github.sh [원본 index.html 경로]   (기본: ../baby-buddha-rpg/index.html)
set -e
export PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH"
H="$(cd "$(dirname "$0")" && pwd)"; SRC="${1:-$H/../baby-buddha-rpg/index.html}"; cd "$H"
cp "$SRC" index.html
python3 - <<'PY'
import re
p="index.html"; s=open(p,encoding="utf-8").read()
new='const BGMURL=/^https?:$/.test(location.protocol)?"audio/":"https://all0phone.github.io/babybuddha/audio/";'
s2,n=re.subn(r'const BGMURL="[^"]*";',new,s); assert n==1,n
open(p,"w",encoding="utf-8").write(s2)
PY
SHA=$(shasum -a 256 index.html | cut -d' ' -f1)
printf '{"v":"%s","sha256":"%s","file":"index.html","at":"%s"}\n' "${SHA:0:12}" "$SHA" "$(date -u +%FT%TZ)" > version.json
git add -A && git -c user.name=all0phone -c user.email=344790366+all0phone@users.noreply.github.com commit -m "게임 새 판 ${SHA:0:12}" && git push origin main
echo "올림: v=${SHA:0:12}  https://all0phone.github.io/babybuddha/"
