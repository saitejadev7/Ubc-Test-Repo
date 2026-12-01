import json
import requests

from memory_store import (
    generate_embedding,
    find_best_cluster,
    load_clusters,
    clusters,
    cosine_similarity,
    get_shared_collection
)


CLUSTER_FILE = "clusters.json"
SIMILARITY_THRESHOLD = 0.75

def get_cluster_members(cluster_id):
    """
    Returns all memory IDs belonging to a cluster.
    """

    load_clusters()

    cluster = clusters[cluster_id]

    return cluster["members"]


def search_cluster(cluster_id, query, k=5):

    collection = get_shared_collection()

    query_embedding = generate_embedding(query)

    members = get_cluster_members(cluster_id)

    results = []

    for memory_id in members:

        # Retrieve stored memory
        result = collection.get(
            ids=[memory_id],
            include=[
                "documents",
                "embeddings",
                "metadatas"
            ]
        )

        if not result["documents"]:
            continue


        memory_embedding = result["embeddings"][0]

        score = cosine_similarity(
            query_embedding,
            memory_embedding
        )

        results.append(
            {
                "id": memory_id,
                "score": score,
                "document": result["documents"][0]
            }
        )


    # Highest similarity first
    results.sort(
        key=lambda x: x["score"],
        reverse=True
    )

    return results[:k]


if __name__ == "__main__":

    query = input("Search query: ")

    print("\nFinding cluster...\n")

    cluster_id, cluster_score = find_best_cluster(query)

    print(
        f"Selected cluster: {cluster_id}"
    )

    print(
        f"Cluster similarity: {cluster_score:.4f}"
    )


    print("\nSearching inside cluster...\n")

    results = search_cluster(
        cluster_id,
        query,
        k=5
    )


found = False

for i, result in enumerate(results, 1):

    if result["score"] < SIMILARITY_THRESHOLD:
        continue

    found = True

    print("=" * 60)

    print(
        f"Result {i}"
    )

    print(
        f"Similarity: {result['score']:.4f}"
    )

    print()

    print(result["document"])


if not found:
    print("No Similar Memories")

print("=" * 60)