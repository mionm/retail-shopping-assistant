#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/.env"
RUNTIME_DIR="${ROOT_DIR}/.runtime"

if [[ -f "${ENV_FILE}" ]]; then
  # shellcheck disable=SC1090
  source <(sed 's/\r$//' "${ENV_FILE}")
fi

COMPOSE_CMD=()
if docker compose version >/dev/null 2>&1; then
  COMPOSE_CMD=(docker compose)
elif command -v docker-compose >/dev/null 2>&1; then
  COMPOSE_CMD=(docker-compose)
else
  echo "docker compose plugin (or docker-compose) is required" >&2
  exit 1
fi

NIM_RUN_MODE="${NIM_RUN_MODE:-api}"
export COMPOSE_PROJECT_NAME="${COMPOSE_PROJECT_NAME:-aihub-shop-retail-provider}"
cd "${ROOT_DIR}"

if [[ "${NIM_RUN_MODE}" == "local_nim" ]]; then
  "${COMPOSE_CMD[@]}" -f docker-compose.yaml down --remove-orphans || true
  "${COMPOSE_CMD[@]}" -f docker-compose-nim-local.yaml down --remove-orphans || true
else
  "${COMPOSE_CMD[@]}" -f docker-compose.yaml down --remove-orphans || true
fi

echo "Stopped"
