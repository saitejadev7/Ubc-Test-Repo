import chromadb

client = chromadb.PersistentClient(path="./memory_db")

print("=== Memory Database ===\n")

collections = client.list_collections()

total = 0

for collection in collections:
    col = client.get_collection(collection.name)

    count = col.count()
    total += count

    print(f"{collection.name}: {count} memories")

print(f"\nTotal memories: {total}")