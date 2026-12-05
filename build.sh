#!/bin/bash
set -euo pipefail

# Build script for macOS Intel application (minimum version 13)
# This script builds a Swift application targeting macOS Intel architecture

APP_NAME="${APP_NAME:-MyApp}"
BUILD_CONFIG="${BUILD_CONFIG:-release}"
DEPLOYMENT_TARGET="${DEPLOYMENT_TARGET:-13.0}"
ARCH="${ARCH:-x86_64}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if we're in a Swift package directory
if [ ! -f "Package.swift" ]; then
    print_error "Package.swift not found. Run this script from the project root."
    exit 1
fi

print_status "Building $APP_NAME for macOS Intel ($ARCH) - Minimum version: $DEPLOYMENT_TARGET"

# Clean previous builds
print_status "Cleaning previous builds..."
swift package clean

# Build the application
print_status "Building $BUILD_CONFIG configuration..."
swift build -c "$BUILD_CONFIG" \
    -Xswiftc "-target" \
    -Xswiftc "x86_64-apple-macosx$DEPLOYMENT_TARGET" \
    -Xlinker "-segment_base" \
    -Xlinker "0x100000000"

# Find the built binary
BIN_DIR=$(swift build -c "$BUILD_CONFIG" --show-bin-path)
BINARY_PATH="$BIN_DIR/$APP_NAME"

if [ ! -f "$BINARY_PATH" ]; then
    print_error "Build failed: Binary not found at $BINARY_PATH"
    exit 1
fi

# Create build artifacts directory
ARTIFACTS_DIR="./build_artifacts"
mkdir -p "$ARTIFACTS_DIR"

# Code signing (optional - requires valid developer identity)
if command -v security &> /dev/null; then
    IDENTITY=$(security find-identity -v -p codesigning 2>/dev/null | grep -v CSSMERR | sed -n 's/.*"\(Apple Development: .*\)"/\1/p' | head -n 1)
    if [ -n "$IDENTITY" ]; then
        print_status "Code signing with: $IDENTITY"
        codesign --force --sign "$IDENTITY" --options runtime "$BINARY_PATH"
    else
        print_warning "No code signing identity found. Skipping code signing."
    fi
fi

# Create a DMG package (optional)
if command -v hdiutil &> /dev/null; then
    DMG_NAME="build_artifacts/${APP_NAME}-macos-intel-${DEPLOYMENT_TARGET}.dmg"
    print_status "Creating DMG package: $DMG_NAME"

    # Create a temporary directory for DMG contents
    DMG_TEMP="$(mktemp -d)"
    trap "rm -rf $DMG_TEMP" EXIT

    # Copy binary to DMG contents
    cp "$BINARY_PATH" "$DMG_TEMP/"

    # Create symbolic link to /Applications (optional)
    ln -s /Applications "$DMG_TEMP/Applications"

    # Create DMG
    hdiutil create -volname "$APP_NAME" \
        -srcfolder "$DMG_TEMP" \
        -ov -format UDZO \
        "$DMG_NAME"

    print_status "DMG created successfully: $DMG_NAME"
fi

print_status "Build completed successfully!"
print_status "Binary location: $BINARY_PATH"
if [ -f "$DMG_NAME" ]; then
    print_status "DMG package: $DMG_NAME"
fi

echo ""
echo "To run the app:"
echo "  ./$(basename "$BINARY_PATH")"
echo ""
echo "For a distributed app, use the DMG package or create a .app bundle."
