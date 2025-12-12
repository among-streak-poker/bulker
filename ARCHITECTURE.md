# 🏗️ DataFlow Platform Architecture

## Overview

DataFlow Platform is a modern, cloud-native data processing system built on microservices architecture. It provides reliable streaming and batch processing of semi-structured data with automatic schema evolution.

## 🎯 Core Principles

- **Cloud Native**: Kubernetes-first design with 12-factor app compliance
- **Microservices**: Loosely coupled services with clear boundaries
- **Event-Driven**: Kafka-based messaging for reliability and scalability
- **Schema Evolution**: Automatic table and column creation
- **Horizontal Scaling**: Stateless services that scale independently

## 🏛️ System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        DataFlow Platform                        │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌─────────────┐    ┌─────────────┐    ┌─────────────┐         │
│  │   Gateway   │    │Config Mgr   │    │   Admin     │         │
│  │   :8080     │    │   :3045     │    │   :3046     │         │
│  └─────────────┘    └─────────────┘    └─────────────┘         │
│         │                   │                   │              │
│         └───────────────────┼───────────────────┘              │
│                             │                                  │
│  ┌─────────────────────────────────────────────────────────────┤
│  │                    Apache Kafka                             │
│  │                 Message Streaming                           │
│  └─────────────────────────────────────────────────────────────┤
│                             │                                  │
│  ┌─────────────┐    ┌─────────────┐    ┌─────────────┐         │
│  │DataFlow App │    │Reprocessing │    │Sync Services│         │
│  │   :3042     │    │   Worker    │    │             │         │
│  └─────────────┘    └─────────────┘    └─────────────┘         │
│         │                   │                   │              │
│         └───────────────────┼───────────────────┘              │
│                             │                                  │
│  ┌─────────────────────────────────────────────────────────────┤
│  │                   PostgreSQL                                │
│  │              Configuration & State                          │
│  └─────────────────────────────────────────────────────────────┤
│                             │                                  │
│  ┌─────────────────────────────────────────────────────────────┤
│  │                Target Databases                             │
│  │        PostgreSQL │ MySQL │ ClickHouse │ BigQuery          │
│  └─────────────────────────────────────────────────────────────┘
└─────────────────────────────────────────────────────────────────┘
```

## 🔧 Core Services

### 1. Gateway Service (`gateway/`)
**Port**: 8080  
**Purpose**: HTTP API for data ingestion

**Responsibilities**:
- Accept HTTP requests with JSON payloads
- Validate and authenticate requests
- Route data to appropriate Kafka topics
- Provide health checks and metrics

**Key Features**:
- Multiple ingestion endpoints (batch, streaming, pixel tracking)
- Request validation and sanitization
- Rate limiting and authentication
- Prometheus metrics export

### 2. DataFlow App (`dataflow-app/`)
**Port**: 3042  
**Purpose**: Core data processing engine

**Responsibilities**:
- Consume messages from Kafka topics
- Process and transform data
- Manage schema evolution
- Write data to target databases

**Key Features**:
- Batch and streaming processing modes
- Automatic schema detection and evolution
- Database-specific optimizations (COPY, bulk inserts)
- Retry logic and error handling

### 3. Config Manager (`config-manager/`)
**Port**: 3045  
**Purpose**: Configuration management service

**Responsibilities**:
- Manage destination configurations
- Store stream definitions
- Handle API token management
- Provide configuration API

**Key Features**:
- RESTful configuration API
- Configuration validation
- Hot configuration reloading
- Audit logging

### 4. Admin Service (`admin/`)
**Port**: 3046  
**Purpose**: Administrative interface and operations

**Responsibilities**:
- System monitoring and health checks
- Data reprocessing management
- User management
- System statistics

**Key Features**:
- Web-based admin interface
- Reprocessing job management
- System health monitoring
- User and permission management

### 5. Sync Services
**Purpose**: External data source synchronization

**Components**:
- **Sync Controller**: Manages sync jobs and scheduling
- **Sync Sidecar**: Executes data extraction from sources
- **Ingress Manager**: Manages dynamic ingress configuration

## 📊 Data Flow

### Ingestion Flow
```
HTTP Request → Gateway → Kafka Topic → DataFlow App → Target Database
```

1. **HTTP Request**: Client sends JSON data to Gateway
2. **Validation**: Gateway validates and authenticates request
3. **Kafka**: Data is published to appropriate Kafka topic
4. **Processing**: DataFlow App consumes and processes data
5. **Schema Evolution**: Automatic table/column creation if needed
6. **Storage**: Data is written to target database

### Configuration Flow
```
Admin/API → Config Manager → PostgreSQL → Service Reload
```

1. **Configuration Change**: Admin updates configuration via API
2. **Validation**: Config Manager validates the changes
3. **Storage**: Configuration stored in PostgreSQL
4. **Notification**: Services are notified of configuration changes
5. **Reload**: Services reload their configuration

## 🗄️ Data Storage

### Configuration Database (PostgreSQL)
- **Destinations**: Database connection configurations
- **Streams**: Data stream definitions and mappings
- **API Tokens**: Authentication and authorization
- **Audit Logs**: System activity tracking

### Message Queue (Apache Kafka)
- **Event Topics**: Raw incoming data
- **Processing Topics**: Intermediate processing stages
- **Dead Letter Topics**: Failed message handling
- **Monitoring Topics**: System metrics and health

### Target Databases
- **PostgreSQL**: COPY command for bulk inserts
- **MySQL**: Batch INSERT statements
- **ClickHouse**: Native format bulk loading
- **BigQuery**: Batch file uploads
- **Others**: Extensible adapter system

## 🔄 Processing Modes

### Streaming Mode
- **Latency**: < 1 second
- **Throughput**: Up to 10,000 events/second per instance
- **Use Case**: Real-time analytics, monitoring

### Batch Mode
- **Latency**: 30 seconds - 5 minutes
- **Throughput**: Up to 100,000 events/second per instance
- **Use Case**: ETL pipelines, data warehousing

### Hybrid Mode
- **Smart Routing**: Automatic mode selection based on volume
- **Adaptive Batching**: Dynamic batch size adjustment
- **Use Case**: Mixed workloads

## 🔧 Schema Evolution

### Automatic Schema Detection
```go
// Example: Incoming JSON
{
  "user": {
    "id": 123,
    "profile": {
      "name": "John Doe",
      "age": 30
    }
  },
  "event": "signup"
}

