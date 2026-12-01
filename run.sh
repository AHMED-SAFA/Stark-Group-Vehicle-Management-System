#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$PROJECT_ROOT/vms-backend"
FRONTEND_DIR="$PROJECT_ROOT/vms-frontend"
ENV_FILE="$PROJECT_ROOT/.env"

if [[ ! -f "$ENV_FILE" ]]; then
  printf 'Error: .env was not found. Copy .env-example to .env and configure it first.\n' >&2
  exit 1
fi

set -a
source "$ENV_FILE"
set +a

if [[ -n "${JAVA_HOME:-}" ]]; then
  JAVA_BIN_PATH="$JAVA_HOME/bin"
  if command -v cygpath >/dev/null 2>&1; then
    JAVA_BIN_PATH="$(cygpath -u "$JAVA_BIN_PATH")"
  fi
  export PATH="$JAVA_BIN_PATH:$PATH"
fi

MAVEN_CMD="${MAVEN_CMD:-mvn}"
FLUTTER_CMD="${FLUTTER_CMD:-flutter}"
FRONTEND_PORT="${FRONTEND_PORT:-8080}"
FLUTTER_DEVICE="${FLUTTER_DEVICE:-chrome}"
API_BASE_URL="${API_BASE_URL:-http://localhost:8081/api}"

for tool in java "$MAVEN_CMD" "$FLUTTER_CMD"; do
  if ! command -v "$tool" >/dev/null 2>&1 && [[ ! -f "$tool" ]]; then
    printf 'Error: %s is required. Set its command/path in .env or add it to PATH.\n' "$tool" >&2
    exit 1
  fi
done

if [[ -z "${DB_PASSWORD:-}" ]]; then
  printf 'Error: set DB_PASSWORD in .env to your PostgreSQL password.\n' >&2
  exit 1
fi

if [[ -z "${JWT_SECRET:-}" ]]; then
  printf 'Error: set JWT_SECRET in .env to a random secret of at least 32 characters.\n' >&2
  exit 1
fi

if [[ "${#JWT_SECRET}" -lt 32 ]]; then
  printf 'Error: JWT_SECRET in .env must contain at least 32 characters.\n' >&2
  exit 1
fi

if [[ -z "${ADMIN_USERNAME:-}" ]]; then
  printf 'Error: set ADMIN_USERNAME in .env.\n' >&2
  exit 1
fi

if [[ -z "${ADMIN_PASSWORD:-}" ]]; then
  printf 'Error: set ADMIN_PASSWORD in .env.\n' >&2
  exit 1
fi

if [[ "${#ADMIN_PASSWORD}" -lt 12 ]]; then
  printf 'Error: ADMIN_PASSWORD in .env must contain at least 12 characters.\n' >&2
  exit 1
fi

printf 'Fetching Flutter dependencies...\n'
(cd "$FRONTEND_DIR" && "$FLUTTER_CMD" pub get)

BACKEND_PID=""
FRONTEND_PID=""

stop_process() {
  local pid="$1"
  if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
    kill "$pid" 2>/dev/null || true
    wait "$pid" 2>/dev/null || true
  fi
}

cleanup() {
  trap - EXIT INT TERM
  stop_process "$FRONTEND_PID"
  stop_process "$BACKEND_PID"
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

printf 'Starting Spring Boot backend...\n'
(cd "$BACKEND_DIR" && exec "$MAVEN_CMD" spring-boot:run) &
BACKEND_PID=$!

printf 'Starting Flutter frontend...\n'
(
  cd "$FRONTEND_DIR"
  exec "$FLUTTER_CMD" run \
    -d "$FLUTTER_DEVICE" \
    --web-port "$FRONTEND_PORT" \
    --dart-define="API_BASE_URL=$API_BASE_URL"
) &
FRONTEND_PID=$!

printf 'Both services are running. Press Ctrl+C to stop them.\n'
while kill -0 "$BACKEND_PID" 2>/dev/null && kill -0 "$FRONTEND_PID" 2>/dev/null; do
  sleep 1
done

if ! kill -0 "$BACKEND_PID" 2>/dev/null; then
  wait "$BACKEND_PID"
else
  wait "$FRONTEND_PID"
fi
