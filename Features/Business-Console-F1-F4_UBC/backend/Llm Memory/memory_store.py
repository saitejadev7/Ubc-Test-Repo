import chromadb

import uuid

import requests

import time

import math

import os

import json

import hashlib

from cluster_summary import summarize_cluster, get_dynamic_word_limit, generate_incremental_update



try:

    import ollama

except ImportError:  # pragma: no cover - optional dependency

    ollama = None

OLLAMA_URL = "http://localhost:11434/api/embed"

EMBED_MODEL = "mxbai-embed-large"

CLUSTER_FILE="clusters.json"

SHORT_TERM_SUMMARIES_FILE = "short_term_summaries.json"

SIM_THRESHOLD = 0.65



def load_session_summaries() -> dict:

    """Loads session summaries from the local state JSON file."""

    if not os.path.exists(SHORT_TERM_SUMMARIES_FILE):

        return {"summaries": {}}

    try:

        with open(SHORT_TERM_SUMMARIES_FILE, "r", encoding="utf-8") as f:

            content = f.read().strip()

            if not content:

                return {"summaries": {}}

            return json.loads(content)

    except Exception as e:

        print("[memory] Failed to load session summaries:", e)

        return {"summaries": {}}



def save_session_summaries(data: dict):

    """Saves session summaries to the local state JSON file."""

    try:

        with open(SHORT_TERM_SUMMARIES_FILE, "w", encoding="utf-8") as f:

            json.dump(data, f, indent=2)

    except Exception as e:

        print("[memory] Failed to save session summaries:", e)





# cluster state

clusters = {}

cluster_counter = 0



# DB

client = chromadb.PersistentClient(

    path="./memory_db"

)



#

collection = client.get_or_create_collection(

    name="qa_memory"

)



shared_collection = client.get_or_create_collection(

    name="shared_long_term"

)

def get_shared_collection():

    return shared_collection



short_term_collections = {}

summary_collections = {}



def get_short_term_collection(agent_name: str):

    return client.get_or_create_collection(

        name=f"short_term_{agent_name}"

    )





def get_summary_collection(agent_name: str):

    return client.get_or_create_collection(

        name=f"summaries_{agent_name}"

    )

#



def load_clusters():

    global clusters, cluster_counter



    if not os.path.exists(CLUSTER_FILE):

        clusters = {}

        cluster_counter = 0

        return



    try:

        with open(CLUSTER_FILE, "r") as f:

            content = f.read().strip()



            # handle empty file

            if not content:

                clusters = {}

                cluster_counter = 0

                return



            data = json.loads(content)



        clusters = data.get("clusters", {})

        cluster_counter = data.get("counter", 0)



        # safety patch for old clusters

        for cid in clusters:



            clusters[cid].setdefault("members", [])

            clusters[cid].setdefault("summary", "")



    except Exception as e:

        print("[memory] Failed to load clusters:", e)

        clusters = {}

        cluster_counter = 0



def save_clusters():



    with open(CLUSTER_FILE, "w") as f:



        f.write("{\n")

        f.write('  "clusters": {\n')



        items = list(clusters.items())



        for i, (cid, data) in enumerate(items):



            cluster_json = json.dumps(data, separators=(",", ":"))



            comma = "," if i < len(items) - 1 else ""



            f.write(f'    "{cid}": {cluster_json}{comma}\n')



        f.write("  },\n")

        f.write(f'  "counter": {cluster_counter}\n')

        f.write("}\n")

# execute once during import

load_clusters()



MODEL = "qwen2.5"



# import os

# from groq import Groq

# from dotenv import load_dotenv

#

# load_dotenv()

# client = Groq(api_key=os.environ.get("GROQ_API_KEY"))

# MODEL = "llama-3.3-70b-versatile"





