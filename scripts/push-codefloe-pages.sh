#!/usr/bin/env bash
# Pushes the site built in $1 to the `pages` branch CodeFloe Pages serves. The
# push is forced: the branch only ever holds the latest build. CodeFloe's own
# Actions stay off, since the copy carries .forgejo/ and Forgejo would run the
# forge's CI there in place of pages.yml.
set -euo pipefail
site=$1
: "${DEPLOY_KEY:?DEPLOY_KEY is not set}"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
printf '%s\n' "$DEPLOY_KEY" > "$work/key"
chmod 600 "$work/key"
echo 'codefloe.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF0iVzx4KlQQGYTrEmXBaBQstbwMowbgAEXziPk5DST5' > "$work/known_hosts"

git -C "$site" init -q -b pages
git -C "$site" add -A
git -C "$site" -c user.name=pages -c user.email=pages@codefloe.invalid \
  commit -q -m "Deploy $(git rev-parse --short HEAD)"
GIT_SSH_COMMAND="ssh -i $work/key -o IdentitiesOnly=yes -o UserKnownHostsFile=$work/known_hosts -o StrictHostKeyChecking=yes" \
  git -C "$site" push -q --force git@codefloe.com:polybjorn/strommekalkulator.git pages
echo "pushed $(git -C "$site" ls-files | wc -l | tr -d ' ') files to pages"
