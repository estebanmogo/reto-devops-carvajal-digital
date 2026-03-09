#!/usr/bin/env bash
set -euo pipefail

DOCKERHUB_USERNAME="${DOCKERHUB_USERNAME:-}"
DOCKERHUB_REPOSITORY="${DOCKERHUB_REPOSITORY:-reto-mapi-devops-public}"
IMAGE_TAG="${IMAGE_TAG:-latest}"
IMAGE_NAME="${IMAGE_NAME:-}"
CONTAINER_NAME="${CONTAINER_NAME:-reto-mapi-devops}"
HOST_PORT="${HOST_PORT:-3000}"
CONTAINER_PORT="${CONTAINER_PORT:-3000}"

if [[ -z "${IMAGE_NAME}" ]]; then
  if [[ -z "${DOCKERHUB_USERNAME}" ]]; then
    echo "Debes definir IMAGE_NAME o DOCKERHUB_USERNAME."
    exit 1
  fi

  IMAGE_NAME="${DOCKERHUB_USERNAME}/${DOCKERHUB_REPOSITORY}:${IMAGE_TAG}"
fi

echo "Descargando ${IMAGE_NAME}..."
docker pull "${IMAGE_NAME}"

if docker ps -a --format '{{.Names}}' | grep -Eq "^${CONTAINER_NAME}\$"; then
  echo "Eliminando contenedor existente ${CONTAINER_NAME}..."
  docker rm -f "${CONTAINER_NAME}" >/dev/null
fi

echo "Iniciando contenedor ${CONTAINER_NAME}..."
docker run -d \
  --name "${CONTAINER_NAME}" \
  --restart unless-stopped \
  -p "${HOST_PORT}:${CONTAINER_PORT}" \
  "${IMAGE_NAME}" >/dev/null

APP_URL="http://localhost:${HOST_PORT}"

echo "Esperando a que la aplicación responda..."
for _ in {1..20}; do
  if curl --silent --fail "${APP_URL}/health" >/dev/null 2>&1; then
    echo "Aplicación desplegada correctamente."
    echo "Accede desde tu navegador en: ${APP_URL}"
    exit 0
  fi

  sleep 2
done

echo "El contenedor fue iniciado, pero no respondió a tiempo."
echo "Revisa los logs con: docker logs ${CONTAINER_NAME}"
echo "URL esperada: ${APP_URL}"
exit 1
