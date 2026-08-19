#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
PROFILE_DIR="$ROOT_DIR/archiso"
WORK_DIR="${LFSHS_WORK_DIR:-/tmp/lfshs-archiso-work}"
OUTPUT_DIR="${LFSHS_OUTPUT_DIR:-$ROOT_DIR/out}"

if [[ "${LFSHS_CONTAINER:-0}" == "1" ]]; then
    mkdir -p "$OUTPUT_DIR"
    mkarchiso -v -r -w "$WORK_DIR" -o "$OUTPUT_DIR" "$PROFILE_DIR"
    exit 0
fi

if ! command -v mkarchiso >/dev/null 2>&1; then
    printf '%s\n' 'mkarchiso is required. Install it with: sudo pacman -S --needed archiso' >&2
    exit 1
fi

if [[ ${EUID} -ne 0 ]]; then
    printf '%s\n' 'Run this image build with sudo on an Arch Linux host or Arch VM.' >&2
    exit 1
fi

mkdir -p "$OUTPUT_DIR"
mkarchiso -v -r -w "$WORK_DIR" -o "$OUTPUT_DIR" "$PROFILE_DIR"
