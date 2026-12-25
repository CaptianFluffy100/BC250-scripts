#!/usr/bin/env bash
# Build llama.cpp with Vulkan and RPC support on Ubuntu 24.04 / BC-250.

set -Eeuo pipefail

REPO_URL="https://github.com/ggml-org/llama.cpp.git"
INSTALL_DIR="${HOME}/llama.cpp"

if [[ "${EUID}" -eq 0 ]]; then
    echo "Run this installer as your normal BC-250 user, not with sudo."
    echo "It uses sudo only for installing system packages."
    exit 1
fi

export DEBIAN_FRONTEND=noninteractive
sudo apt-get update
sudo apt-get install -y \
    git cmake build-essential pkg-config \
    libvulkan-dev mesa-vulkan-drivers glslc \
    libcurl4-openssl-dev

if [[ -d "${INSTALL_DIR}/.git" ]]; then
    git -C "${INSTALL_DIR}" pull --ff-only
else
    git clone "${REPO_URL}" "${INSTALL_DIR}"
fi

cd "${INSTALL_DIR}"

cmake -B build \
    -DCMAKE_BUILD_TYPE=Release \
    -DGGML_VULKAN=ON \
    -DGGML_RPC=ON \
    -DGGML_NATIVE=OFF

cmake --build build --config Release -j"$(nproc)"

echo
echo "llama.cpp build completed."
echo "Server binary: ${INSTALL_DIR}/build/bin/llama-server"
echo "Available Vulkan devices:"
"${INSTALL_DIR}/build/bin/llama-server" --list-devices
echo
echo "Example Qwen3.5-4B server command (4K context):"
echo "${INSTALL_DIR}/build/bin/llama-server -m /mnt/models/Qwen3.5-4B/Qwen3.5-4B-Q4_K_M.gguf -ngl 99 -c 4096 -b 512 -ub 128 --temp 0 --host 0.0.0.0 --port 8080"
