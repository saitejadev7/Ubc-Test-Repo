from memory_store import merge_similar_clusters, debug_clusters

print("========== BEFORE ==========")
debug_clusters()

print("\n========== MERGING ==========")
merge_similar_clusters(threshold=0.65)

print("\n========== AFTER ==========")
debug_clusters()