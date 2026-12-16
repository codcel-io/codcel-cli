# Changelog

All notable changes to the codcel CLI are documented here.

## 0.2.0 — December 2026

First public release of the CLI.

- `codcel generate` with every option of the desktop app, target selection (`--targets`),
  project files (`--config`, the desktop app's `codcel.toml`), `--dry-run`, `--max-credits`,
  `--require-auth`, `--output-format json` and documented exit codes.
- Authentication with API tokens (`CODCEL_TOKEN`, `--token-file`) for CI/CD, and `codcel login`
  (email link) for workstations.
- `codcel targets`, `codcel credits`, `codcel auth status`, `codcel detect-io`, `codcel init`,
  `codcel completions`.
- Install scripts for macOS, Linux and Windows, a Homebrew tap and a Docker image.