def update_short_term_summary(previous_summary, new_memories):

    """

    Incrementally updates a running memory summary.

    """



    combined = "\n\n".join(new_memories)



    prompt = f"""

You are maintaining a running memory summary of a conversation.



Existing summary:

{previous_summary}



New information:

{combined}



Update the summary to include the new information.



Keep it concise and remove redundant details.

"""



    if ollama is None:

        return previous_summary or combined



    try:

        response = ollama.chat(

            model=MODEL,

            messages=[

                {"role": "user", "content": prompt}

            ]

        )

        return response["message"]["content"]

    except Exception as exc:

        print(f"[memory] Summary generation unavailable, using fallback text: {exc}")

        return previous_summary or combined



    # response = client.chat.completions.create(

    #     model=MODEL,

    #     messages=[

    #         {"role": "user", "content": prompt}

    #     ]

    # )

    #

    # return response.choices[0].message.content





def debug_clusters():

    for cid, data in clusters.items():



        print("\n====================")

        print("Cluster:", cid)

        print("Count:", data["count"])

        print("Members:", len(data.get("members", [])))

        print("Summary:", data.get("summary", ""))



        centroid = data["centroid"]



        print("Centroid preview:", centroid[:5], "...", centroid[-5:])



def assign_cluster(embedding):

    global cluster_counter

    best_cluster = None

    best_score = -1



    # compare to existing clusters

    for cid, data in clusters.items():



        centroid = data["centroid"]



        score = cosine_similarity(embedding, centroid)



        if score > best_score:

            best_score = score

            best_cluster = cid



    # decide match or new cluster

    if best_score >= SIM_THRESHOLD and best_cluster is not None:



        # update cluster (incremental centroid update)

        data = clusters[best_cluster]



        n = data["count"]

        old_centroid = data["centroid"]



        new_centroid = [

            (old_centroid[i] * n + embedding[i]) / (n + 1)

            for i in range(len(embedding))

        ]



        data["centroid"] = new_centroid

        data["count"] += 1



        return best_cluster



    # create new cluster

    cluster_id = f"cluster_{cluster_counter}"

    cluster_counter += 1



    clusters[cluster_id] = {

        "centroid": embedding,

        "count": 1,

        "members": [],

        "summary": ""

    }

    save_clusters()

    return cluster_id



def cosine_similarity(a, b):

    dot = sum(x*y for x, y in zip(a, b))

    norm_a = math.sqrt(sum(x*x for x in a))

    norm_b = math.sqrt(sum(x*x for x in b))



    if norm_a == 0 or norm_b == 0:

        return 0.0



    return dot / (norm_a * norm_b)



def normalize_question(q: str) -> str:

    return q.strip().lower()



def _fallback_embedding(text: str, dimensions: int = 32) -> list[float]:

    digest = hashlib.sha256(text.encode("utf-8")).digest()

    vector = [((byte / 255.0) * 2.0) - 1.0 for byte in digest]

    if len(vector) < dimensions:

        vector.extend([0.0] * (dimensions - len(vector)))

    return vector[:dimensions]





def generate_embedding(text):

    try:

        response = requests.post(

            OLLAMA_URL,

            json={

                "model": EMBED_MODEL,

                "input": text

            },

            timeout=5,

        )

        response.raise_for_status()

        data = response.json()

        return data["embeddings"][0]

    except Exception as exc:

        print(f"[memory] Falling back to deterministic embedding because Ollama is unavailable: {exc}")

        return _fallback_embedding(text)



def store_qa(question: str, answer: str, conversation_id: str = "default", feature: str = "general", collection=None):

    if collection is None:

        collection = get_shared_collection()



    question_key = normalize_question(question)

    timestamp = time.time()

    doc_text = f"""

QUESTION:

{question}

ANSWER:

{answer}

""".strip()



    doc_id = str(uuid.uuid4())

    embedding = generate_embedding(doc_text)

    cluster_id = assign_cluster(embedding)

    collection.add(

        ids=[doc_id], documents=[doc_text], embeddings=[embedding],

        metadatas=[{"type": "qa_pair", "question_key": question_key,

                    "timestamp": timestamp, "cluster_id": cluster_id,

                    "conversation_id": conversation_id,

                    "feature": feature,

                    "isSummarizedForShort": False, "isSummarizedForLong": False}])

    clusters[cluster_id]["members"].append(doc_id)

    save_clusters()



    # Trigger both short-term and long-term consolidation pipelines

    check_short_term_consolidation(conversation_id, collection)

    check_long_term_consolidation(cluster_id, collection)



    print(f"[memory] Stored QA pair: {doc_id} (feature={feature}, conversation={conversation_id})")

    print("\n=== CLUSTERS ===")

    # debug_clusters()

    prune_old_versions(question_key, collection)

    return cluster_id