// Resulting table schema
CREATE TABLE events (
  user_id INTEGER,
  user_profile_name VARCHAR(255),
  user_profile_age INTEGER,
  event VARCHAR(255),
  _timestamp TIMESTAMP DEFAULT NOW()
);
```

### Type Inference Rules
- **Numbers**: INTEGER → BIGINT → DECIMAL → DOUBLE
- **Strings**: VARCHAR(255) → TEXT
- **Booleans**: BOOLEAN
- **Arrays**: JSON/JSONB
- **Objects**: Flattened to columns

### Schema Migration
- **Additive Changes**: New columns added automatically
- **Type Widening**: Automatic type promotion (INT → BIGINT)
- **Backward Compatibility**: Existing data preserved

## 🚀 Scaling Strategy

### Horizontal Scaling
```yaml
# Gateway scaling for API throughput
replicas: 5
resources:
  requests: { cpu: 250m, memory: 256Mi }
  limits: { cpu: 500m, memory: 512Mi }

# DataFlow App scaling for processing power
replicas: 10
resources:
  requests: { cpu: 500m, memory: 512Mi }
  limits: { cpu: 1000m, memory: 2Gi }
```

### Vertical Scaling
- **CPU**: Increase for compute-intensive transformations
- **Memory**: Increase for large batch processing
- **Storage**: Increase for local caching and buffering

### Auto Scaling
- **HPA**: Based on CPU, memory, and custom metrics
- **VPA**: Automatic resource recommendation
- **Cluster Autoscaler**: Node-level scaling

## 🔒 Security Architecture

### Authentication & Authorization
- **API Tokens**: Bearer token authentication
- **RBAC**: Role-based access control
- **Service Mesh**: mTLS between services

### Data Security
- **Encryption in Transit**: TLS 1.3 for all communications
- **Encryption at Rest**: Database-level encryption
- **Data Masking**: PII detection and masking

### Network Security
- **Network Policies**: Kubernetes network isolation
- **Ingress Control**: WAF and rate limiting
- **VPC**: Private networking for databases

## 📈 Monitoring & Observability

### Metrics (Prometheus)
- **System Metrics**: CPU, memory, disk, network
- **Application Metrics**: Request rate, latency, errors
- **Business Metrics**: Events processed, schema changes

### Logging (Structured)
- **JSON Format**: Structured logging for parsing
- **Log Levels**: DEBUG, INFO, WARN, ERROR
- **Correlation IDs**: Request tracing across services

### Tracing (OpenTelemetry)
- **Distributed Tracing**: End-to-end request tracking
- **Performance Profiling**: Bottleneck identification
- **Error Tracking**: Exception monitoring

### Dashboards (Grafana)
- **System Overview**: High-level system health
- **Service Details**: Per-service metrics and logs
- **Business Intelligence**: Data processing insights

## 🔧 Configuration Management

### Environment Variables
```bash
# Service Configuration
DATAFLOW_LOG_LEVEL=info
DATAFLOW_HTTP_PORT=8080

