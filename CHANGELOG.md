# Changelog

All notable changes to the codcel CLI are documented here.

## 0.2.1 — December 2026

- Long paid runs no longer lose their code. An access token lasts 10 minutes, so a run that took longer failed when it spent its credits, and the generated code was discarded. `codcel generate` now gets a new access token first if the current one has expired or is about to, and tries once more with a new token if the API still refuses it.
- A build newer than the latest release now passes the version check with a warning, instead of being refused as no longer supported. Older versions that are no longer supported are still refused.
- The generated Dioxus web interface is now in the folder `<project>-dx-ui` instead of `<project>-dioxus-fullstack`. The shorter name keeps build paths under the 260-character limit of the Windows linker. Its README explains what to do if the limit is still reached, and that the "dx and dioxus versions are incompatible!" message from a newer 0.7 `dx` is harmless when the build succeeds.
- Generated Java and Kotlin servers read the request body on endpoints without inputs. Before, a client that sent a body, such as `{}`, could now and then get "Connection reset" or a "Content-Length mismatch" instead of the response.
- In the Dioxus web interface, default and test text that contains quotes or backslashes, such as a Windows path, is now written correctly into the code, so the project compiles.
- In the xlwings Excel add-ins, an input named after a Python keyword gets a valid variable name (`not` becomes `not_`).
- The WebAssembly library leaves out cells that only a left-out combined output uses, so it no longer builds with warnings about unused functions.
- Generated projects use updated library versions.
- Dependencies updated.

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
