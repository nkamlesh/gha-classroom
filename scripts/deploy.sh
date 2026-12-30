#!/usr/bin/env bash
set -euo pipefail
BUCKET="$1"
SHA="$2"
ROOT=/opt/gha-demo
RELEASE="$ROOT/releases/$SHA"
PREVIOUS=""
if [ -L "$ROOT/current" ]; then PREVIOUS="$(readlink -f "$ROOT/current")"; fi
mkdir -p "$RELEASE"
aws s3 cp "s3://$BUCKET/releases/$SHA.tar.gz" /tmp/gha-release.tar.gz
tar -xzf /tmp/gha-release.tar.gz -C "$RELEASE"
python3 -m venv "$RELEASE/.venv"
"$RELEASE/.venv/bin/pip" install -r "$RELEASE/requirements.txt"
ln -sfn "$RELEASE" "$ROOT/current.new"
mv -Tf "$ROOT/current.new" "$ROOT/current"
systemctl restart gha-demo
for i in $(seq 1 15); do
  if curl -fsS http://127.0.0.1:8000/health | grep -q '"status":"ok"'; then
    echo "Healthy deployment $SHA"; exit 0
  fi
  sleep 2
done
echo 'Health check failed' >&2
if [ -n "$PREVIOUS" ] && [ -d "$PREVIOUS" ]; then
  ln -sfn "$PREVIOUS" "$ROOT/current.new"
  mv -Tf "$ROOT/current.new" "$ROOT/current"
  systemctl restart gha-demo
  echo "Rolled back to $PREVIOUS" >&2
fi
exit 1
