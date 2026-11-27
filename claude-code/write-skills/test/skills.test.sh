#!/bin/sh
# Each skill the buttons name exists, with a name matching its folder and a description.
here=$(cd "$(dirname "$0")" && pwd)
status=0
for s in write-md write-pdf; do
  f="$here/../skills/$s/SKILL.md"
  if [ ! -f "$f" ]; then echo "FAIL: $s: no SKILL.md"; status=1; continue; fi
  grep -qx "name: $s" "$f" || { echo "FAIL: $s: name does not match the folder"; status=1; }
  grep -q '^description: .\{40,\}' "$f" || { echo "FAIL: $s: no description"; status=1; }
done
[ $status -eq 0 ] && echo PASS
exit $status
