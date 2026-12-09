// Consultas del laboratorio de Graph Data Science, en el orden de la charla.
// Antes: init.cypher cargado. Copia un bloque en Neo4j Browser (localhost:7474).
// Generado por scripts/gds-materials.ts: no edites a mano.

// ── Bloque 1 · Comprobar el entorno ──
RETURN gds.version() AS gds;

// ── Bloque 2 · Proyección roads: cuánta memoria pide, crearla y verla ──
CALL gds.graph.drop('roads', false) YIELD graphName RETURN graphName;

CALL gds.graph.project.estimate(
  'City',
  {ROAD: {orientation: 'UNDIRECTED', properties: ['km', 'minutes', 'cost', 'nm', 'affinity']}}
)
YIELD nodeCount, relationshipCount, requiredMemory
RETURN nodeCount, relationshipCount, requiredMemory;

CALL gds.graph.project(
  'roads',
  {City: {properties: ['latitude', 'longitude']}},
  {ROAD: {orientation: 'UNDIRECTED', properties: ['km', 'minutes', 'cost', 'nm', 'affinity']}}
)
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

CALL gds.graph.list()
YIELD graphName, nodeCount, relationshipCount, schemaWithOrientation
RETURN graphName, nodeCount, relationshipCount, schemaWithOrientation
ORDER BY graphName;

// ── Bloque 3 · Dijkstra, de A Coruña a Almería (la segunda es A*) ──
MATCH (source:City {id: 'LCG'}), (target:City {id: 'LEI'})
CALL gds.shortestPath.dijkstra.stream('roads', {
  sourceNode: source,
  targetNode: target,
  relationshipWeightProperty: 'km'
})
YIELD totalCost, nodeIds, costs
RETURN totalCost,
       [n IN gds.util.asNodes(nodeIds) | n.id] AS route,
       costs;

MATCH (source:City {id: 'LCG'}), (target:City {id: 'LEI'})
CALL gds.shortestPath.astar.stream('roads', {
  sourceNode: source,
  targetNode: target,
  latitudeProperty: 'latitude',
  longitudeProperty: 'longitude',
  relationshipWeightProperty: 'nm'
})
YIELD totalCost, nodeIds
RETURN totalCost AS nauticalMiles,
       [n IN gds.util.asNodes(nodeIds) | n.id] AS route;

// ── Bloque 4 · Yen: las 3 rutas más cortas ──
MATCH (source:City {id: 'LCG'}), (target:City {id: 'LEI'})
CALL gds.shortestPath.yens.stream('roads', {
  sourceNode: source,
  targetNode: target,
  k: 3,
  relationshipWeightProperty: 'km'
})
YIELD index, totalCost, nodeIds
RETURN index, totalCost, [n IN gds.util.asNodes(nodeIds) | n.id] AS route
ORDER BY index;

// ── Bloque 5 · Centralidad: grado e intermediación ──
CALL gds.degree.stream('roads')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).id AS city, score
ORDER BY score DESC, city;

CALL gds.betweenness.stream('roads')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).id AS city, score
ORDER BY score DESC, city;

// ── Bloque 6 · PageRank (cambia dampingFactor y repite) ──
CALL gds.pageRank.stream('roads', {
  maxIterations: 20,
  dampingFactor: 0.85
})
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).id AS city, score
ORDER BY score DESC, city;

// ── Bloque 7 · Comunidades: Louvain y, para comparar, Label Propagation ──
CALL gds.louvain.stream('roads', {
  relationshipWeightProperty: 'affinity',
  concurrency: 1
})
YIELD nodeId, communityId
RETURN gds.util.asNode(nodeId).id AS city, communityId
ORDER BY communityId, city;

CALL gds.labelPropagation.stream('roads', {
  relationshipWeightProperty: 'affinity',
  concurrency: 1
})
YIELD nodeId, communityId
RETURN gds.util.asNode(nodeId).id AS city, communityId
ORDER BY communityId, city;

// ── Bloque 8 · Node Similarity sobre clientes y productos ──
CALL gds.graph.drop('purchases', false) YIELD graphName RETURN graphName;

CALL gds.graph.project('purchases', ['Customer', 'Product'], {BUYS: {orientation: 'NATURAL'}})
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

CALL gds.nodeSimilarity.stream('purchases', {
  topK: 3,
  similarityMetric: 'JACCARD'
})
YIELD node1, node2, similarity
RETURN gds.util.asNode(node1).id AS a,
       gds.util.asNode(node2).id AS b,
       similarity
ORDER BY similarity DESC, a, b;

// ── Bloque 9 · FastRP: un vector por ciudad ──
CALL gds.fastRP.stream('roads', {
  embeddingDimension: 16,
  iterationWeights: [0.0, 1.0, 1.0],
  randomSeed: 42,
  concurrency: 1
})
YIELD nodeId, embedding
RETURN gds.util.asNode(nodeId).id AS city, embedding
ORDER BY city;

// ── Bloque 10 · Pulso: el viaje T07-1 sale 45 minutos tarde, ¿qué se cae? ──
MATCH p = (:Trip {id: 'T07-1'})-[:NEXT|RELAY*0..8]->(t:Trip)
WITH t, reduce(d = 45, r IN relationships(p) |
       CASE WHEN d > r.slack THEN d - r.slack ELSE 0 END) AS d
WITH t, max(d) AS delay
WHERE delay > 0
MATCH (truck:Truck)-[:DRIVES]->(t)
OPTIONAL MATCH (t)-[:DELIVERS]->(c:Customer)
WITH t, truck, c, delay, t.end + duration({minutes: delay}) AS arrival
RETURN t.id AS trip, truck.id AS truck, delay,
       toString(arrival) AS arrival, c.name AS customer,
       toString(c.window_end) AS windowEnd,
       c IS NOT NULL AND localtime(arrival) > c.window_end AS missed
ORDER BY arrival, trip;

// ── Bloque 11 · Pulso: qué viajes arrastran a más viajes ──
CALL gds.graph.drop('trips', false) YIELD graphName RETURN graphName;

CALL gds.graph.project('trips', 'Trip', {NEXT: {orientation: 'REVERSE'}, RELAY: {orientation: 'REVERSE'}})
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

CALL gds.pageRank.stream('trips', {maxIterations: 20, dampingFactor: 0.85})
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS t, score
OPTIONAL MATCH (t)-[:NEXT|RELAY*1..]->(x:Trip)
RETURN t.id AS trip, score, count(DISTINCT x) AS dependents
ORDER BY score DESC, trip;
