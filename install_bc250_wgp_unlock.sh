#!/usr/bin/env bash
set -Eeuo pipefail

REPO_URL="https://github.com/WinnieLV/bc250-cu-live-manager.git"
INSTALL_DIR="${HOME}/bc250-cu-live-manager"

if [[ "${EUID}" -ne 0 ]]; then
    exec sudo -E bash "$0" "$@"
fi

apt-get update
apt-get install -y git

if [[ -d "${INSTALL_DIR}/.git" ]]; then
    git -C "${INSTALL_DIR}" pull --ff-only
else
    git clone "${REPO_URL}" "${INSTALL_DIR}"
fi

chmod +x "${INSTALL_DIR}/bc250-cu-live-manager.sh"

echo "BC-250 CU Live Manager installed at ${INSTALL_DIR}"