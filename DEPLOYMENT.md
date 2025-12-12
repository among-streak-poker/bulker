# 🚀 DataFlow Platform Deployment Guide

This guide covers different deployment scenarios for DataFlow Platform, from local development to production Kubernetes clusters.

## 📋 Prerequisites

### Required Software
- **Docker** 20.10+ and Docker Compose 2.0+
- **Go** 1.21+ (for local development)
- **kubectl** (for Kubernetes deployment)
- **Helm** 3.0+ (optional, for Kubernetes deployment)

### Required Infrastructure
- **Apache Kafka** cluster
- **PostgreSQL** 12+ database
- **Redis** 6+ (optional, for caching)

## 🏠 Local Development

### Quick Start

1. **Clone and setup the project:**
```bash
git clone <your-repo-url>
cd dataflow-platform
make deps
```

2. **Start infrastructure services:**
```bash
docker-compose up -d kafka postgres redis
```

3. **Build and start DataFlow services:**
```bash
make build
make run-local
```

4. **Verify deployment:**
```bash
make status
make test-api
```

### Development Workflow

```bash
# Start all services
make run-local

# View logs
make logs

# Run tests
make test

# Stop services
make stop-local

# Clean up
make clean
```

### Environment Variables

Create a `.env` file for local development:

```bash
# DataFlow Configuration
DATAFLOW_LOG_LEVEL=debug
DATAFLOW_INSTANCE_ID=dev-instance

# Kafka Configuration
DATAFLOW_KAFKA_BOOTSTRAP_SERVERS=localhost:9092
DATAFLOW_KAFKA_TOPIC_PREFIX=dataflow-dev

# Database Configuration
DATAFLOW_DATABASE_URL=postgresql://dataflow:dataflow123@localhost:5432/dataflow

# Redis Configuration
DATAFLOW_REDIS_URL=redis://localhost:6379

# API Configuration
GATEWAY_AUTH_TOKENS=dev-token-123,admin-token-456
GATEWAY_HTTP_PORT=8080
```

## 🐳 Docker Deployment

### Single-Node Docker Compose

For small production deployments or staging environments:

```bash
# Production docker-compose
docker-compose -f docker-compose.prod.yml up -d

# With custom configuration
DATAFLOW_VERSION=v1.0.0 docker-compose -f docker-compose.prod.yml up -d
```

### Multi-Node Docker Swarm

```bash
# Initialize swarm
docker swarm init

# Deploy stack
docker stack deploy -c docker-compose.swarm.yml dataflow

# Scale services
docker service scale dataflow_gateway=3
docker service scale dataflow_dataflow-app=5
```

## ☸️ Kubernetes Deployment

### Prerequisites

1. **Kubernetes cluster** (1.20+)
2. **Ingress controller** (nginx, traefik, etc.)
3. **Storage class** for persistent volumes
4. **Kafka operator** (Strimzi recommended)

### Namespace Setup

```bash
kubectl create namespace dataflow-platform
kubectl config set-context --current --namespace=dataflow-platform
```

### Using Helm (Recommended)

```bash
# Add DataFlow Helm repository
helm repo add dataflow-platform https://charts.dataflow-platform.com
helm repo update

# Install with default values
helm install dataflow dataflow-platform/dataflow-platform

# Install with custom values
helm install dataflow dataflow-platform/dataflow-platform -f values.prod.yaml
```

### Using Raw Manifests

```bash
# Apply all manifests
kubectl apply -f k8s/

# Or step by step
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secrets.yaml
kubectl apply -f k8s/deployments/
kubectl apply -f k8s/services/
kubectl apply -f k8s/ingress.yaml
```

### Configuration

Create `values.yaml` for Helm deployment:

```yaml
# DataFlow Platform Configuration
global:
  imageRegistry: "your-registry.com"
  imageTag: "v1.0.0"
  
gateway:
  replicaCount: 3
  resources:
    requests:
      memory: "256Mi"
      cpu: "250m"
    limits:
      memory: "512Mi"
      cpu: "500m"
  
dataflowApp:
  replicaCount: 5
  resources:
    requests:
      memory: "512Mi"
      cpu: "500m"
    limits:
      memory: "1Gi"
      cpu: "1000m"

kafka:
  bootstrapServers: "kafka-cluster-kafka-bootstrap:9092"
  topicPrefix: "dataflow-prod"

postgresql:
  host: "postgres-cluster-rw"
  database: "dataflow"
  username: "dataflow"
  # Password should be in secret

redis:
  host: "redis-cluster"
  port: 6379

ingress:
  enabled: true
  className: "nginx"
  hosts:
    - host: api.dataflow-platform.com
      paths:
        - path: /
          pathType: Prefix
          service: gateway
  tls:
    - secretName: dataflow-tls
      hosts:
        - api.dataflow-platform.com
```

## 🔧 Configuration Management

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `DATAFLOW_LOG_LEVEL` | Logging level | `info` |
| `DATAFLOW_HTTP_PORT` | HTTP server port | `8080` |
| `DATAFLOW_KAFKA_BOOTSTRAP_SERVERS` | Kafka brokers | Required |
| `DATAFLOW_DATABASE_URL` | PostgreSQL connection | Required |
| `DATAFLOW_REDIS_URL` | Redis connection | Optional |
| `DATAFLOW_AUTH_TOKENS` | API authentication tokens | Required |

