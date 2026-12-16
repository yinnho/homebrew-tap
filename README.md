# Homebrew Tap for Diting

Official Homebrew tap for **[Diting](https://github.com/yinnho/diting)** — a local, single-binary Rust + V8 information engine for AI agents (zero Chromium, Apache-2.0).

## Install

```bash
brew install yinnho/tap/diting
```

Supports macOS (Apple Silicon & Intel) and Linux (`x86_64` gnu & `arm64` musl) using SHA-256 verified release archives from [yinnho/diting releases](https://github.com/yinnho/diting/releases).

## Quick start

```bash
DITING_BIND=127.0.0.1:8089 diting
curl -sS http://127.0.0.1:8089/health
```

- Homepage: https://diting.aginx.net/
- WPT 47-Suite Scorecard: https://diting.aginx.net/wpt.html
- Repository: https://github.com/yinnho/diting
