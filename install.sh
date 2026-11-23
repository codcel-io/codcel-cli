#!/bin/sh
# Installs the codcel CLI on macOS and Linux.
#
#   curl -fsSL https://codcel.io/install.sh | sh
#
# Environment variables:
#   CODCEL_VERSION      version to install, e.g. 0.2.0 (default: latest release)
#   CODCEL_INSTALL_DIR  where to put the binary
#                       (default: /usr/local/bin as root, else ~/.local/bin)
#   CODCEL_DOWNLOAD_BASE  mirror of the GitHub releases URL, for networks without
#                       GitHub access; laid out as <base>/download/v<version>/<file>
#
# The download is verified against the release's SHA256SUMS before installing.
set -eu

REPO="codcel-io/codcel-cli"
BASE="${CODCEL_DOWNLOAD_BASE:-https://github.com/${REPO}/releases}"
BASE="${BASE%/}"

say() { printf '%s\n' "$*" >&2; }
fail() { say "error: $*"; exit 1; }

fetch() { # fetch URL [OUTPUT]
  if command -v curl >/dev/null 2>&1; then
    if [ -n "${2:-}" ]; then curl -fsSL --retry 3 -o "$2" "$1"; else curl -fsSL --retry 3 "$1"; fi
  elif command -v wget >/dev/null 2>&1; then
    if [ -n "${2:-}" ]; then wget -q -O "$2" "$1"; else wget -q -O - "$1"; fi
  else
    fail "curl or wget is required"
  fi
}

latest_version() {
  # Follow the /releases/latest redirect instead of calling the GitHub API,
  # which is rate limited for anonymous clients such as CI runners.
  if command -v curl >/dev/null 2>&1; then
    url=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "${BASE}/latest")
  else
    url=$(wget -q -S -O /dev/null "${BASE}/latest" 2>&1 | sed -n 's/^ *[Ll]ocation: //p' | tail -1)
  fi
  v=${url##*/v}
  case "$v" in
    [0-9]*) printf '%s' "$v" ;;
    *) fail "could not determine the latest version (got '$url'); set CODCEL_VERSION" ;;
  esac
}

os=$(uname -s)
arch=$(uname -m)
case "$os" in
  Darwin) os_part="apple-darwin" ;;
  Linux) os_part="unknown-linux-musl" ;;
  *) fail "unsupported operating system: $os (on Windows use install.ps1)" ;;
esac
case "$arch" in
  x86_64 | amd64) arch_part="x86_64" ;;
  arm64 | aarch64) arch_part="aarch64" ;;
  *) fail "unsupported architecture: $arch" ;;
esac
target="${arch_part}-${os_part}"

version=${CODCEL_VERSION:-}
version=${version#v}
[ -n "$version" ] || version=$(latest_version)

if [ -n "${CODCEL_INSTALL_DIR:-}" ]; then
  dir=$CODCEL_INSTALL_DIR
elif [ "$(id -u)" = "0" ]; then
  dir=/usr/local/bin
else
  dir="$HOME/.local/bin"
fi

archive="codcel-${version}-${target}.tar.gz"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

say "Installing codcel ${version} (${target}) into ${dir}"
fetch "${BASE}/download/v${version}/${archive}" "$tmp/$archive" || fail "download failed: ${BASE}/download/v${version}/${archive}"
fetch "${BASE}/download/v${version}/SHA256SUMS" "$tmp/SHA256SUMS" || fail "could not download SHA256SUMS"

expected=$(awk -v f="$archive" '$2 == f || $2 == "*"f { print $1 }' "$tmp/SHA256SUMS")
[ -n "$expected" ] || fail "${archive} is not listed in SHA256SUMS"
if command -v sha256sum >/dev/null 2>&1; then
  actual=$(sha256sum "$tmp/$archive" | awk '{ print $1 }')
elif command -v shasum >/dev/null 2>&1; then
  actual=$(shasum -a 256 "$tmp/$archive" | awk '{ print $1 }')
else
  fail "sha256sum or shasum is required to verify the download"
fi
[ "$expected" = "$actual" ] || fail "checksum mismatch for ${archive} (expected ${expected}, got ${actual})"

tar -xzf "$tmp/$archive" -C "$tmp"
mkdir -p "$dir"
if [ -w "$dir" ]; then
  install -m 0755 "$tmp/codcel" "$dir/codcel"
else
  fail "${dir} is not writable; set CODCEL_INSTALL_DIR or run with sudo"
fi

"$dir/codcel" --version >&2 || fail "the installed binary does not run"

case ":${PATH}:" in
  *":${dir}:"*) ;;
  *) say "Add ${dir} to your PATH, e.g.: export PATH=\"${dir}:\$PATH\"" ;;
esac
say "Done. Run 'codcel --help' to get started."
