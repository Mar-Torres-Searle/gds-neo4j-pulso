// Borra el dataset de la charla y las proyecciones. Después: init.cypher y projections.cypher.
CALL gds.graph.drop('roads', false) YIELD graphName RETURN graphName;
CALL gds.graph.drop('purchases', false) YIELD graphName RETURN graphName;
CALL gds.graph.drop('trips', false) YIELD graphName RETURN graphName;
MATCH (n) WHERE n:City OR n:Hub OR n:Truck OR n:Customer OR n:Product OR n:Trip DETACH DELETE n;
