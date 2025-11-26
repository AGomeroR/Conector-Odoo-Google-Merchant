# syntax=docker/dockerfile:1.7

# ---------- Stage 1: builder ----------
FROM python:3.12-alpine AS builder

ENV PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1 \
    PYTHONDONTWRITEBYTECODE=1

# grpcio publishes musllinux wheels, so no compiler is needed in practice.
# If a future dep bump forces a source build, uncomment the apk add line.
# RUN apk add --no-cache build-base linux-headers

RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

COPY requirements.txt .
RUN pip install --no-compile -r requirements.txt \
 && find /opt/venv -type d -name '__pycache__' -prune -exec rm -rf {} + \
 && find /opt/venv -type d -name 'tests' -prune -exec rm -rf {} + \
 && find /opt/venv -type f \( -name '*.pyc' -o -name '*.pyo' \) -delete

# ---------- Stage 2: runtime ----------
FROM python:3.12-alpine

ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY --from=builder /opt/venv /opt/venv
COPY google_merchant_sync.py ./

RUN adduser -D -H app && chown -R app:app /app
USER app

CMD ["python", "google_merchant_sync.py"]