# Database Configuration
DATAFLOW_DATABASE_URL=postgresql://...

# Kafka Configuration
DATAFLOW_KAFKA_BOOTSTRAP_SERVERS=kafka:9092
DATAFLOW_KAFKA_TOPIC_PREFIX=dataflow

# Processing Configuration
DATAFLOW_BATCH_SIZE=1000
DATAFLOW_BATCH_TIMEOUT=30s
```

### Configuration Hierarchy
1. **Default Values**: Built-in defaults
2. **Configuration Files**: YAML/JSON configuration
3. **Environment Variables**: Runtime overrides
4. **Command Line Arguments**: Explicit overrides

## 🔄 Deployment Patterns

### Blue-Green Deployment
- **Zero Downtime**: Seamless service updates
- **Rollback**: Instant rollback capability
- **Testing**: Production-like testing environment

### Canary Deployment
- **Gradual Rollout**: Percentage-based traffic routing
- **Risk Mitigation**: Limited blast radius
- **Monitoring**: Real-time health monitoring

### Rolling Updates
- **Kubernetes Native**: Built-in rolling update support
- **Health Checks**: Readiness and liveness probes
- **Resource Management**: Controlled resource usage

## 🎯 Performance Characteristics

### Throughput
- **Gateway**: 50,000 requests/second (with 5 replicas)
- **DataFlow App**: 500,000 events/second (with 10 replicas)
- **Database Writes**: 100,000 inserts/second (PostgreSQL)

### Latency
- **API Response**: < 10ms (p95)
- **End-to-End**: < 100ms (streaming mode)
- **Batch Processing**: < 5 minutes (batch mode)

### Resource Usage
- **Memory**: 256MB - 2GB per service instance
- **CPU**: 0.25 - 1.0 cores per service instance
- **Storage**: Minimal (stateless services)

## 🔮 Future Enhancements

### Planned Features
- **Machine Learning**: Automatic anomaly detection
- **Data Quality**: Built-in data validation rules
- **Multi-Cloud**: Support for multiple cloud providers
- **GraphQL API**: Alternative API interface

### Extensibility Points
- **Custom Processors**: Plugin system for data transformations
- **Custom Destinations**: New database adapter framework
- **Custom Authentication**: Pluggable auth providers
- **Custom Metrics**: User-defined business metrics

---

This architecture provides a solid foundation for building scalable, reliable data processing systems while maintaining flexibility for customization and extension.