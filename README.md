# Codcel CLI

`codcel` transpiles Excel workbooks into production-ready source code — a Rust calculation
library plus optional Java, Kotlin, C#, Visual Basic, Python, Go, Swift, TypeScript and
JavaScript libraries, REST servers, web clients, an OpenAPI document and more — that calculates
exactly what Excel calculates.

This repository publishes the CLI's releases, install scripts and Docker image.
**Documentation: [docs.codcel.io/cli](https://docs.codcel.io/cli/)**

## Install

macOS and Linux:

```bash
curl -fsSL https://codcel.io/install.sh | sh
```

Windows (PowerShell):

```powershell
irm https://codcel.io/install.ps1 | iex
```

Homebrew:

```bash
brew install codcel-io/tap/codcel
```

Docker:

```bash
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD:/work" ghcr.io/codcel-io/codcel generate model.xlsx
```

Or download an archive for your platform from [Releases](https://github.com/codcel-io/codcel-cli/releases)
and verify it against `SHA256SUMS`:

| Platform | Archive |
|----------|---------|
| macOS, Apple silicon | `codcel-<version>-aarch64-apple-darwin.tar.gz` |
| macOS, Intel | `codcel-<version>-x86_64-apple-darwin.tar.gz` |
| Linux, x86_64 (static) | `codcel-<version>-x86_64-unknown-linux-musl.tar.gz` |
| Linux, arm64 (static) | `codcel-<version>-aarch64-unknown-linux-musl.tar.gz` |
| Windows, x86_64 | `codcel-<version>-x86_64-pc-windows-msvc.zip` |

## Quick start

```bash
codcel generate model.xlsx                        # Rust calculation library
codcel targets                                    # everything else you can generate
codcel generate model.xlsx --targets python,typescript-client
```

Without credentials, generated code carries a Non-Commercial license notice. Sign in with
`codcel login`, or in CI/CD set `CODCEL_TOKEN` to an API token from your Codcel account
(**Account → API tokens**), to generate commercially licensed code using your organization's
credits. See [CI/CD Pipelines](https://docs.codcel.io/ci-cd/).

## Support

Report problems with the CLI or the install scripts in this repository's issues. For account,
billing and licensing questions, contact Codcel through [codcel.io](https://codcel.io).

## License

The install scripts and Dockerfile in this repository are available under the MIT license (see
`LICENSE`). The `codcel` binaries are proprietary software of Codcel; their use is governed by
the license terms at [codcel.io](https://codcel.io).
