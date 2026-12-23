FROM python:3.12-slim

WORKDIR /app
ENV PYTHONUNBUFFERED=1 MEM0_TELEMETRY=False MEM0_DIR=/data HOME=/data FASTEMBED_CACHE_PATH=/models
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt \
    && python -c "from fastembed import SparseTextEmbedding, TextEmbedding; TextEmbedding('BAAI/bge-base-en-v1.5'); SparseTextEmbedding('Qdrant/bm25')" \
    && useradd --uid 10001 --home-dir /data app \
    && mkdir -p /data && chown -R app /data /models
# The embedding models are already in the image.
ENV HF_HUB_OFFLINE=1
COPY server.py .
USER app
CMD ["python", "server.py"]
