#!/usr/bin/env sh
# Install the C3 language server (github.com/tonis2/lsp) onto your PATH as `c3-lsp`.
# Works on macOS, Linux, and Windows via Git Bash/MSYS2/Cygwin/WSL.
# For native Windows (PowerShell/cmd), use install.ps1 instead.
#
#   sh install.sh                     # installs to ~/.local/bin
#   INSTALL_DIR=/usr/local/bin sh install.sh
#   VERSION=v0.2.2 sh install.sh      # pin a release instead of using latest
#
set -eu

REPO="tonis2/lsp"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"
VERSION="${VERSION:-latest}"

for cmd in curl unzip; do
    command -v "$cmd" >/dev/null 2>&1 || { echo "error: '$cmd' is required but not installed" >&2; exit 1; }
done

exe=""
case "$(uname -s)" in
    Darwin) os=macos ;;
    Linux)  os=linux ;;
    MINGW*|MSYS*|CYGWIN*|Windows_NT) os=windows; exe=".exe" ;;
    *)      echo "error: unsupported OS '$(uname -s)'. On native Windows, run install.ps1 instead." >&2; exit 1 ;;
esac

case "$(uname -m)" in
    arm64|aarch64) arch=aarch64 ;;
    x86_64|amd64)  arch=x86_64 ;;
    *)             echo "error: unsupported architecture '$(uname -m)'" >&2; exit 1 ;;
esac

# Windows releases are x86_64-only; ARM Windows runs them through x64 emulation.
[ "$os" = windows ] && arch=x86_64

asset="c3-lsp-${os}-${arch}"

if [ "$VERSION" = latest ]; then
    api="https://api.github.com/repos/$REPO/releases/latest"
else
    api="https://api.github.com/repos/$REPO/releases/tags/$VERSION"
fi

echo "Looking up $asset ($VERSION) ..."
url=$(curl -fsSL "$api" \
    | tr ',' '\n' \
    | grep '"browser_download_url"' \
    | sed 's/.*"browser_download_url": *"\([^"]*\)".*/\1/' \
    | grep "/${asset}" \
    | head -n 1)

if [ -z "$url" ]; then
    echo "error: no release asset matching '$asset' found at $api" >&2
    echo "       available assets are listed at https://github.com/$REPO/releases" >&2
    exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

echo "Downloading $url"
curl -fsSL -o "$tmp/c3lsp.zip" "$url"
unzip -qo "$tmp/c3lsp.zip" -d "$tmp"

# The release archive ships the binary as `lsp`; Claude Code invokes it as `c3-lsp`.
bin=$(find "$tmp" -type f \( -name lsp -o -name 'lsp.exe' -o -name c3-lsp \) | head -n 1)
[ -n "$bin" ] || { echo "error: no server binary found inside the archive" >&2; exit 1; }

mkdir -p "$INSTALL_DIR"
cp "$bin" "$INSTALL_DIR/c3-lsp$exe"
chmod +x "$INSTALL_DIR/c3-lsp$exe"
# Downloaded binaries are quarantined on macOS; Gatekeeper would block the exec.
[ "$os" = macos ] && xattr -d com.apple.quarantine "$INSTALL_DIR/c3-lsp" 2>/dev/null || true

echo "Installed: $INSTALL_DIR/c3-lsp$exe ($("$INSTALL_DIR/c3-lsp$exe" --version 2>/dev/null || echo '?'))"

if ! command -v c3-lsp >/dev/null 2>&1; then
    echo
    echo "WARNING: $INSTALL_DIR is not on your PATH. Add it, e.g.:"
    case "$(basename "${SHELL:-sh}")" in
        zsh)  echo "    echo 'export PATH=\"$INSTALL_DIR:\$PATH\"' >> ~/.zshrc && exec zsh" ;;
        fish) echo "    fish_add_path $INSTALL_DIR" ;;
        *)    echo "    echo 'export PATH=\"$INSTALL_DIR:\$PATH\"' >> ~/.bashrc && exec bash" ;;
    esac
    echo "Claude Code launches the server by bare name, so this step is required."
fi
