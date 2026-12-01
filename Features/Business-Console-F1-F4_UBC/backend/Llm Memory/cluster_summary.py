import ollama
MODEL = "qwen2.5"

# import os
# from groq import Groq
# from dotenv import load_dotenv
# 
# # Load local memory test environment
# load_dotenv()
# 
# # Initialize Groq Client
# client = Groq(api_key=os.environ.get("GROQ_API_KEY"))
# MODEL = "llama-3.3-70b-versatile"


SYSTEM_PROMPT = """

You are summarising a collection of related memories.

Your task is to produce a concise summary of the information contained in the memories.
For each topic write down the topic heading then for each:
Focus on:
- The overall topic.
- The user's goals.
- Important information learned so far.

Do not invent information.
Only summarise what is present in the memories.
IMPORTANT
Make sure the summary is less than 200 words.
"""

def generate_cluster_summary(cluster_docs):
    """
    Takes a list of cluster documents (strings)
    and returns a summary of the cluster.
    """

    combined_text = "\n\n".join(cluster_docs)

    response = ollama.chat(
        model=MODEL,
        messages=[
            {
                "role": "system",
                "content": SYSTEM_PROMPT
            },
            {
                "role": "user",
                "content": f"Summarise the following memories:\n\n{combined_text}"
            }
        ]
    )

    return response["message"]["content"]

# def summarize_cluster(cluster, collection):
# def summarize_cluster(cluster, collection, docs=None):
#     """
#     cluster: dict from clusters.json
#     collection: chromadb collection instance

#     Returns:
#         string summary
#     """

#     summaries_input = []

#     for doc_id in cluster.get("members", []):
#         result = collection.get(ids=[doc_id])
#         docs = result.get("documents", [])
#         if docs:
#             summaries_input.append(docs[0])
#     if not summaries_input:
#         return ""
#     return generate_cluster_summary(summaries_input)

def summarize_cluster(cluster=None, collection=None, docs=None):
    """
    Summarizes either:
      - a supplied list of documents (docs), or
      - all memories in a cluster.
    """

    # If documents were already supplied, use them directly.
    if docs is not None:
        if not docs:
            return ""

        return generate_cluster_summary(docs)

    # Otherwise summarize the entire cluster.
    if cluster is None or collection is None:
        return ""

    summaries_input = []

    for doc_id in cluster.get("members", []):
        result = collection.get(ids=[doc_id])

        documents = result.get("documents", [])

        if documents:
            summaries_input.append(documents[0])

    if not summaries_input:
        return ""

    return generate_cluster_summary(summaries_input)

# def summarize_cluster(cluster, collection, docs=None):
#     # response = client.chat.completions.create(
#     #     model=MODEL,
#     #     messages=[
#     #         {
#     #             "role": "system",
#     #             "content": SYSTEM_PROMPT
#     #         },
#     #         {
#     #             "role": "user",
#     #             "content": f"Summarise the following memories:\n\n{combined_text}"
#     #         }
#     #     ]
#     # )
#     # 
#     # return response.choices[0].message.content

# def summarize_cluster(cluster, collection):
#     """
#     cluster: dict from clusters.json
#     collection: chromadb collection instance
#     docs: optional list of already retrieved memory documents

#     Returns:
#         string summary
#     """

#     # If docs were provided, summarize those directly
#     if docs is not None:
#         if not docs:
#             return ""

#         return generate_cluster_summary(docs)


#     # Otherwise summarize the whole cluster
#     summaries_input = []

#     for doc_id in cluster.get("members", []):
#         result = collection.get(ids=[doc_id])

#         documents = result.get("documents", [])

#         if documents:
#             summaries_input.append(documents[0])

#     if not summaries_input:
#         return ""

#     return generate_cluster_summary(summaries_input)

def get_dynamic_word_limit(num_memories: int) -> int:
    """
    Calculates a dynamic word limit based on the number of memories,
    bounded between 150 and 500 words for optimal context.
    """
    raw_limit = num_memories * 10
    if raw_limit < 150:
        return 150
    elif raw_limit > 500:
        return 500
    else:
        return raw_limit

def generate_incremental_update(existing_summary: str, new_docs: list[str], target_words: int) -> str:
    """
    Integrates new memories into the existing cluster summary using Groq.
    """
    combined_new = "\n\n".join(new_docs)
    prompt = f"""
You are maintaining a running summary of a collection of related memories.

Existing summary:
{existing_summary}

New memories to integrate:
{combined_new}

Your task is to update the existing summary to incorporate the new memories.
For each topic write down the topic heading then for each:
Focus on:
- The overall topic.
- The user's goals.
- Important information learned so far.

Do not invent information.
Keep the output updated, cohesive, and make sure the summary is less than {target_words} words.
"""
    response = ollama.chat(
        model=MODEL,
        messages=[
            {"role": "system", "content": "You are maintaining a running summary of related memories."},
            {"role": "user", "content": prompt}
        ]
    )
    return response["message"]["content"]

    # response = client.chat.completions.create(
    #     model=MODEL,
    #     messages=[
    #         {"role": "system", "content": "You are maintaining a running summary of related memories."},
    #         {"role": "user", "content": prompt}
    #     ]
    # )
    # return response.choices[0].message.content



