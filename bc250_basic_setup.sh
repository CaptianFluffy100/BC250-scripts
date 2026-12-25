#!/usr/bin/env bash
# BC-250 basic Ubuntu setup.
# Installs common utilities and prepares /mnt/models for the normal login user.
# Does not format/mount disks, edit fstab, install GPU drivers, unlock WGPs,
# build llama.cpp, or download models.

set -Eeuo pipefail

MODEL_DIR="/mnt/models"

# Identify the regular user who launched this script.
if [[ "${EUID}" -eq 0 ]]; then
    TARGET_USER="${SUDO_USER:-}"
    if [[ -z "${TARGET_USER}" || "${TARGET_USER}" == "root" ]]; then
        echo "ERROR: Run this script as your normal login user, not from a root login."
        exit 1
    fi
else
    TARGET_USER="${USER}"
fi

id "${TARGET_USER}" >/dev/null 2>&1 || {
    echo "ERROR: User '${TARGET_USER}' does not exist."
    exit 1
}
TARGET_GROUP="$(id -gn "${TARGET_USER}")"

# Re-run with sudo for package installation and directory setup.
if [[ "${EUID}" -ne 0 ]]; then
    command -v sudo >/dev/null 2>&1 || {
        echo "ERROR: sudo is required."
        exit 1
    }
    exec sudo -E bash "$0" "$@"
fi

export DEBIAN_FRONTEND=noninteractive

echo "Installing basic system utilities..."
apt-get update
apt-get install -y \
    ca-certificates curl wget git nano htop pciutils usbutils \
    rsync unzip zip tar xz-utils python3 python3-venv python3-pip

echo
echo "Preparing ${MODEL_DIR}..."
mkdir -p "${MODEL_DIR}"

if mountpoint -q "${MODEL_DIR}"; then
    echo "${MODEL_DIR} is a mounted filesystem."
    echo "Leaving mounted filesystem ownership unchanged."
    runuser -u "${TARGET_USER}" -- mkdir -p \
        "${MODEL_DIR}/Qwen3.5-4B" \
        "${MODEL_DIR}/Qwen4-35B-A3B" || {
            echo "ERROR: ${TARGET_USER} cannot write to ${MODEL_DIR}."
            echo "Check the mounted filesystem's ownership and mount options."
            exit 1
        }
else
    chown "${TARGET_USER}:${TARGET_GROUP}" "${MODEL_DIR}"
    chmod 0755 "${MODEL_DIR}"
    install -d -o "${TARGET_USER}" -g "${TARGET_GROUP}" -m 0755 \
        "${MODEL_DIR}/Qwen3.5-4B" \
        "${MODEL_DIR}/Qwen4-35B-A3B"
fi

echo
echo "Basic setup completed."
echo "Login user: ${TARGET_USER}"
echo
echo "Model directories:"
ls -ld "${MODEL_DIR}" "${MODEL_DIR}/Qwen3.5-4B" "${MODEL_DIR}/Qwen4-35B-A3B"
echo
echo "Storage:"
df -h "${MODEL_DIR}"
echo
echo "Mount information:"
findmnt "${MODEL_DIR}" || true
echo
echo "No disks were formatted or mounted. No GPU or WGP settings were changed."