### Secrets Management

#### Kubernetes Secrets

```bash
# Create database secret
kubectl create secret generic dataflow-db-secret \
  --from-literal=username=dataflow \
  --from-literal=password=your-secure-password

# Create API tokens secret
kubectl create secret generic dataflow-api-secret \
  --from-literal=tokens=token1,token2,token3
```

#### Docker Secrets

```bash
# Create secrets
echo "your-db-password" | docker secret create dataflow_db_password -
echo "token1,token2" | docker secret create dataflow_api_tokens -
```

## 📊 Monitoring Setup

### Prometheus & Grafana

```bash
# Deploy monitoring stack
kubectl apply -f monitoring/k8s/

# Or with Helm
helm install monitoring prometheus-community/kube-prometheus-stack \
  -f monitoring/prometheus-values.yaml
```

### Custom Dashboards

Import the provided Grafana dashboards:
- `monitoring/grafana/dashboards/dataflow-overview.json`
- `monitoring/grafana/dashboards/dataflow-performance.json`
- `monitoring/grafana/dashboards/dataflow-errors.json`

## 🔒 Security Considerations

### Network Security

1. **Use TLS/SSL** for all external communications
2. **Network policies** to restrict pod-to-pod communication
3. **Private subnets** for database and Kafka
4. **VPN/Bastion** for administrative access

### Authentication & Authorization

1. **Strong API tokens** with proper rotation
2. **RBAC** for Kubernetes access
3. **Service accounts** with minimal permissions
4. **Audit logging** enabled

### Data Security

1. **Encryption at rest** for databases
2. **Encryption in transit** for all communications
3. **Secrets management** using Kubernetes secrets or external systems
4. **Regular security updates** for all components

## 🚨 Troubleshooting

### Common Issues

#### Services Not Starting

```bash
# Check logs
kubectl logs -f deployment/dataflow-gateway
kubectl logs -f deployment/dataflow-app

# Check events
kubectl get events --sort-by=.metadata.creationTimestamp
```

#### Database Connection Issues

```bash
# Test database connectivity
kubectl run -it --rm debug --image=postgres:15 --restart=Never -- \
  psql -h postgres-service -U dataflow -d dataflow
```

#### Kafka Connection Issues

```bash
# Test Kafka connectivity
kubectl run -it --rm debug --image=confluentinc/cp-kafka:latest --restart=Never -- \
  kafka-topics --bootstrap-server kafka:9092 --list
```

### Performance Tuning

#### Gateway Service

```yaml
resources:
  requests:
    memory: "256Mi"
    cpu: "250m"
  limits:
    memory: "512Mi"
    cpu: "500m"

env:
  - name: GATEWAY_WORKER_POOL_SIZE
    value: "100"
  - name: GATEWAY_MAX_REQUEST_SIZE
    value: "10MB"
```

#### DataFlow App

```yaml
resources:
  requests:
    memory: "512Mi"
    cpu: "500m"
  limits:
    memory: "2Gi"
    cpu: "1000m"

env:
  - name: DATAFLOW_BATCH_SIZE
    value: "1000"
  - name: DATAFLOW_WORKER_CONCURRENCY
    value: "10"
  - name: DATAFLOW_BATCH_TIMEOUT
    value: "30s"
```

## 📈 Scaling Guidelines

### Horizontal Scaling

```bash
# Scale gateway for more API throughput
kubectl scale deployment dataflow-gateway --replicas=5

# Scale workers for more processing power
kubectl scale deployment dataflow-app --replicas=10
```

### Vertical Scaling

```bash
# Increase resources
kubectl patch deployment dataflow-app -p '{"spec":{"template":{"spec":{"containers":[{"name":"dataflow-app","resources":{"limits":{"memory":"4Gi","cpu":"2000m"}}}]}}}}'
```

### Auto Scaling

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: dataflow-gateway-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: dataflow-gateway
  minReplicas: 3
  maxReplicas: 20
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
  - type: Resource
    resource:
      name: memory
      target:
        type: Utilization
        averageUtilization: 80
```

## 🔄 Backup & Recovery

### Database Backup

```bash
# Automated backup script
kubectl create cronjob dataflow-backup \
  --image=postgres:15 \
  --schedule="0 2 * * *" \
  -- pg_dump -h postgres-service -U dataflow dataflow > /backup/dataflow-$(date +%Y%m%d).sql
```

### Configuration Backup

```bash
# Backup all configurations
kubectl get configmaps,secrets -o yaml > dataflow-config-backup.yaml
```

## 📞 Support

- **Documentation**: [docs.dataflow-platform.com](https://docs.dataflow-platform.com)
- **Issues**: [GitHub Issues](https://github.com/your-org/dataflow-platform/issues)
- **Community**: [Discord/Slack Channel]
- **Enterprise Support**: support@dataflow-platform.com