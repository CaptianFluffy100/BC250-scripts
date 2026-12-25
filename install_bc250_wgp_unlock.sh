#!/usr/bin/env bash
# Clone or update the BC-250 CU Live Manager, install UMR, and enable the
# bc250-enable-wgps systemd service that applies the configured WGP list at boot.

set -Eeuo pipefail

REPO_URL="https://github.com/WinnieLV/bc250-cu-live-manager.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENABLE_SCRIPT_SRC="${SCRIPT_DIR}/bc250-enable-wgps.sh"
SERVICE_SRC="${SCRIPT_DIR}/bc250-enable-wgps.service"
ENABLE_SCRIPT_DST="/usr/local/sbin/bc250-enable-wgps.sh"
SERVICE_DST="/etc/systemd/system/bc250-enable-wgps.service"
MANAGER_DST_DIR="/usr/local/lib/bc250"
MANAGER_DST="${MANAGER_DST_DIR}/bc250-cu-live-manager.sh"
WGP_CONF="/etc/bc250-enable-wgps.conf"

if [[ "${EUID}" -eq 0 ]]; then
    TARGET_USER="${SUDO_USER:-}"
    if [[ -z "${TARGET_USER}" || "${TARGET_USER}" == "root" ]]; then
        TARGET_HOME="${HOME}"
    else
        TARGET_HOME="$(getent passwd "${TARGET_USER}" | cut -d: -f6)"
    fi
else
    TARGET_USER="${USER}"
    TARGET_HOME="${HOME}"
fi

INSTALL_DIR="${TARGET_HOME}/bc250-cu-live-manager"

if [[ "${EUID}" -ne 0 ]]; then
    command -v sudo >/dev/null 2>&1 || {
        echo "ERROR: sudo is required."
        exit 1
    }
    exec sudo -E bash "$0" "$@"
fi

if [[ ! -f "${ENABLE_SCRIPT_SRC}" || ! -f "${SERVICE_SRC}" ]]; then
    echo "ERROR: bc250-enable-wgps.sh and bc250-enable-wgps.service must be next to this installer."
    exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y git pciutils

if [[ -d "${INSTALL_DIR}/.git" ]]; then
    git -C "${INSTALL_DIR}" pull --ff-only
else
    git clone "${REPO_URL}" "${INSTALL_DIR}"
fi

chmod +x "${INSTALL_DIR}/bc250-cu-live-manager.sh"

echo "Installing UMR for BC-250 WGP register access..."
"${INSTALL_DIR}/bc250-cu-live-manager.sh" install-umr

install -d -m 0755 "${MANAGER_DST_DIR}"
install -m 0755 "${INSTALL_DIR}/bc250-cu-live-manager.sh" "${MANAGER_DST}"
install -m 0755 "${ENABLE_SCRIPT_SRC}" "${ENABLE_SCRIPT_DST}"
install -m 0644 "${SERVICE_SRC}" "${SERVICE_DST}"

if [[ ! -f "${WGP_CONF}" ]]; then
    cat > "${WGP_CONF}" <<'EOF'
# BC-250 WGPs to enable at boot, one SE.SH.WGP entry per line.
# These entries worked on every board in the current test log.
# After validating a board, add extra WGPs such as 0.1.3 or 1.1.4 if they are stable.
0.0.3
0.0.4
1.0.3
1.0.4
0.1.4
1.1.3
EOF
    chmod 0644 "${WGP_CONF}"
fi

chmod +x "${ENABLE_SCRIPT_DST}"

systemctl daemon-reload
systemctl enable bc250-enable-wgps.service
systemctl start bc250-enable-wgps.service
systemctl --no-pager --full status bc250-enable-wgps.service

echo
echo "BC-250 CU Live Manager installed at ${INSTALL_DIR}"
echo "Boot service: bc250-enable-wgps.service"
echo "WGP list: ${WGP_CONF}"
