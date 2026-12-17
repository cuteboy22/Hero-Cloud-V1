#!/usr/bin/env bash
set -Eeuo pipefail

URL="https://raw.githubusercontent.com/cuteboy22/Hero-Cloud-V1/main/Hero-Cloud-V1.sh"
WORKDIR="/root/Hero-Cloud-V1"
SCRIPT="$WORKDIR/Hero-Cloud-V1.sh"

if [[ ${EUID:-$(id -u)} -ne 0 ]]; then
  echo "Please run as root."
  exit 1
fi

command -v curl >/dev/null 2>&1 || {
  echo "curl is required: apt-get update && apt-get install -y curl"
  exit 1
}
command -v python3 >/dev/null 2>&1 || {
  echo "python3 is required: apt-get update && apt-get install -y python3"
  exit 1
}

mkdir -p "$WORKDIR"
echo "Downloading Hero Cloud V1..."
curl -fLsS --retry 3 --retry-delay 2 "$URL" -o "$SCRIPT"

python3 - "$SCRIPT" <<'PY'
from pathlib import Path
import re, sys

p = Path(sys.argv[1])
s = p.read_text()
pattern = re.compile(r"(?ms)^hero_row\(\)\s*\{\n.*?^\}\s*$")
replacement = """hero_row(){
  local text="$1" arr="$2" ch key out='' i
  local -n ref="$arr"
  for ((i=0;i<${#text};i++)); do
    ch="${text:i:1}"
    key="${ch^^}"
    if [[ "$ch" == ' ' || "$ch" == '-' ]]; then
      out+='   '
    elif [[ -v "ref[$key]" ]]; then
      out+="${ref[$key]} "
    else
      out+='   '
    fi
  done
  printf '%s' "$out"
}"""
new, count = pattern.subn(lambda _: replacement, s, count=1)
if count != 1:
    raise SystemExit("Could not find exactly one hero_row() function; original file left unchanged.")
p.write_text(new)
PY

chmod 700 "$SCRIPT"
echo "Checking Bash syntax..."
bash -n "$SCRIPT"
echo "Patch applied and Bash syntax check passed."
echo "Starting Hero Cloud V1..."
cd "$WORKDIR"
exec bash "$SCRIPT"
