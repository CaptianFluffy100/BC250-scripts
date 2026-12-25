#!/usr/bin/env bash
# Install llama.cpp build tools, Vulkan libraries, GPU development packages,
# and other packages required to compile llama.cpp on Ubuntu 24.04 / BC-250.
# Does not build llama.cpp, unlock WGPs, create services, or download models.

set -Eeuo pipefail

if [[ "${EUID}" -ne 0 ]]; then
    command -v sudo >/dev/null 2>&1 || {
        echo "ERROR: sudo is required."
        exit 1
    }
    exec sudo -E bash "$0" "$@"
fi

export DEBIAN_FRONTEND=noninteractive

echo "Installing llama.cpp build tools and Vulkan GPU development packages..."
apt-get update
apt-get install -y \
    git cmake build-essential pkg-config \
    libvulkan1 libvulkan-dev mesa-vulkan-drivers vulkan-tools mesa-utils \
    glslc glslang-tools spirv-headers spirv-tools \
    libcurl4-openssl-dev

echo
echo "Dependency installation completed."
echo
echo "Build tools:"
cmake --version
g++ --version
pkg-config --version
echo
echo "Vulkan compiler:"
glslc --version
echo
echo "Vulkan devices:"
if command -v vulkaninfo >/dev/null 2>&1; then
    vulkaninfo --summary || true
else
    echo "vulkaninfo is not available."
fi
echo
echo "No llama.cpp build was started. No GPU or WGP settings were changed."
