#!/usr/bin/env bash
# Back up the memory volumes to a folder. Copies older than 14 days are deleted.
# Usage: ./backup.sh <backup-folder>
set -euo pipefail

[ $# -eq 1 ] || { echo "usage: $0 <backup-folder>" >&2; exit 2; }
mkdir -p "$1"
dest=$(cd "$1" && pwd)
cd "$(dirname "$0")"

name="mem0-$(date +%Y-%m-%d-%H%M%S).tar.gz"
trap 'docker compose start >/dev/null' EXIT
docker compose stop >/dev/null
(umask 077 && docker run --rm -v mem0_qdrant:/v/qdrant:ro -v mem0_history:/v/history:ro \
  debian:stable-slim tar -C /v -cz . > "$dest/$name.partial")
mv "$dest/$name.partial" "$dest/$name"
find "$dest" -maxdepth 1 -name 'mem0-*.tar.gz' -mtime +14 -delete
echo "$dest/$name"
