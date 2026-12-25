#!/usr/bin/env bash
# BC-250 bootstrap installer.
# Download only this script to the board, then run it. It fetches the other
# scripts from GitHub and runs the full install:
#   1. bc250_basic_setup.sh
#   2. install_bc250_llama_dependencies.sh
#   3. install_bc250_wgp_unlock.sh
#   4. install_llama_cpp_vulkan.sh
#   5. install_qwen_models.sh
# Does not format disks or start llama.cpp.
#
#   curl -fsSL -o run_bc250_installers.sh \
#     https://raw.githubusercontent.com/CaptianFluffy100/BC250-scripts/main/run_bc250_installers.sh
#   bash run_bc250_installers.sh

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_RAW_BASE="https://raw.githubusercontent.com/CaptianFluffy100/BC250-scripts/main"
MODEL_DIR="/mnt/models"

DOWNLOAD_SCRIPTS=(
    "bc250_basic_setup.sh"
    "install_bc250_llama_dependencies.sh"
    "install_bc250_wgp_unlock.sh"
    "bc250-enable-wgps.sh"
    "bc250-enable-wgps.service"
    "install_llama_cpp_vulkan.sh"
    "install_qwen_models.sh"
)

INSTALLERS=(
    "bc250_basic_setup.sh"
    "install_bc250_llama_dependencies.sh"
    "install_bc250_wgp_unlock.sh"
    "install_llama_cpp_vulkan.sh"
    "install_qwen_models.sh"
)

if [[ "${EUID}" -eq 0 ]]; then
    echo "ERROR: Run this script as your normal login user, not with sudo."
    echo "The component installers request sudo themselves when they need it."
    exit 1
fi

if [[ ! -w "${SCRIPT_DIR}" ]]; then
    echo "ERROR: ${SCRIPT_DIR} must be writable so the other scripts can be downloaded."
    exit 1
fi

ensure_downloader() {
    if command -v curl >/dev/null 2>&1 || command -v wget >/dev/null 2>&1; then
        return 0
    fi

    echo "Installing curl so the remaining scripts can be downloaded..."
    command -v sudo >/dev/null 2>&1 || {
        echo "ERROR: curl or wget is required, and sudo is not available to install curl."
        exit 1
    }
    sudo apt-get update
    sudo apt-get install -y ca-certificates curl
}

download_script() {
    local name="$1"
    local dest="${SCRIPT_DIR}/${name}"
    local tmp="${dest}.tmp"
    local url="${REPO_RAW_BASE}/${name}"

    echo "Downloading ${name}..."
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "${url}" -o "${tmp}"
    else
        wget -qO "${tmp}" "${url}"
    fi

    if [[ ! -s "${tmp}" ]]; then
        echo "ERROR: Downloaded ${name} is missing or empty."
        echo "URL: ${url}"
        rm -f "${tmp}"
        exit 1
    fi

    if [[ "${name}" == *.sh ]] && ! grep -Eq '^#!/(usr/bin/env bash|bin/bash)' "${tmp}"; then
        echo "ERROR: Downloaded ${name} is not a bash script."
        echo "URL: ${url}"
        rm -f "${tmp}"
        exit 1
    fi

    if [[ "${name}" == *.service ]] && ! grep -q '^\[Unit\]' "${tmp}"; then
        echo "ERROR: Downloaded ${name} is not a systemd unit."
        echo "URL: ${url}"
        rm -f "${tmp}"
        exit 1
    fi

    mv "${tmp}" "${dest}"
    if [[ "${name}" == *.sh ]]; then
        chmod +x "${dest}"
    fi
}

echo "BC-250 bootstrap installer"
echo "Login user: ${USER}"
echo "Script directory: ${SCRIPT_DIR}"
echo "Source: ${REPO_RAW_BASE}"
echo

ensure_downloader

for SCRIPT_NAME in "${DOWNLOAD_SCRIPTS[@]}"; do
    download_script "${SCRIPT_NAME}"
done

echo
echo "All component scripts downloaded."
echo

for SCRIPT_NAME in "${INSTALLERS[@]}"; do
    SCRIPT_PATH="${SCRIPT_DIR}/${SCRIPT_NAME}"
    if [[ ! -f "${SCRIPT_PATH}" ]]; then
        echo "ERROR: Missing installer: ${SCRIPT_PATH}"
        exit 1
    fi

    echo "============================================================"
    echo "Starting ${SCRIPT_NAME}"
    echo "============================================================"
    bash "${SCRIPT_PATH}"
    echo
    echo "Finished ${SCRIPT_NAME}"
    echo
done

if [[ ! -d "${MODEL_DIR}/Qwen3.5-4B" || ! -d "${MODEL_DIR}/Qwen4-35B-A3B" ]]; then
    echo "ERROR: Model directories under ${MODEL_DIR} are missing after setup."
    exit 1
fi

echo "BC-250 install completed."
echo "llama.cpp was not started."
