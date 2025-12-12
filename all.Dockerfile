# DataFlow Platform - Multi-service Docker Build
FROM debian:bookworm-slim as base

RUN apt-get update -y && apt-get install -y \
    ca-certificates \
    curl \
    tzdata \
    && rm -rf /var/lib/apt/lists/*

ENV TZ=UTC
LABEL maintainer="DataFlow Platform Team"
LABEL description="DataFlow Platform - Modern Data Processing System"

WORKDIR /app

FROM golang:1.24.9-bookworm as builder

ARG VERSION=dev
ENV VERSION $VERSION
ARG BUILD_TIMESTAMP
ENV BUILD_TIMESTAMP $BUILD_TIMESTAMP

RUN apt-get update && apt-get install -y gcc libc6-dev && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Create directory structure for new naming
RUN mkdir -p dataflow-base messaging eventslog dataflow-core dataflow-app gateway sync-sidecar sync-controller ingress-manager config-manager admin reprocessing-worker
RUN mkdir -p connectors connectors/airbytecdk connectors/firebase

# Copy go.mod files for dependency caching
COPY dataflow-base/go.* ./dataflow-base/
COPY messaging/go.* ./messaging/
COPY eventslog/go.* ./eventslog/
COPY dataflow-core/go.* ./dataflow-core/
COPY dataflow-app/go.* ./dataflow-app/
COPY gateway/go.* ./gateway/
COPY sync-sidecar/go.* ./sync-sidecar/
COPY sync-controller/go.* ./sync-controller/
COPY ingress-manager/go.* ./ingress-manager/
COPY config-manager/go.* ./config-manager/
COPY admin/go.* ./admin/
COPY reprocessing-worker/go.* ./reprocessing-worker/
COPY connectors/airbytecdk/go.* ./connectors/airbytecdk/
COPY connectors/firebase/go.* ./connectors/firebase/
COPY go.work ./go.work
COPY go.work.sum ./go.work.sum

# Download dependencies with caching
RUN --mount=type=cache,id=go_mod,mode=0755,target=/go/pkg/mod go mod download

# Copy source code
COPY . .

# Build all services with optimizations
RUN --mount=type=cache,id=go_mod,mode=0755,target=/go/pkg/mod \
    go build -ldflags="-X main.Commit=$VERSION -X main.Timestamp=$BUILD_TIMESTAMP -s -w" -o dataflow-app ./dataflow-app && \
    go build -ldflags="-X main.Commit=$VERSION -X main.Timestamp=$BUILD_TIMESTAMP -s -w" -o gateway ./gateway && \
    go build -ldflags="-X main.Commit=$VERSION -X main.Timestamp=$BUILD_TIMESTAMP -s -w" -o sidecar ./sync-sidecar && \
    go build -ldflags="-X main.Commit=$VERSION -X main.Timestamp=$BUILD_TIMESTAMP -s -w" -o syncctl ./sync-controller && \
    go build -ldflags="-X main.Commit=$VERSION -X main.Timestamp=$BUILD_TIMESTAMP -s -w" -o ingmgr ./ingress-manager && \
    go build -ldflags="-X main.Commit=$VERSION -X main.Timestamp=$BUILD_TIMESTAMP -s -w" -o config-manager ./config-manager && \
    go build -ldflags="-X main.Commit=$VERSION -X main.Timestamp=$BUILD_TIMESTAMP -s -w" -o admin ./admin && \
    go build -ldflags="-X main.Commit=$VERSION -X main.Timestamp=$BUILD_TIMESTAMP -s -w" -o reprocessing-worker ./reprocessing-worker

# DataFlow App Service
FROM base as dataflow-app
COPY --from=builder /app/dataflow-app ./
EXPOSE 3042
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:3042/health || exit 1
CMD ["/app/dataflow-app"]

# Gateway Service (HTTP API)
FROM base as gateway
COPY --from=builder /app/gateway ./
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1
CMD ["/app/gateway"]

# Sync Sidecar
FROM base as sidecar
COPY --from=builder /app/sidecar ./
CMD ["/app/sidecar"]

# Sync Controller
FROM base as syncctl
COPY --from=builder /app/syncctl ./
EXPOSE 3043
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:3043/health || exit 1
CMD ["/app/syncctl"]

# Ingress Manager
FROM base as ingmgr
COPY --from=builder /app/ingmgr ./
EXPOSE 3044
CMD ["/app/ingmgr"]

# Config Manager
FROM base as config-manager
COPY --from=builder /app/config-manager ./
EXPOSE 3045
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:3045/health || exit 1
CMD ["/app/config-manager"]

# Admin Service
FROM base as admin
COPY --from=builder /app/admin ./
EXPOSE 3046
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:3046/health || exit 1
CMD ["/app/admin"]

# Reprocessing Worker
FROM base as reprocessing-worker
COPY --from=builder /app/reprocessing-worker ./
CMD ["/app/reprocessing-worker"]
