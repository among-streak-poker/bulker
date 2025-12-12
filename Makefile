# DataFlow Platform Makefile
.PHONY: help build test clean run-local stop-local logs rebrand

# Variables
VERSION ?= dev
BUILD_TIMESTAMP := $(shell date -u +%Y-%m-%dT%H:%M:%SZ)
DOCKER_REGISTRY ?= dataflow-platform
SERVICES := gateway dataflow-app config-manager admin sidecar syncctl ingmgr reprocessing-worker

# Default target
help: ## Show this help message
	@echo "🌊 DataFlow Platform - Available Commands:"
	@echo "=========================================="
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

##@ Development
build: ## Build all services
	@echo "🔨 Building DataFlow Platform services..."
	@docker build --target gateway -t $(DOCKER_REGISTRY)/gateway:$(VERSION) \
		--build-arg VERSION=$(VERSION) \
		--build-arg BUILD_TIMESTAMP=$(BUILD_TIMESTAMP) \
		-f all.Dockerfile .
	@docker build --target dataflow-app -t $(DOCKER_REGISTRY)/dataflow-app:$(VERSION) \
		--build-arg VERSION=$(VERSION) \
		--build-arg BUILD_TIMESTAMP=$(BUILD_TIMESTAMP) \
		-f all.Dockerfile .
	@docker build --target config-manager -t $(DOCKER_REGISTRY)/config-manager:$(VERSION) \
		--build-arg VERSION=$(VERSION) \
		--build-arg BUILD_TIMESTAMP=$(BUILD_TIMESTAMP) \
		-f all.Dockerfile .
	@docker build --target admin -t $(DOCKER_REGISTRY)/admin:$(VERSION) \
		--build-arg VERSION=$(VERSION) \
		--build-arg BUILD_TIMESTAMP=$(BUILD_TIMESTAMP) \
		-f all.Dockerfile .
	@echo "✅ Build completed!"

build-local: ## Build services for local development
	@echo "🔨 Building for local development..."
	@go work sync
	@cd dataflow-app && go build -o ../bin/dataflow-app .
	@cd gateway && go build -o ../bin/gateway .
	@cd config-manager && go build -o ../bin/config-manager .
	@cd admin && go build -o ../bin/admin .
	@echo "✅ Local build completed!"

test: ## Run tests for all modules
	@echo "🧪 Running tests..."
	@go work sync
	@go test ./... -v -race -coverprofile=coverage.out
	@echo "✅ Tests completed!"

test-integration: ## Run integration tests
	@echo "🧪 Running integration tests..."
	@docker-compose -f docker-compose.test.yml up --build --abort-on-container-exit
	@docker-compose -f docker-compose.test.yml down -v
	@echo "✅ Integration tests completed!"

lint: ## Run linters
	@echo "🔍 Running linters..."
	@golangci-lint run ./...
	@echo "✅ Linting completed!"

##@ Local Development
run-local: ## Start all services locally with Docker Compose
	@echo "🚀 Starting DataFlow Platform locally..."
	@docker-compose up -d
	@echo "✅ Services started! Check status with 'make status'"

stop-local: ## Stop all local services
	@echo "🛑 Stopping DataFlow Platform..."
	@docker-compose down
	@echo "✅ Services stopped!"

restart-local: stop-local run-local ## Restart all local services

status: ## Show status of all services
	@echo "📊 DataFlow Platform Status:"
	@echo "============================"
	@docker-compose ps

logs: ## Show logs from all services
	@docker-compose logs -f

logs-gateway: ## Show logs from gateway service
	@docker-compose logs -f gateway

logs-app: ## Show logs from dataflow-app service
	@docker-compose logs -f dataflow-app

##@ Database
db-migrate: ## Run database migrations
	@echo "🗄️  Running database migrations..."
	@docker-compose exec postgres psql -U dataflow -d dataflow -f /docker-entrypoint-initdb.d/migrations.sql
	@echo "✅ Migrations completed!"

