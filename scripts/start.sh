#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/.env"
RUNTIME_DIR="${ROOT_DIR}/.runtime"
PORTS_ENV_FILE="${RUNTIME_DIR}/ports.env"

if [[ ! -f "${ENV_FILE}" ]]; then
  echo "Missing .env. Run scripts/setup.sh first." >&2
  exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "docker is required" >&2
  exit 1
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

if ! command -v python3 >/dev/null 2>&1 && ! command -v python >/dev/null 2>&1; then
  echo "python3 (or python) is required for automatic free-port allocation." >&2
  exit 1
fi

PYTHON_BIN="python3"
if ! command -v python3 >/dev/null 2>&1; then
  PYTHON_BIN="python"
fi

# shellcheck disable=SC1090
source <(sed 's/\r$//' "${ENV_FILE}")

NIM_RUN_MODE="${NIM_RUN_MODE:-api}"
API_KEY="${NVIDIA_API_KEY:-${NGC_API_KEY:-}}"
export COMPOSE_PROJECT_NAME="${COMPOSE_PROJECT_NAME:-aihub-shop-retail-provider}"
PORT_MIN="${PORT_MIN:-6000}"
PORT_MAX="${PORT_MAX:-6050}"
ALLOCATED_PORTS=""
RESOLVED_PORT=""

cd "${ROOT_DIR}"
mkdir -p "${RUNTIME_DIR}"

find_free_port() {
  local start_port="$1"
  "${PYTHON_BIN}" - "$start_port" "$PORT_MIN" "$PORT_MAX" "$ALLOCATED_PORTS" <<'PY'
import socket
import sys

start = int(sys.argv[1])
low = int(sys.argv[2])
high = int(sys.argv[3])
allocated = {int(p) for p in sys.argv[4].split() if p.strip()}

if start < low or start > high:
    start = low

for p in range(start, high + 1):
    if p in allocated:
        continue
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    try:
        s.bind(("0.0.0.0", p))
        s.close()
        print(p)
        raise SystemExit(0)
    except OSError:
        s.close()

raise SystemExit(1)
PY
}

allocate_port() {
  local requested_port="$1"
  local port
  port="$(find_free_port "$requested_port")"
  if [[ -z "$port" ]]; then
    echo "Unable to find a free port in ${PORT_MIN}-${PORT_MAX}" >&2
    exit 1
  fi
  ALLOCATED_PORTS="${ALLOCATED_PORTS} ${port}"
  RESOLVED_PORT="$port"
}

allocate_port "${PORT_UI:-${HTTP_HOST_PORT:-6010}}"; port_ui="$RESOLVED_PORT"
allocate_port "${PORT_CHAIN:-${CHAIN_SERVER_PORT:-6011}}"; port_chain="$RESOLVED_PORT"
allocate_port "${PORT_CATALOG:-${CATALOG_RETRIEVER_PORT:-6012}}"; port_catalog="$RESOLVED_PORT"
allocate_port "${PORT_MEMORY:-${MEMORY_RETRIEVER_PORT:-6013}}"; port_memory="$RESOLVED_PORT"
allocate_port "${PORT_RAILS:-${GUARDRAILS_PORT:-6014}}"; port_rails="$RESOLVED_PORT"
allocate_port "${PORT_ETCD:-${ETCD_PORT:-6015}}"; port_etcd="$RESOLVED_PORT"
allocate_port "${PORT_MINIO_API:-${MINIO_PORT:-6016}}"; port_minio_api="$RESOLVED_PORT"
allocate_port "${PORT_MINIO_CONSOLE:-${MINIO_CONSOLE_PORT:-6017}}"; port_minio_console="$RESOLVED_PORT"
allocate_port "${PORT_MILVUS:-${MILVUS_PORT:-6018}}"; port_milvus="$RESOLVED_PORT"
allocate_port "${PORT_MILVUS_METRICS:-${MILVUS_HEALTH_PORT:-6019}}"; port_milvus_metrics="$RESOLVED_PORT"

