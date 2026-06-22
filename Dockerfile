FROM python:3.12-slim AS builder

# Build stage: install build deps and build wheels
ENV PYTHONUNBUFFERED=1
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    gcc \
    libffi-dev \
    libssl-dev \
    python3-dev \
    musl-dev \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt /app/
RUN pip install --upgrade pip setuptools wheel \
    && pip wheel --no-cache-dir -r requirements.txt -w /wheels

FROM python:3.12-slim

# Runtime stage: minimal runtime image
ENV PYTHONUNBUFFERED=1
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    net-tools \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy built wheels from the builder and install them
COPY --from=builder /wheels /wheels
COPY requirements.txt /app/
RUN pip install --no-cache-dir --no-index --find-links=/wheels -r requirements.txt

# Copy application code
COPY . /app/

# Expose port 8000 (Uvicorn will run here)
EXPOSE 8000

# Run the Uvicorn server
CMD ["uvicorn", "com.mhire.app.main:app", "--host", "0.0.0.0", "--port", "8000"]