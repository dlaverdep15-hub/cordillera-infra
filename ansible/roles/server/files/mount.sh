#!/usr/bin/env bash
# Monta el bucket en /app-pipe SOLO LECTURA: Cloud Storage FUSE no escribe en buckets con retención.
set -euo pipefail
bucket="$(curl -sf -H 'Metadata-Flavor: Google' \
  http://metadata.google.internal/computeMetadata/v1/instance/attributes/receipts-bucket)"
exec gcsfuse --foreground -o ro,allow_other --implicit-dirs "$bucket" /app-pipe