def retrieve_relevant_memories(query, k=3, collection=None):

    if collection is None:

        collection = get_shared_collection()

    query_embedding = generate_embedding(query)

    results = collection.query(

        query_embeddings=[query_embedding],

        n_results=5  # get more candidates first

    )

    docs = results.get("documents", [[]])[0]

    metas = results.get("metadatas", [[]])[0]



    combined = list(zip(docs, metas))



    # sort by timestamp (NEWEST FIRST)

    combined.sort(

        key=lambda x: x[1].get("timestamp", 0) if x[1] else 0,

        reverse=True)



    # take top k AFTER sorting

    top_docs = [doc for doc, meta in combined[:k]]



    return top_docs



# def prune_old_versions(question_key: str):

def prune_old_versions(question_key, collection):

    all_items = collection.get()



    ids = all_items.get("ids", [])

    metadatas = all_items.get("metadatas", [])



    # collect all matching entries

    matches = []



    for doc_id, meta in zip(ids, metadatas):



        if not meta:

            continue



        if meta.get("question_key") == question_key:

            matches.append((doc_id, meta.get("timestamp", 0)))



    # nothing to prune

    if len(matches) <= 3:

        return



    # sort by oldest first

    matches.sort(key=lambda x: x[1])



    # delete oldest extras

    to_delete = [doc_id for doc_id, _ in matches[:-3]]



    collection.delete(ids=to_delete)

    for cid in clusters:



        clusters[cid]["members"] = [



            x

            for x in clusters[cid]["members"]



            if x not in to_delete

        ]



    save_clusters()

    print(f"[memory] Pruned {len(to_delete)} old versions for: {question_key}")



def get_active_short_term_buffer(conversation_id: str, collection=None) -> list:

    """

    Retrieves all unsummarized QA pairs for a specific conversation.

    Returns a list of tuples: (id, doc_text, metadata)

    """

    if collection is None:

        collection = get_shared_collection()



    results = collection.get(

        where={

            "$and": [

                {"conversation_id": conversation_id},

                {"isSummarizedForShort": False}

            ]

        }

    )



    ids = results.get("ids", [])

    documents = results.get("documents", [])

    metadatas = results.get("metadatas", [])



    combined = list(zip(ids, documents, metadatas))

    # Sort chronologically by timestamp (oldest first for correct reading order)

    combined.sort(key=lambda x: x[2].get("timestamp", 0) if x[2] else 0)

    return combined



def check_short_term_consolidation(conversation_id: str, collection=None):

    """

    If the active (unsummarized) short-term buffer hits 5 items:

    1. Consolidates them into the running session summary (stored in short_term_summaries.json).

    2. Marks those 5 items as isSummarizedForShort = True.

    """

    if collection is None:

        collection = get_shared_collection()



    active_buffer = get_active_short_term_buffer(conversation_id, collection)

    if len(active_buffer) < 5:

        return



    # Take the 5 oldest unsummarized items

    chunk = active_buffer[:5]

    doc_ids = [item[0] for item in chunk]

    doc_texts = [item[1] for item in chunk]



    # Load session summaries

    state = load_session_summaries()

    summaries = state.setdefault("summaries", {})

    existing_summary = summaries.get(conversation_id, "")



    # Groq-based summary update

    new_summary = update_short_term_summary(existing_summary, doc_texts)

    summaries[conversation_id] = new_summary

    save_session_summaries(state)



    # Set isSummarizedForShort = True on those documents in the database

    updated_metadatas = []

    for item in chunk:

        meta = dict(item[2])

        meta["isSummarizedForShort"] = True

        updated_metadatas.append(meta)



    collection.update(ids=doc_ids, metadatas=updated_metadatas)

    print(f"[memory] Short-term summary updated and active buffer cleared for conversation: {conversation_id}")



