// Proyecciones en memoria que usan las demostraciones. Se crean una vez
// (al arrancar Neo4j o desde el panel) y nunca por participante.
CALL gds.graph.drop('roads', false) YIELD graphName RETURN graphName;
CALL gds.graph.drop('purchases', false) YIELD graphName RETURN graphName;

// Red de carreteras: ciudades y carreteras, sin sentido (se recorren en los dos).
CALL gds.graph.project(
  'roads',
  {City: {properties: ['latitude', 'longitude']}},
  {ROAD: {orientation: 'UNDIRECTED', properties: ['km', 'minutes', 'cost', 'nm', 'affinity']}}
)
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

// Grafo bipartito cliente → producto para Node Similarity.
CALL gds.graph.project(
  'purchases',
  ['Customer', 'Product'],
  {BUYS: {orientation: 'NATURAL'}}
)
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

// Dependencias entre viajes, al revés: así PageRank puntúa al viaje del que
// dependen otros.
CALL gds.graph.drop('trips', false) YIELD graphName RETURN graphName;
CALL gds.graph.project(
  'trips',
  'Trip',
  {NEXT: {orientation: 'REVERSE'}, RELAY: {orientation: 'REVERSE'}}
)
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;
