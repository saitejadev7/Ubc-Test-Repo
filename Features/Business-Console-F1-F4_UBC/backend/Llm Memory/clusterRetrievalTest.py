import json

from memory_store import find_best_cluster


with open("input.json", "r", encoding="utf-8") as f:
    question = json.load(f)["question"]


cluster, score = find_best_cluster(question)

print()
print("Question:")
print(question)

print()
print(f"Best cluster: {cluster}")
print(f"Similarity: {score:.4f}")