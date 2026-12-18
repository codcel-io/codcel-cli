#!/usr/bin/env bash
# Builds and pushes ghcr.io/codcel-io/codcel:<version> (and :latest) for
# linux/amd64 and linux/arm64 from the published GitHub release.
#
#   ./scripts/publish-docker.sh 0.2.0            # also tags :latest
#   ./scripts/publish-docker.sh 0.2.0 --no-latest
#
# One-time setup:
#   docker buildx create --use
#   echo "$GHCR_PAT" | docker login ghcr.io -u <github-user> --password-stdin
#     (a token with the write:packages scope)
#   After the first push, set the package's visibility to Public in the
#   package settings (github.com/codcel-io?tab=packages).
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION=${1:?usage: publish-docker.sh <version> [--no-latest]}
VERSION=${VERSION#v}
IMAGE=ghcr.io/codcel-io/codcel

tags=(-t "${IMAGE}:${VERSION}")
[[ "${2:-}" == "--no-latest" ]] || tags+=(-t "${IMAGE}:latest")

docker buildx build \
  --platform linux/amd64,linux/arm64 \
  --build-arg VERSION="${VERSION}" \
  "${tags[@]}" \
  --push .

echo "Pushed ${IMAGE}:${VERSION}. Verify with:"
echo "  docker run --rm ${IMAGE}:${VERSION} --version"
