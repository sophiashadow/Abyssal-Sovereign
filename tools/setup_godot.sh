#!/usr/bin/env bash
# Download and wire pinned Godot 4.7.2.stable locally into .tools/godot (Linux x86_64).
# Usage: tools/setup_godot.sh [--templates] [--run]
set -eu
cd "$(dirname "$0")/.."

VERSION="4.7.2-stable"
TEMPLATE_DIR_VER="4.7.2.stable"
EDITOR_ZIP="Godot_v${VERSION}_linux.x86_64.zip"
EDITOR_BIN="Godot_v${VERSION}_linux.x86_64"
EDITOR_URL="https://github.com/godotengine/godot-builds/releases/download/${VERSION}/${EDITOR_ZIP}"
TEMPLATES_TPZ="Godot_v${VERSION}_export_templates.tpz"
TEMPLATES_URL="https://github.com/godotengine/godot-builds/releases/download/${VERSION}/${TEMPLATES_TPZ}"

WANT_TEMPLATES=0
WANT_RUN=0
for arg in "$@"; do
  case "$arg" in
    --templates) WANT_TEMPLATES=1 ;;
    --run) WANT_RUN=1 ;;
    -h|--help)
      echo "Usage: $0 [--templates] [--run]"
      echo "  --templates  Also install Godot ${VERSION} export templates under XDG_DATA_HOME"
      echo "  --run        Launch Abyssal Sovereign immediately after setup"
      exit 0
      ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

TOOLS_DIR=".tools"
mkdir -p "$TOOLS_DIR"
touch "$TOOLS_DIR/.gdignore"

download_file() {
  local url="$1" dest="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fL "$url" -o "$dest"
  elif command -v wget >/dev/null 2>&1; then
    wget -O "$dest" "$url"
  else
    echo "Neither curl nor wget is installed." >&2
    exit 1
  fi
}

if [ ! -x "$TOOLS_DIR/$EDITOR_BIN" ]; then
  echo "==> Downloading Godot ${VERSION} for Linux x86_64..."
  download_file "$EDITOR_URL" "$TOOLS_DIR/$EDITOR_ZIP"
  unzip -qo "$TOOLS_DIR/$EDITOR_ZIP" -d "$TOOLS_DIR"
  rm -f "$TOOLS_DIR/$EDITOR_ZIP"
  chmod +x "$TOOLS_DIR/$EDITOR_BIN"
fi
ln -sf "$EDITOR_BIN" "$TOOLS_DIR/godot"
echo "Godot ready: $("$TOOLS_DIR/godot" --version)"

if [ "$WANT_TEMPLATES" -eq 1 ]; then
  DEST_TPL="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/${TEMPLATE_DIR_VER}"
  if [ ! -d "$DEST_TPL" ] || [ -z "$(ls -A "$DEST_TPL" 2>/dev/null)" ]; then
    echo "==> Downloading Godot ${VERSION} export templates..."
    download_file "$TEMPLATES_URL" "$TOOLS_DIR/$TEMPLATES_TPZ"
    STAGE="$TOOLS_DIR/_tpl_stage"
    rm -rf "$STAGE"
    mkdir -p "$STAGE" "$DEST_TPL"
    unzip -qo "$TOOLS_DIR/$TEMPLATES_TPZ" -d "$STAGE"
    mv "$STAGE"/templates/* "$DEST_TPL/"
    rm -rf "$STAGE" "$TOOLS_DIR/$TEMPLATES_TPZ"
  fi
  echo "Export templates ready in $DEST_TPL"
fi

if [ "$WANT_RUN" -eq 1 ]; then
  exec "$TOOLS_DIR/godot" --path .
fi
