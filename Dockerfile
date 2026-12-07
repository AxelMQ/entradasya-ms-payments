# ==============================================================================
# Dockerfile: ms-payments (Go Distroless Static - Multi-Stage Non-Root)
# ==============================================================================

# Etapa 1: Compilación estática optimizada
FROM golang:1.25-alpine AS builder

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY cmd ./cmd
COPY internal ./internal
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /app/ms-payments-bin ./cmd/api

# Etapa 2: Imagen distroless estática (~2 MB base, sin shell ni gestor de paquetes)
FROM gcr.io/distroless/static-debian12:nonroot AS runner

WORKDIR /app

COPY --from=builder --chown=nonroot:nonroot /app/ms-payments-bin ./ms-payments-bin

ENV PORT=8004 \
    GIN_MODE=release

EXPOSE 8004

HEALTHCHECK --interval=15s --timeout=3s --start-period=5s --retries=3 \
  CMD ["/app/ms-payments-bin", "-healthcheck"]

USER nonroot:nonroot

ENTRYPOINT ["/app/ms-payments-bin"]
