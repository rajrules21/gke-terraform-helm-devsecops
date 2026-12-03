# syntax=docker/dockerfile:1

# ---- Builder stage ----
# Build dependencies in an isolated venv so pip/compilers are excluded from final image
FROM python:3.12-slim AS builder

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /build

RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt

# ---- Hardened runtime stage ----
# Minimal image running as dedicated non-root UID/GID 10001 on unprivileged port 8080
FROM python:3.12-slim AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH" \
    PYTHONPATH="/app/src" \
    PORT="8080"

RUN groupadd --gid 10001 appuser \
    && useradd --uid 10001 --gid 10001 --shell /usr/sbin/nologin --create-home appuser

WORKDIR /app

COPY --from=builder /opt/venv /opt/venv
COPY src/ ./src/

RUN chown -R appuser:appuser /app

USER 10001:10001
EXPOSE 8080

CMD ["uvicorn", "sre_api.main:app", "--host", "0.0.0.0", "--port", "8080", "--no-access-log"]
