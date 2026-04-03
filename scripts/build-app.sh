#!/bin/bash
set -euo pipefail

# Agent Island — .app bundle builder
# Usage: bash scripts/build-app.sh [release|debug]

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
CONFIG="${1:-debug}"

APP_NAME="AgentIsland"
APP_BUNDLE="${PROJECT_DIR}/${APP_NAME}.app"
BUILD_DIR="${PROJECT_DIR}/.build/${CONFIG}"
BINARY="${BUILD_DIR}/${APP_NAME}"
BRIDGE_BINARY="${BUILD_DIR}/AgentIslandBridge"
INFO_PLIST="${PROJECT_DIR}/Sources/AgentIsland/Resources/Info.plist"

echo "=== Building Agent Island (${CONFIG}) ==="

# Step 1: Build
cd "$PROJECT_DIR"
if [ "$CONFIG" = "release" ]; then
    swift build -c release
else
    swift build
fi

# Step 2: Verify binary exists
if [ ! -f "$BINARY" ]; then
    echo "ERROR: Binary not found at ${BINARY}"
    exit 1
fi

# Step 3: Clean old bundle
rm -rf "$APP_BUNDLE"

# Step 4: Create .app structure
mkdir -p "${APP_BUNDLE}/Contents/MacOS"
mkdir -p "${APP_BUNDLE}/Contents/Resources"

# Step 5: Copy files
cp "$BINARY" "${APP_BUNDLE}/Contents/MacOS/${APP_NAME}"
cp "$INFO_PLIST" "${APP_BUNDLE}/Contents/Info.plist"

# Copy bridge binary if it exists
if [ -f "$BRIDGE_BINARY" ]; then
    cp "$BRIDGE_BINARY" "${APP_BUNDLE}/Contents/MacOS/AgentIslandBridge"
fi

# Step 6: Make executable
chmod +x "${APP_BUNDLE}/Contents/MacOS/${APP_NAME}"
if [ -f "${APP_BUNDLE}/Contents/MacOS/AgentIslandBridge" ]; then
    chmod +x "${APP_BUNDLE}/Contents/MacOS/AgentIslandBridge"
fi

echo "=== Build complete ==="
echo "  App: ${APP_BUNDLE}"
echo "  Size: $(du -sh "$APP_BUNDLE" | cut -f1)"
echo ""
echo "To run: open \"${APP_BUNDLE}\""
