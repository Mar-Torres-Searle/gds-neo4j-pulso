# Graph Data Science con Neo4j · Equipo 1.2.A

Material de la charla «Lo que un grafo sabe de tus camiones» (Proyectos de Ingeniería de Datos, u-tad, diciembre de 2026): diapositivas, laboratorio y decisión de arquitectura.

## Contenido

```
.
├── diapositivas/     PDF de la presentación y copia en JSON
├── laboratorio/      Neo4j 5.26 Community + GDS 2.13, con el dataset de TransRuta
└── docs/adr/         0001 · Base de grafos para Pulso (comparación de alternativas)
```

## Laboratorio sin conexión

Necesitas Docker y unos 2 GB de memoria libres. Todo se hace dentro de `laboratorio/`.

**Antes de la sesión, con internet (una sola vez).** Descarga la imagen de Docker y el plugin de GDS (unos 63 MB):

```powershell
powershell -ExecutionPolicy Bypass -File preparar.ps1
```

En macOS o Linux: `sh preparar.sh`.

Lo único que se descarga es:

| Qué | Versión |
|---|---|
| Imagen de Docker `neo4j` | `5.26.34-community` |
| Plugin `neo4j-graph-data-science` | `2.13.15` (jar de unos 63 MB, en `laboratorio/plugins/`) |

**En la sesión, sin red:**

```powershell
docker compose up -d
```

1. Abre <http://localhost:7474>. Usuario `neo4j`, contraseña `laboratorio`.
2. Carga los datos: `docker compose exec neo4j cypher-shell -u neo4j -p laboratorio -f /materiales/init.cypher`
3. Comprueba que `CALL gds.version()` responde `2.13.15`.
4. Sigue `consultas-gds.cypher` bloque a bloque.

Detalles, problemas habituales y descripción del dataset: [laboratorio/README.md](laboratorio/README.md).

## Decisión de arquitectura

[ADR 0001](docs/adr/0001-base-de-grafos.md) compara Neo4j + GDS, Memgraph, Apache AGE y NetworkX con seis criterios, explica por qué elegimos Neo4j y cuándo cambiaríamos. Incluye las fuentes consultadas.

## Notas

- Los datos son un ejemplo educativo: la flota de TransRuta es simulada.
- Los ficheros `docker-compose.servidor.yml`, `Caddyfile` y `.env.example` de `laboratorio/` son para el servidor de las diapositivas. Para el laboratorio solo hace falta `docker-compose.yml`.
