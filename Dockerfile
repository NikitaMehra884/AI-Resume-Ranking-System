# Production Dockerfile for AI Resume Ranking System Backend (FastAPI + Sentence Transformers + FAISS)
FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    ENVIRONMENT=production \
    PORT=8000

WORKDIR /app

# Install minimal system deps for building/running wheels and psycopg2
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libgomp1 \
    && rm -rf /var/lib/apt/lists/*

# Install CPU-only PyTorch first to keep image size small (avoids huge CUDA wheels)
RUN pip install --upgrade pip && \
    pip install torch==2.3.1 --index-url https://download.pytorch.org/whl/cpu

# Install remaining backend dependencies
COPY requirements.txt /app/requirements.txt
RUN pip install -r /app/requirements.txt

# Copy backend application and required data directory
COPY backend /app/backend
COPY data /app/data
COPY scripts /app/scripts

# Ensure writable directories exist for SQLite and HuggingFace model cache
RUN mkdir -p /app/data /app/cache/sentence_transformers /app/backend/outputs

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD python -c "import os, urllib.request; urllib.request.urlopen(f'http://127.0.0.1:{os.environ.get(\"PORT\", \"8000\")}/health')"

CMD ["sh", "-c", "uvicorn backend.app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
