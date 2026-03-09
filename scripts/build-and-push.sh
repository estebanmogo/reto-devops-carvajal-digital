#!/usr/bin/env bash
set -euo pipefail

DOCKERHUB_USERNAME="${DOCKERHUB_USERNAME:-}"
DOCKERHUB_REPOSITORY="${DOCKERHUB_REPOSITORY:-reto-mapi-devops-public}"
IMAGE_TAG="${IMAGE_TAG:-latest}"
DOCKER_PLATFORMS="${DOCKER_PLATFORMS:-linux/amd64,linux/arm64}"

if [[ -z "${DOCKERHUB_USERNAME}" ]]; then
  echo "Debes definir DOCKERHUB_USERNAME."
  exit 1
fi

IMAGE_NAME="${DOCKERHUB_USERNAME}/${DOCKERHUB_REPOSITORY}:${IMAGE_TAG}"
LATEST_IMAGE="${DOCKERHUB_USERNAME}/${DOCKERHUB_REPOSITORY}:latest"

if [[ -n "${DOCKERHUB_TOKEN:-}" ]]; then
  echo "${DOCKERHUB_TOKEN}" | docker login --username "${DOCKERHUB_USERNAME}" --password-stdin
else
  echo "Usando la sesión actual de Docker. Si no has iniciado sesión, ejecuta: docker login"
fi

echo "Construyendo imagen ${IMAGE_NAME}..."
docker buildx inspect >/dev/null 2>&1 || docker buildx create --use >/dev/null
docker buildx build \
  --platform "${DOCKER_PLATFORMS}" \
  -t "${IMAGE_NAME}" \
  -t "${LATEST_IMAGE}" \
  --push \
  .

echo "Publicando ${IMAGE_NAME}..."
echo "Publicación completada por buildx."

echo "Imagen publicada correctamente."
echo "Referencia lista para despliegue: ${IMAGE_NAME}"
