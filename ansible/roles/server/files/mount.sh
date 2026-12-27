#!/usr/bin/env bash
# Uso: mount.sh <atributo-con-el-bucket> <punto>. SOLO LECTURA: ambos buckets tienen retención.
set -euo pipefail
bucket="$(curl -sf -H 'Metadata-Flavor: Google' \
  "http://metadata.google.internal/computeMetadata/v1/instance/attributes/${1}")"
exec gcsfuse --foreground -o ro,allow_other --implicit-dirs "$bucket" "$2"
