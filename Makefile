.PHONY: test build clean run install help release release-snapshot release-docker

# Default target
.DEFAULT_GOAL := help

# Build the CLI application
build:
	@echo "Building criptopay..."
	@go build -o bin/criptopay ./cmd/criptopay

# Run tests
test:
	@echo "Running tests..."
	@go test -v ./...

# Run tests with coverage
test-coverage:
	@echo "Running tests with coverage..."
	@go test -v -cover ./...

# Clean build artifacts
clean:
	@echo "Cleaning..."
	@rm -rf bin/ dist/

# Install the CLI to GOPATH/bin
install:
	@echo "Installing criptopay..."
	@go install ./cmd/criptopay

# Run 3DES example
run-3des:
	@echo "Running 3DES example..."
	@go run ./cmd/criptopay -op 3des "4761120000000148"

# Run RMAC example
run-rmac:
	@echo "Running RMAC example..."
	@go run ./cmd/criptopay -op rmac "test"

# Format code
fmt:
	@echo "Formatting code..."
	@go fmt ./...

# Run linter
lint:
	@echo "Running linter..."
	@go vet ./...

# Run all checks (format, lint, test)
check: fmt lint test

# Build release packages with GoReleaser
release:
	@echo "Building release packages..."
	@goreleaser release --clean

# Build snapshot (test release without tag)
release-snapshot:
	@echo "Building snapshot release..."
	@goreleaser release --snapshot --clean

# Build release packages using Docker (no Go/GoReleaser install needed)
release-docker:
	@echo "Building release packages with Docker..."
	@docker build -f Dockerfile.goreleaser -t criptopay-builder .
	@docker create --name criptopay-dist criptopay-builder
	@docker cp criptopay-dist:/dist ./dist
	@docker rm criptopay-dist
	@echo "Packages available in ./dist/"

# Display help
help:
	@echo "Available targets:"
	@echo "  build             - Build the CLI application"
	@echo "  test              - Run tests"
	@echo "  test-coverage     - Run tests with coverage"
	@echo "  clean             - Clean build artifacts"
	@echo "  install           - Install CLI to GOPATH/bin"
	@echo "  run-3des          - Run 3DES example"
	@echo "  run-rmac          - Run RMAC example"
	@echo "  fmt               - Format code"
	@echo "  lint              - Run linter"
	@echo "  check             - Run format, lint, and test"
	@echo "  release           - Build release packages (requires git tag)"
	@echo "  release-snapshot  - Build snapshot release (no tag required)"
	@echo "  release-docker    - Build packages with Docker (no local install needed)"
	@echo "  help              - Display this help message"
