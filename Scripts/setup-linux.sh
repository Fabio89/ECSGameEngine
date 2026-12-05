#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
VCPKG_DIR="$PROJECT_DIR/vcpkg"

cd "$PROJECT_DIR"

echo "=================================="
echo " ECSGameEngine development setup"
echo "=================================="

# --------------------------------------------------
# Fedora dependencies
# --------------------------------------------------

echo "Installing Fedora dependencies..."

sudo dnf install -y \
    autoconf \
    autoconf-archive \
    automake \
    cmake \
    gcc-c++ \
    clang \
    clang-tools-extra \
    clangd \
    glslang \
    glslc \
    libXcursor-devel \
    libXi-devel \
    libXinerama-devel \
    libXrandr-devel \
    libasan \
    libtool \
    libxkbcommon-devel \
    mesa-libGL-devel \
    ninja-build \
    pkgconf-pkg-config \
    vulkan-headers \
    vulkan-loader \
    vulkan-loader-devel \
    vulkan-tools \
    vulkan-validation-layers \
    vulkan-validation-layers-devel \
    wayland-devel

# --------------------------------------------------
# vcpkg
# --------------------------------------------------

echo "Setting up vcpkg..."

if [ ! -d "$VCPKG_DIR/.git" ]; then
    git clone https://github.com/microsoft/vcpkg.git "$VCPKG_DIR"
else
    echo "Updating existing vcpkg checkout..."
    git -C "$VCPKG_DIR" pull --ff-only
fi

echo "Bootstrapping vcpkg..."

"$VCPKG_DIR/bootstrap-vcpkg.sh" -disableMetrics

export VCPKG_ROOT="$VCPKG_DIR"

# --------------------------------------------------
# Registry baseline
# --------------------------------------------------

if [ -f "$PROJECT_DIR/vcpkg-configuration.json" ]; then
    echo "Updating vcpkg registry baseline..."
    "$VCPKG_DIR/vcpkg" x-update-baseline
fi

# --------------------------------------------------
# CMake
# --------------------------------------------------

if [ ! -f "$PROJECT_DIR/CMakePresets.json" ]; then
    echo "ERROR: Could not find CMakePresets.json"
    exit 1
fi

echo "Configuring project..."

cmake --preset debug

echo "=================================="
echo " Setup completed successfully!"
echo "=================================="
