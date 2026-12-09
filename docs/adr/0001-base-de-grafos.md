# ADR 0001 · Base de grafos para la predicción y detección de Pulso

Equipo 1.2.A · Proyectos de Ingeniería de Datos (u-tad) · diciembre de 2026

## Contexto

Pulso necesita analizar su red de reparto como un grafo: caminos, qué viajes arrastran a otros si se retrasan y características para el modelo de hora de llegada. Neo4j nos lo asigna el profesor: este documento no reabre la elección, la justifica y dice cuándo la cambiaríamos.

Criterios: abierta y local sin red, consumo, encaje con la pila (Docker Compose, PostgreSQL, Kafka, Dagster, MLflow) y coste de aprendizaje.

## Opciones

| Criterio | Neo4j + GDS | Memgraph + MAGE | Apache AGE | NetworkX / igraph |
| --- | --- | --- | --- | --- |
| Abierto y local sin red | GPLv3 (Neo4j y GDS Community). Docker, con el plugin en la carpeta plugins | BSL 1.1: código visible, no es licencia open source. Docker | Apache 2.0. Extensión de PostgreSQL | NetworkX: BSD; igraph: GPL. Librerías, sin servidor |
| Consumo | Un servicio más, con JVM; GDS copia el grafo a memoria | Un servicio más, con el grafo en memoria. Según su documentación, unos 128 bytes por nodo y 120 por relación, más propiedades e índices: con nuestro grafo es despreciable. Sin medir en el laboratorio | Ningún servicio nuevo: el PostgreSQL que ya hay | Sólo el proceso del script, con el grafo entero en memoria |
| Encaje con nuestra pila | Conector oficial para Kafka; Dagster lo carga con el driver de Python | Lee de Kafka sin conector; habla Bolt y Cypher | Los datos ya están en PostgreSQL; SQL y openCypher juntos | Un asset de Dagster que lee PostgreSQL y registra en MLflow |
| Algoritmos incluidos | Caminos, centralidad, comunidades, similitud y FastRP. Community: 4 hilos como máximo | Caminos en Cypher; PageRank, intermediación, Louvain, similitud y node2vec | Sin librería de algoritmos de grafos: su manual solo documenta funciones de predicado, escalares, de listas, numéricas, de cadenas, de agregación y de mapas | Caminos, centralidad, comunidades y similitud; no traen FastRP |
| Aprenderlo (nuestra valoración) | Cypher ya lo sabemos; faltan las proyecciones | Cypher parecido; cambian los procedimientos | Cypher escrito dentro de SQL | Sólo Python, sin lenguaje de consulta |

## Decisión

Elegimos Neo4j GDS porque trae los algoritmos hechos (caminos, centralidad, comunidades, similitud, embeddings) sobre una base que el resto del sistema puede consultar con Cypher; cambiaríamos a Apache AGE si bastara con consultas sobre PostgreSQL, y a NetworkX si el análisis fuera un script por lotes sin base de datos.

## Consecuencias

- Un servicio más en el Docker Compose, con su memoria y sus copias de seguridad.
- El grafo es una copia: hay que decidir quién la carga desde los eventos de Kafka, con qué contrato (Avro + Apicurio) y cada cuánto se recalcula.
- Las proyecciones viven en memoria: tras un reinicio hay que volver a crearlas.
- Con GDS Community, los algoritmos usan 4 hilos como máximo.
- Si Neo4j se cae, el resto de Pulso tiene que seguir sin alertas de cascada ni características nuevas.

Dos precisiones sobre lo que sabemos. El consumo de Memgraph sale de las cifras de su documentación, no de una medida nuestra. Y que Apache AGE no trae algoritmos de grafos lo deducimos de que su manual no documenta ninguna librería de ese tipo; algunos blogs dicen lo contrario sin citar la documentación.

## Fuentes

Consultadas el 7 de diciembre de 2026; las de Memgraph (memoria) y Apache AGE (manual), el 9 de diciembre.

- [Licencia de Neo4j](https://github.com/neo4j/neo4j/blob/release/5.26.0/LICENSE.txt)
- [Licencia de Neo4j Graph Data Science](https://github.com/neo4j/graph-data-science/blob/2.13/LICENSE.txt)
- [GDS: requisitos y límite de concurrencia de Community](https://neo4j.com/docs/graph-data-science/2.13/installation/System-requirements/)
- [GDS: versiones de Neo4j compatibles](https://neo4j.com/docs/graph-data-science/current/installation/supported-neo4j-versions/)
- [Neo4j Connector for Kafka](https://neo4j.com/docs/kafka/current/)
- [Licencia de Memgraph Community (BSL 1.1)](https://github.com/memgraph/memgraph/blob/master/licenses/BSL.txt)
- [Memgraph: algoritmos disponibles](https://memgraph.com/docs/advanced-algorithms/available-algorithms)
- [Memgraph: lectura desde Kafka](https://memgraph.com/docs/data-streams)
- [Apache AGE](https://github.com/apache/age)
- [Apache AGE: manual (funciones)](https://age.apache.org/age-manual/master/index.html)
- [Memgraph: buenas prácticas de despliegue (memoria por nodo y relación)](https://memgraph.com/docs/deployment/best-practices)
- [Licencia de NetworkX](https://github.com/networkx/networkx/blob/main/LICENSE.txt)
- [Licencia de python-igraph](https://github.com/igraph/python-igraph/blob/main/LICENSE)
