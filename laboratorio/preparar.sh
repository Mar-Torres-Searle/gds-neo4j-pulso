#!/bin/sh
# Antes de la clase, con conexión: descarga la imagen de Neo4j y el plugin de
# GDS en ./plugins. Después el laboratorio funciona sin red.
set -eu
cd "$(dirname "$0")"
IMAGE=neo4j:5.26.34-community
JAR=neo4j-graph-data-science-2.13.15.jar
SHA256=30e5e573425e6884bb84b34222add22bda3b3ff5f821778619e21a5d24dbb3f4

docker pull "$IMAGE"
mkdir -p plugins
if [ ! -f "plugins/$JAR" ]; then
  echo "Descargando $JAR (unos 63 MB)..."
  curl -fL --retry 3 -o "plugins/$JAR.part" "https://graphdatascience.ninja/$JAR"
  mv "plugins/$JAR.part" "plugins/$JAR"
fi
if command -v sha256sum >/dev/null 2>&1; then got=$(sha256sum "plugins/$JAR" | cut -d' ' -f1); else got=$(shasum -a 256 "plugins/$JAR" | cut -d' ' -f1); fi
if [ "$got" != "$SHA256" ]; then
  echo "El plugin descargado no coincide con el esperado. Bórralo y vuelve a ejecutar este script." >&2
  exit 1
fi
echo "Listo. En clase, sin red: docker compose up -d"
