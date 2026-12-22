#!/usr/bin/env bash
# ============================================================
# Neovim Environment Bootstrap
# ------------------------------------------------------------
# User-space setup for external dependencies used by this config:
#   - Go toolchain (gopls / goimports / gofumpt runtime)
#   - npm + Node provider ("neovim" npm package)
#   - Python provider venv (pynvim)
#   - tree-sitter CLI
#   - Mason tools and Treesitter parsers via headless Neovim
#
# Idempotent: already-installed tools are skipped. No sudo required.
# ============================================================
set -euo pipefail

GO_VERSION="${GO_VERSION:-1.27.5}"

export PATH="$HOME/.local/bin:$HOME/.local/share/pnpm/bin:$PATH"
mkdir -p "$HOME/.local/bin"

log() {
    printf '\n==> %s\n' "$*"
}

# ------------------------------------------------------------
# 1. Go toolchain (user-local under ~/.local/go)
# ------------------------------------------------------------
if ! command -v go >/dev/null 2>&1; then
    if [ -x "$HOME/.local/go/bin/go" ]; then
        log "Linking existing Go toolchain"
    else
        case "$(uname -m)" in
            x86_64) GOARCH="amd64" ;;
            aarch64 | arm64) GOARCH="arm64" ;;
            *)
                echo "Unsupported architecture: $(uname -m)" >&2
                exit 1
                ;;
        esac
        log "Installing Go ${GO_VERSION} (linux/${GOARCH})..."
        tmpdir="$(mktemp -d)"
        trap 'rm -rf "$tmpdir"' EXIT
        curl -fsSL "https://go.dev/dl/go${GO_VERSION}.linux-${GOARCH}.tar.gz" -o "$tmpdir/go.tar.gz"
        rm -rf "$HOME/.local/go"
        tar -C "$HOME/.local" -xzf "$tmpdir/go.tar.gz"
        rm -rf "$tmpdir"
        trap - EXIT
    fi
    ln -sf "$HOME/.local/go/bin/go" "$HOME/.local/bin/go"
    ln -sf "$HOME/.local/go/bin/gofmt" "$HOME/.local/bin/gofmt"
fi
go version

# ------------------------------------------------------------
# 2. npm + Node provider (neovim npm package)
# ------------------------------------------------------------
if ! command -v npm >/dev/null 2>&1; then
    if ! command -v pnpm >/dev/null 2>&1; then
        echo "Neither npm nor pnpm found. Install Node.js/npm or pnpm first." >&2
        exit 1
    fi
    log "Installing npm via pnpm..."
    pnpm add -g npm
    hash -r
fi

npm config set prefix "$HOME/.local"
NPM_ROOT="$(npm root -g)"
if [ ! -f "$NPM_ROOT/neovim/bin/cli.js" ]; then
    log "Installing Node provider (neovim npm package)..."
    npm install -g neovim
fi
npm --version

# ------------------------------------------------------------
# 3. Python provider venv (pynvim)
# ------------------------------------------------------------
VENV="$HOME/.local/share/nvim/venv"
if ! "$VENV/bin/python3" -c 'import pynvim' >/dev/null 2>&1; then
    log "Creating Python venv and installing pynvim..."
    python3 -m venv "$VENV"
    "$VENV/bin/pip" install -q --upgrade pip pynvim
fi

# ------------------------------------------------------------
# 4. tree-sitter CLI (required by nvim-treesitter)
# ------------------------------------------------------------
if ! command -v tree-sitter >/dev/null 2>&1; then
    if command -v npm >/dev/null 2>&1; then
        log "Installing tree-sitter-cli via npm..."
        npm install -g tree-sitter-cli
    elif command -v cargo >/dev/null 2>&1; then
        log "Installing tree-sitter-cli via cargo..."
        cargo install tree-sitter-cli --locked
    else
        echo "tree-sitter CLI is required. Install it with npm or cargo, or via your package manager." >&2
        exit 1
    fi
fi
tree-sitter --version

# ------------------------------------------------------------
# 5. Mason tools + Treesitter parsers
# ------------------------------------------------------------
if command -v nvim >/dev/null 2>&1; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    log "Installing Mason tools and Treesitter parsers..."
    nvim --headless -c "luafile ${SCRIPT_DIR}/bootstrap.lua" -c "qa!"
else
    echo "nvim not found; skipping Mason tools and Treesitter parsers." >&2
fi

log "Bootstrap complete."
