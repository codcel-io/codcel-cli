#!/bin/sh
# `docker run <image> generate model.xlsx` runs `codcel generate model.xlsx`.
# CI systems that run their own shell through the image (`sh -c …`, `bash`)
# get that command executed as is.
set -e
if [ "$#" -eq 0 ] || [ "${1#-}" != "$1" ] || ! command -v "$1" >/dev/null 2>&1; then
  set -- codcel "$@"
fi
exec "$@"