def check_long_term_consolidation(cluster_id: str, collection=None):

    """

    If a cluster has 5+ unconsolidated items, fold the oldest 5 into the

    cluster summary and mark them as consolidated.

    """

    if collection is None:

        collection = get_shared_collection()



    unconsolidated = collection.get(

        where={

            "$and": [

                {"cluster_id": cluster_id},

                {"isSummarizedForLong": False},

            ]

        }

    )



    combined = list(zip(

        unconsolidated.get("ids", []),

        unconsolidated.get("documents", []),

        unconsolidated.get("metadatas", []),

    ))

    combined.sort(key=lambda x: x[2].get("timestamp", 0) if x[2] else 0)



    if len(combined) < 5:

        return



    chunk = combined[:5]

    doc_ids = [item[0] for item in chunk]

    doc_texts = [item[1] for item in chunk]



    cluster = clusters[cluster_id]

    existing_summary = cluster.get("summary", "").strip()

    target_words = get_dynamic_word_limit(len(cluster.get("members", [])))



    cluster["summary"] = generate_incremental_update(existing_summary, doc_texts, target_words)

    save_clusters()



    # Mark as consolidated so they aren't summarized again

    updated_metadatas = []

    for item in chunk:

        meta = dict(item[2])

        meta["isSummarizedForLong"] = True

        updated_metadatas.append(meta)

    collection.update(ids=doc_ids, metadatas=updated_metadatas)

    print(f"[memory] Incremental cluster summary updated for cluster: {cluster_id}")



def get_relevant_summaries(query):

    """

    Finds the cluster whose centroid is most similar to the query,

    retrieves the most relevant memories inside that cluster,

    and generates a query-specific summary.

    """



    SIMILARITY_THRESHOLD = 0.65



    cluster_id, similarity = find_best_cluster(query)



    if cluster_id is None:

        return []



    cluster = clusters.get(cluster_id)



    if cluster is None:

        return []



    # Search only within the selected cluster

    # grab top 5 ranked most similar memories

    results = search_cluster(

        cluster_id,

        query,

        k=5

    )



    docs = []



    for result in results:



        if result["score"] < SIMILARITY_THRESHOLD:

            continue



        docs.append(result["document"])



    # No relevant memories found

    if not docs:

        print(

            f"[summary] No relevant memories found in {cluster_id} "

            f"(cluster similarity={similarity:.4f})"

        )

        return []





    # Generate summary

    # def summarize_cluster(cluster, collection, docs=None):

    summary = summarize_cluster(docs=docs)



    print(

        f"[summary] Generated summary from {len(docs)} memories "

        f"in {cluster_id} (cluster similarity={similarity:.4f})"

    )



    return [summary]





def get_relevant_summaries_for_cluster(cluster_id: str, collection=None) -> list[str]:
    """
    Return the saved cluster summary and raw QA memories that have not
    yet been consolidated into the long-term summary.
    """
    if collection is None:
        collection = get_shared_collection()

    cluster = clusters.get(cluster_id)
    if cluster is None:
        return []

    context_elements = []

    # Include the existing long-term cluster summary, if available.
    summary = cluster.get("summary", "").strip()
    if summary:
        context_elements.append(f"Cluster summary:\n{summary}")

    # Include memories in this cluster that are not yet summarized.
    unconsolidated = collection.get(
        where={
            "$and": [
                {"cluster_id": cluster_id},
                {"isSummarizedForLong": False},
            ]
        },
        include=["documents", "metadatas"],
    )

    documents = unconsolidated.get("documents", [])
    metadatas = unconsolidated.get("metadatas", [])
    items = list(zip(documents, metadatas))
    items.sort(
        key=lambda item: item[1].get("timestamp", 0) if item[1] else 0
    )

    for document, _ in items:
        context_elements.append(f"Recent Unconsolidated Memory:\n{document}")

    return context_elements


