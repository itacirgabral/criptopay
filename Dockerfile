FROM golang:1.21-alpine AS builder
WORKDIR /app
COPY . .
RUN go build -o criptopay ./cmd/criptopay

FROM scratch
COPY --from=builder /app/criptopay /criptopay
ENTRYPOINT ["/criptopay"]
