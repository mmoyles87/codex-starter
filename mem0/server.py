"""MCP server that gives Codex a private long-term memory, backed by mem0 and Qdrant."""

import hmac
import os

import uvicorn
from mcp.server.fastmcp import FastMCP
from mem0 import Memory
from starlette.responses import JSONResponse

USER_ID = os.environ.get("MEM0_USER_ID", "home")
TOKEN = os.environ["MEM0_TOKEN"]
OPENAI_API_KEY = os.environ.get("OPENAI_API_KEY", "")

if len(TOKEN) < 32:
    raise SystemExit("MEM0_TOKEN must be at least 32 characters. Create one with: openssl rand -hex 32")

# mem0 always builds an LLM client, but only calls it when add_memory runs with infer=True.
llm_config = {"api_key": OPENAI_API_KEY or "unused"}
if os.environ.get("MEM0_LLM_MODEL"):
    llm_config["model"] = os.environ["MEM0_LLM_MODEL"]

memory = Memory.from_config(
    {
        "vector_store": {
            "provider": "qdrant",
            "config": {
                "host": os.environ.get("QDRANT_HOST", "qdrant"),
                "port": 6333,
                "collection_name": f"mem0_{USER_ID}",
                "embedding_model_dims": 768,
            },
        },
        "embedder": {
            "provider": "fastembed",
            "config": {"model": "BAAI/bge-base-en-v1.5", "embedding_dims": 768},
        },
        "llm": {"provider": "openai", "config": llm_config},
        "history_db_path": "/data/history.db",
    }
)

mcp = FastMCP("memory", host="0.0.0.0", port=8780, stateless_http=True)


def _owned(memory_id: str) -> None:
    found = memory.get(memory_id)
    if not found or found.get("user_id") != USER_ID:
        raise ValueError(f"No memory with id {memory_id}")


@mcp.tool()
def add_memory(content: str, metadata: dict | None = None, infer: bool = False) -> dict:
    """Save one durable fact, preference or decision.

    Write content as a single self-contained sentence. infer=True asks an OpenAI model to split a
    longer passage into separate facts, and needs OPENAI_API_KEY on the server.
    """
    if infer and not OPENAI_API_KEY:
        raise ValueError("infer=True needs OPENAI_API_KEY on the server. Send one fact with infer=False.")
    return memory.add(content, user_id=USER_ID, metadata=metadata or {}, infer=infer)


@mcp.tool()
def search_memory(query: str, limit: int = 10) -> dict:
    """Find memories by meaning. A higher score is a closer match."""
    return memory.search(query=query, filters={"user_id": USER_ID}, top_k=limit)


@mcp.tool()
def get_all_memories(limit: int = 100) -> dict:
    """List memories without ranking them."""
    return memory.get_all(filters={"user_id": USER_ID}, top_k=limit)


@mcp.tool()
def update_memory(memory_id: str, content: str) -> dict:
    """Replace the text of a memory. Use this to correct a stale one."""
    _owned(memory_id)
    memory.update(memory_id=memory_id, data=content)
    return {"updated": memory_id}


@mcp.tool()
def delete_memory(memory_id: str) -> dict:
    """Delete one memory by id."""
    _owned(memory_id)
    memory.delete(memory_id=memory_id)
    return {"deleted": memory_id}


class RequireToken:
    """Reject any HTTP request that lacks the bearer token."""

    def __init__(self, app):
        self.app = app

    async def __call__(self, scope, receive, send):
        if scope["type"] == "http":
            sent = dict(scope["headers"]).get(b"authorization", b"")
            if not hmac.compare_digest(sent, f"Bearer {TOKEN}".encode()):
                await JSONResponse({"error": "unauthorized"}, status_code=401)(scope, receive, send)
                return
        await self.app(scope, receive, send)


if __name__ == "__main__":
    uvicorn.run(RequireToken(mcp.streamable_http_app()), host="0.0.0.0", port=8780)
