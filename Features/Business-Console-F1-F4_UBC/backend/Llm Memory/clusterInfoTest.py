import json

CLUSTER_FILE = "clusters.json"


with open(CLUSTER_FILE, "r") as f:
    data = json.load(f)

clusters = data["clusters"]

print(f"Total clusters: {len(clusters)}\n")

for cid, cluster in clusters.items():

    centroid = cluster.get("centroid", [])

    print(
        f"{cid}: "
        f"dimension={len(centroid)}, "
        f"count={cluster.get('count', 'N/A')}, "
        f"members={len(cluster.get('members', []))}"
    )