db-reset: ## Reset database (WARNING: This will delete all data)
	@echo "⚠️  Resetting database..."
	@docker-compose stop postgres
	@docker-compose rm -f postgres
	@docker volume rm dataflow-platform_postgres-data
	@docker-compose up -d postgres
	@echo "✅ Database reset completed!"

##@ Monitoring
monitoring: ## Start monitoring stack (Prometheus + Grafana)
	@echo "📊 Starting monitoring stack..."
	@docker-compose up -d prometheus grafana
	@echo "✅ Monitoring started!"
	@echo "📊 Prometheus: http://localhost:9090"
	@echo "📈 Grafana: http://localhost:3000 (admin/admin123)"

##@ Maintenance
clean: ## Clean up Docker resources
	@echo "🧹 Cleaning up..."
	@docker-compose down -v --remove-orphans
	@docker system prune -f
	@docker volume prune -f
	@echo "✅ Cleanup completed!"

clean-all: ## Clean everything including images
	@echo "🧹 Deep cleaning..."
	@docker-compose down -v --remove-orphans --rmi all
	@docker system prune -af
	@docker volume prune -f
	@echo "✅ Deep cleanup completed!"

rebrand: ## Run rebranding script to update all references
	@echo "🌊 Running DataFlow Platform rebranding..."
	@chmod +x rebrand.sh
	@./rebrand.sh
	@echo "✅ Rebranding completed!"

##@ Deployment
push: build ## Push Docker images to registry
	@echo "📤 Pushing images to registry..."
	@for service in $(SERVICES); do \
		docker push $(DOCKER_REGISTRY)/$$service:$(VERSION); \
	done
	@echo "✅ Images pushed!"

deploy-k8s: ## Deploy to Kubernetes
	@echo "☸️  Deploying to Kubernetes..."
	@kubectl apply -f k8s/
	@echo "✅ Deployed to Kubernetes!"

##@ Utilities
format: ## Format Go code
	@echo "🎨 Formatting code..."
	@go fmt ./...
	@goimports -w .
	@echo "✅ Code formatted!"

deps: ## Download and tidy dependencies
	@echo "📦 Managing dependencies..."
	@go work sync
	@go mod tidy
	@echo "✅ Dependencies updated!"

security-scan: ## Run security scan
	@echo "🔒 Running security scan..."
	@gosec ./...
	@echo "✅ Security scan completed!"

##@ API Testing
test-api: ## Test API endpoints
	@echo "🌐 Testing API endpoints..."
	@curl -f http://localhost:8080/health || echo "❌ Gateway health check failed"
	@curl -f http://localhost:3042/health || echo "❌ DataFlow App health check failed"
	@curl -f http://localhost:3045/health || echo "❌ Config Manager health check failed"
	@curl -f http://localhost:3046/health || echo "❌ Admin health check failed"
	@echo "✅ API tests completed!"

load-test: ## Run load tests
	@echo "⚡ Running load tests..."
	@docker run --rm --network dataflow-network \
		-v $(PWD)/tests/load:/tests \
		grafana/k6:latest run /tests/load-test.js
	@echo "✅ Load tests completed!"

##@ Documentation
docs: ## Generate documentation
	@echo "📚 Generating documentation..."
	@godoc -http=:6060 &
	@echo "✅ Documentation server started at http://localhost:6060"

docs-api: ## Generate API documentation
	@echo "📚 Generating API documentation..."
	@swag init -g gateway/main.go -o docs/api
	@echo "✅ API documentation generated!"

##@ Information
version: ## Show version information
	@echo "🌊 DataFlow Platform"
	@echo "Version: $(VERSION)"
	@echo "Build Timestamp: $(BUILD_TIMESTAMP)"
	@echo "Docker Registry: $(DOCKER_REGISTRY)"

env: ## Show environment variables
	@echo "🔧 Environment Configuration:"
	@echo "============================="
	@env | grep -E "^(DATAFLOW|GATEWAY|KAFKA|POSTGRES|REDIS)" | sort