def get_relevant_summaries(query: str, collection=None, exclude_ids=None) -> list[str]:

    """

    Finds the cluster whose centroid is closest to the query and returns:

      1. The cluster's incremental summary (if one exists)

      2. Raw QA pairs in that cluster not yet folded into the summary

         (gap resolution), minus anything in exclude_ids

    """

    if collection is None:

        collection = get_shared_collection()

    exclude_ids = set(exclude_ids or [])



    cluster_id, similarity = find_best_cluster(query)

    if cluster_id is None or similarity < SIM_THRESHOLD:

        print(f"[summary] No cluster close enough (best similarity={similarity:.4f})")

        return []



    cluster = clusters.get(cluster_id)

    if cluster is None:

        return []



    context_elements = []



    summary = cluster.get("summary", "").strip()

    if summary:

        context_elements.append(f"Cluster summary:\n{summary}")



    unconsolidated = collection.get(

        where={

            "$and": [

                {"cluster_id": cluster_id},

                {"isSummarizedForLong": False},

            ]

        }

    )

    ids = unconsolidated.get("ids", [])

    docs = unconsolidated.get("documents", [])

    metas = unconsolidated.get("metadatas", [])



    items = [

        (doc, meta)

        for doc_id, doc, meta in zip(ids, docs, metas)

        if doc_id not in exclude_ids

    ]

    items.sort(key=lambda x: x[1].get("timestamp", 0) if x[1] else 0)



    for doc, _ in items:

        context_elements.append(f"Recent Unconsolidated Memory:\n{doc}")



    print(

        f"[summary] Using {cluster_id} (similarity={similarity:.4f}), "

        f"summary={'yes' if summary else 'no'}, raw items={len(items)}"

    )

    return context_elements



def merge_similar_clusters(threshold=0.65):

    """

    Repeatedly merges the most similar pair of clusters until

    no remaining pair exceeds the threshold.



    Only modifies cluster data.

    Chroma documents are not touched because cluster members

    may exist across different collections.

    """



    merged_any = False



    while True:



        best_pair = None

        best_score = threshold



        cluster_ids = list(clusters.keys())



        # ----------------------------

        # Find most similar pair

        # ----------------------------

        for i in range(len(cluster_ids)):

            for j in range(i + 1, len(cluster_ids)):

                cid1 = cluster_ids[i]

                cid2 = cluster_ids[j]



                score = cosine_similarity(clusters[cid1]["centroid"], clusters[cid2]["centroid"])



                if score > best_score:

                    best_score = score

                    best_pair = (cid1, cid2)



        # no more merges possible

        if best_pair is None:

            break

        cid_keep, cid_remove = best_pair



        c1 = clusters[cid_keep]

        c2 = clusters[cid_remove]

        print(f"[merge] {cid_keep} <- {cid_remove} "f"(similarity={best_score:.4f})")

        # ----------------------------

        # Weighted centroid update

        # ----------------------------

        n1 = c1["count"]

        n2 = c2["count"]



        c1["centroid"] = [

            (c1["centroid"][i] * n1 + c2["centroid"][i] * n2)/(n1 + n2)

            for i in range(len(c1["centroid"]))

        ]



        # ----------------------------

        # Combine members

        # ----------------------------

        c1["members"].extend(c2.get("members", []))

        # count should match members

        c1["count"] = len(c1["members"])





        # ----------------------------

        # Handle summaries

        # ----------------------------

        if c1.get("summary") and c2.get("summary"):

            c1["summary"] = (c1["summary"]+ "\n\n"+ c2["summary"])



        elif c2.get("summary"):

            c1["summary"] = c2["summary"]





        # ----------------------------

        # Remove merged cluster

        # ----------------------------

        del clusters[cid_remove]



        merged_any = True



    if merged_any:

        save_clusters()



    print("[merge] Finished.")



# cluster comparisono



def cosine_similarity(a, b):

    """Return cosine similarity between two vectors."""



    dot = sum(x * y for x, y in zip(a, b))



    mag_a = math.sqrt(sum(x * x for x in a))

    mag_b = math.sqrt(sum(y * y for y in b))



    if mag_a == 0 or mag_b == 0:

        return 0.0



    return dot / (mag_a * mag_b)



def find_best_cluster(question: str):

    """

    Embed the question and compare it against every cluster centroid.

    Returns the best matching cluster and similarity score.

    """



    embedding = generate_embedding(question)



    # this is already looaded but just incase I have done it here aswell for my seperate test

    load_clusters()



    best_cluster = None

    best_score = -1



    for cluster_id, cluster in clusters.items():



        score = cosine_similarity(embedding, cluster["centroid"])



        print(f"{cluster_id}: {score:.4f}")



        if score > best_score:

            best_score = score

            best_cluster = cluster_id



    return best_cluster, best_score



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
