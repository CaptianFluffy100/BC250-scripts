#!/usr/bin/env bash
# Download Qwen3.5-4B Q4_K_M and Qwen4-35B-A3B Q4_K_M GGUF models.
# Downloads to /mnt/models. Does not build/start llama.cpp or change GPU settings.

set -Eeuo pipefail

MODEL_ROOT="/mnt/models"
QWEN35_DIR="${MODEL_ROOT}/Qwen3.5-4B"
QWEN4_DIR="${MODEL_ROOT}/Qwen4-35B-A3B"

QWEN35_REPO="ggml-org/Qwen3.5-4B-GGUF"
QWEN35_FILE="Qwen3.5-4B-Q4_K_M.gguf"

QWEN4_REPO="ggml-org/Qwen4-35B-A3B-GGUF"
QWEN4_FILES=(
    "Qwen4-35B-A3B-Q4_K_M-00001-of-00003.gguf"
    "Qwen4-35B-A3B-Q4_K_M-00002-of-00003.gguf"
    "Qwen4-35B-A3B-Q4_K_M-00003-of-00003.gguf"
)

if [[ "${EUID}" -eq 0 ]]; then
    echo "Run as your normal user, not with sudo."
    exit 1
fi

if [[ ! -d "${MODEL_ROOT}" || ! -w "${MODEL_ROOT}" ]]; then
    echo "ERROR: ${MODEL_ROOT} must exist and be writable by ${USER}."
    echo "Mount the model drive and fix permissions before running this script."
    exit 1
fi

AVAILABLE_KB="$(df -Pk "${MODEL_ROOT}" | awk 'NR==2 {print $4}')"
REQUIRED_KB=$((42 * 1024 * 1024))
if (( AVAILABLE_KB < REQUIRED_KB )); then
    echo "ERROR: Less than 42 GiB is available on ${MODEL_ROOT}."
    df -h "${MODEL_ROOT}"
    exit 1
fi

mkdir -p "${QWEN35_DIR}" "${QWEN4_DIR}"

HF_VENV="${HOME}/.venvs/huggingface-download"
if [[ ! -x "${HF_VENV}/bin/hf" ]]; then
    python3 -m venv "${HF_VENV}" || {
        echo "ERROR: Python venv support is missing."
        echo "Install it with: sudo apt install python3-venv"
        exit 1
    }
fi

"${HF_VENV}/bin/python" -m pip install --upgrade "huggingface_hub[hf_xet]"
HF="${HF_VENV}/bin/hf"

echo
echo "Downloading Qwen3.5-4B Q4_K_M..."
"${HF}" download "${QWEN35_REPO}" "${QWEN35_FILE}" --local-dir "${QWEN35_DIR}"

echo
echo "Downloading Qwen4-35B-A3B Q4_K_M (three GGUF shards)..."
for FILE in "${QWEN4_FILES[@]}"; do
    "${HF}" download "${QWEN4_REPO}" "${FILE}" --local-dir "${QWEN4_DIR}"
done

echo
echo "Downloads completed."
echo "Qwen3.5-4B: ${QWEN35_DIR}/${QWEN35_FILE}"
echo "Qwen4-35B-A3B shards:"
ls -lh "${QWEN4_DIR}"/Qwen4-35B-A3B-Q4_K_M-*.gguf
echo
echo "Keep all three Qwen4 shards together in ${QWEN4_DIR}."
