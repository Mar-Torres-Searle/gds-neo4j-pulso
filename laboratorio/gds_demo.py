"""Reproduce las demostraciones de la charla con el driver oficial de Neo4j.

    pip install neo4j
    NEO4J_URI=bolt://localhost:7687 NEO4J_USER=neo4j NEO4J_PASSWORD=... python gds_demo.py

Antes: init.cypher y projections.cypher (ver README.md).
"""
import os

from neo4j import GraphDatabase

URI = os.environ.get("NEO4J_URI", "bolt://localhost:7687")
AUTH = (os.environ.get("NEO4J_USER", "neo4j"), os.environ["NEO4J_PASSWORD"])


def show(title, records, limit=8):
    print(f"\n== {title}")
    for r in records[:limit]:
        print("  ", dict(r))


with GraphDatabase.driver(URI, auth=AUTH) as driver:
    def run(query, **params):
        records, _, _ = driver.execute_query(query, params, database_="neo4j", routing_="r")
        return records

    show("Proyecciones", run("CALL gds.graph.list() YIELD graphName, nodeCount, relationshipCount RETURN *"))

    show("Dijkstra A Coruña → Almería (km)", run("""
        MATCH (s:City {id: $a}), (t:City {id: $b})
        CALL gds.shortestPath.dijkstra.stream('roads', {sourceNode: s, targetNode: t, relationshipWeightProperty: 'km'})
        YIELD totalCost, nodeIds
        RETURN totalCost, [n IN gds.util.asNodes(nodeIds) | n.name] AS route""", a="LCG", b="LEI"))

    for algo in ["degree", "pageRank", "betweenness"]:
        show(algo, run(f"""
            CALL gds.{algo}.stream('roads') YIELD nodeId, score
            RETURN gds.util.asNode(nodeId).name AS city, round(score, 3) AS score
            ORDER BY score DESC LIMIT 5"""))

    show("Louvain", run("""
        CALL gds.louvain.stream('roads', {relationshipWeightProperty: 'affinity', concurrency: 1})
        YIELD nodeId, communityId
        RETURN communityId, collect(gds.util.asNode(nodeId).name) AS cities ORDER BY communityId"""))

    show("Node Similarity", run("""
        CALL gds.nodeSimilarity.stream('purchases', {topK: 1})
        YIELD node1, node2, similarity
        RETURN gds.util.asNode(node1).name AS a, gds.util.asNode(node2).name AS b, round(similarity, 3) AS jaccard
        ORDER BY jaccard DESC"""), limit=10)

    emb = run("""
        CALL gds.fastRP.stream('roads', {embeddingDimension: 16, randomSeed: 42, concurrency: 1, iterationWeights: [0.0, 1.0, 1.0]})
        YIELD nodeId, embedding
        RETURN gds.util.asNode(nodeId).name AS city, embedding ORDER BY city""")
    print(f"\n== FastRP: {len(emb)} vectores de {len(emb[0]['embedding'])} dimensiones")
