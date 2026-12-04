#!/usr/bin/env bash
# Assembles the served site into $1 with the current EUR/NOK rate, for GitHub
# Pages (pages.yml) and CodeFloe Pages (the forge CI) alike. The rate is fetched
# here rather than committed because the forge's CI token cannot push to
# protected main; a failed fetch fails the build, which leaves the previous
# deployment and its rate live.
set -euo pipefail
out=$1
mkdir -p "$out"
git ls-files -z -- ':!:.*' ':!:scripts' ':!:*.md' ':!:package.json' \
  | tar --null -T - -cf - | tar -xf - -C "$out"

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
src='https://api.frankfurter.dev/v1/latest?from=EUR&to=NOK'
curl -sSfL --retry 3 "$src" > "$tmp"
python3 - "$tmp" "$out/exchange-rate.json" "$src" <<'PY'
import json, sys
r = json.load(open(sys.argv[1]))
rate, date = r['rates']['NOK'], r['date']
if not isinstance(rate, (int, float)) or rate <= 0 or not date:
  sys.exit('unexpected response: %r' % r)
with open(sys.argv[2], 'w') as f:
  json.dump({'eur_nok': rate, 'updated': date, 'source': sys.argv[3]}, f, indent=2)
  f.write('\n')
print('EUR/NOK %s (%s)' % (rate, date))
PY