cat > "${PORTS_ENV_FILE}" <<EOF
PORT_MIN=${PORT_MIN}
PORT_MAX=${PORT_MAX}
PORT_UI=${port_ui}
PORT_CHAIN=${port_chain}
PORT_CATALOG=${port_catalog}
PORT_MEMORY=${port_memory}
PORT_RAILS=${port_rails}
PORT_ETCD=${port_etcd}
PORT_MINIO_API=${port_minio_api}
PORT_MINIO_CONSOLE=${port_minio_console}
PORT_MILVUS=${port_milvus}
PORT_MILVUS_METRICS=${port_milvus_metrics}
EOF

export HTTP_HOST_PORT="${port_ui}"
export CHAIN_SERVER_PORT="${port_chain}"
export CATALOG_RETRIEVER_PORT="${port_catalog}"
export MEMORY_RETRIEVER_PORT="${port_memory}"
export GUARDRAILS_PORT="${port_rails}"
export ETCD_PORT="${port_etcd}"
export MINIO_PORT="${port_minio_api}"
export MINIO_CONSOLE_PORT="${port_minio_console}"
export MILVUS_PORT="${port_milvus}"
export MILVUS_HEALTH_PORT="${port_milvus_metrics}"

if [[ "${NIM_RUN_MODE}" == "api" ]]; then
  if [[ -z "${API_KEY}" ]]; then
    echo "NVIDIA_API_KEY (or NGC_API_KEY) is required for api mode" >&2
    exit 1
  fi

  export CONFIG_OVERRIDE="${CONFIG_OVERRIDE:-config-build.yaml}"
  export LLM_API_KEY="${LLM_API_KEY:-$API_KEY}"
  export EMBED_API_KEY="${EMBED_API_KEY:-$API_KEY}"
  export RAIL_API_KEY="${RAIL_API_KEY:-$API_KEY}"
  export NGC_API_KEY="${NGC_API_KEY:-$API_KEY}"

  "${COMPOSE_CMD[@]}" -f docker-compose.yaml up -d --build
else
  export CONFIG_OVERRIDE="${CONFIG_OVERRIDE:-}"
  export LOCAL_NIM_CACHE="${LOCAL_NIM_CACHE:-$HOME/.cache/nim}"
  export NGC_API_KEY="${NGC_API_KEY:-$API_KEY}"
  if command -v id >/dev/null 2>&1; then
    export UID="${UID:-$(id -u)}"
  else
    export UID="${UID:-1000}"
  fi

  if [[ -z "${NGC_API_KEY}" ]]; then
    echo "NGC_API_KEY is required for local_nim mode" >&2
    exit 1
  fi

  allocate_port "${PORT_NIM_NEMOTRON:-6020}"; nim_nemotron="$RESOLVED_PORT"
  allocate_port "${PORT_NIM_EMBEDQA:-6021}"; nim_embedqa="$RESOLVED_PORT"
  allocate_port "${PORT_NIM_NVCLIP:-6022}"; nim_nvclip="$RESOLVED_PORT"
  allocate_port "${PORT_NIM_CONTENT:-6023}"; nim_content="$RESOLVED_PORT"
  allocate_port "${PORT_NIM_TOPIC:-6024}"; nim_topic="$RESOLVED_PORT"

  export NIM_NEMOTRON_PORT="${nim_nemotron}"
  export NIM_EMBEDQA_PORT="${nim_embedqa}"
  export NIM_NVCLIP_PORT="${nim_nvclip}"
  export NIM_CONTENT_PORT="${nim_content}"
  export NIM_TOPIC_PORT="${nim_topic}"

  "${COMPOSE_CMD[@]}" -f docker-compose-nim-local.yaml up -d
  "${COMPOSE_CMD[@]}" -f docker-compose.yaml up -d --build
fi

echo "Started. Open http://localhost:${port_ui}"
echo "Resolved ports are saved at ${PORTS_ENV_FILE}"
