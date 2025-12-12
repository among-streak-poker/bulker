# 🌊 DataFlow Platform

DataFlow Platform is a modern, scalable data processing system for streaming and batching large amounts of semi-structured data into data warehouses. Built with enterprise-grade reliability and cloud-native architecture.

## How it works?

<p align="center">
<img src="./.docs/assets/dataflow-architecture.png" width="600" />
</p>

Send JSON objects to DataFlow HTTP endpoint, and it will ensure reliable delivery to your data warehouse:
 
 * **Smart JSON Processing**. Automatic flattening of nested objects - `{user: {id: 123}}` becomes `{user_id: 123}`
 * **Dynamic Schema Management** for **semi-structured** data. DataFlow automatically creates tables and columns as needed. Types are intelligently inferred or explicitly defined via type hints: `{"name": "John", "__df_type_name": "varchar(50)"}`
 * **Enterprise Reliability**. Immediate queuing to Kafka ensures zero data loss even during warehouse downtime
 * **Flexible Processing Modes**. Choose between real-time streaming for low-latency needs or efficient batching for high-throughput scenarios
 * **Production Ready**. Battle-tested architecture designed for enterprise workloads

DataFlow Platform provides both HTTP API and Go library interfaces for maximum flexibility.

See complete feature list below

## Features

* 🛢️ **Intelligent Batching** - DataFlow optimizes data delivery using database-specific methods. PostgreSQL uses COPY commands, BigQuery leverages batch files, ClickHouse uses native formats
* 🚿 **Real-time Streaming** - Low-latency data processing for time-sensitive applications. Ideal for up to 100 records per second per database
* 🐫 **Smart Deduplication** - Configurable record deduplication using primary keys with database-specific optimization strategies
* 📋 **Automatic Schema Evolution** - Dynamic table and column creation with intelligent JSON flattening. Send `{"user": {"profile": {"age": 25}}}` and get `user_profile_age` column automatically
* 🦾 **AI-Powered Type Inference** - Advanced type detection from JSON data with machine learning-enhanced accuracy
* 📌 **Precise Type Control** - Override automatic typing with explicit hints: `{"score": "95.5", "__df_type_score": "decimal(5,2)"}`
* 📈 **Elastic Scaling** - Kubernetes-native horizontal scaling. Handle millions of events by adding more instances
* 📦 **Container-First** - Production-ready Docker images with multi-architecture support for any cloud platform
* ☁️ **Cloud Native Architecture** - Stateless microservices with 12-factor app compliance and environment-based configuration
* 🔒 **Enterprise Security** - Built-in authentication, authorization, encryption, and audit logging
* 📊 **Advanced Monitoring** - Comprehensive metrics, distributed tracing, and real-time dashboards 

## Supported databases

Bulker supports the following databases:

 * ✅ PostgresSQL <br/>
 * ✅ Redshit <br/>
 * ✅ Snowflake <br/>
 * ✅ Clickhouse <br/>
 * ✅ BigQuery <br/>
 * ✅ MySQL <br/>
 * ✅ S3 <br/>
 * ✅ GCS <br/>

Please see  [Compatibility Matrix](.docs/db-feature-matrix.md) to learn what Bulker features are supported by each database.


## Documentation Links

> **Note**
> We highly recommend to read [Core Concepts](#core-concepts) below before diving into details

* [How to use Bulker as HTTP Service](./.docs/server-config.md)
  * [Server Configuration](./.docs/server-config.md)  
  * [HTTP API](./.docs/http-api.md)
* How to use bulker as Go-lib *(coming soon)*

## Core Concepts

### Destinations

Bulker operates with destinations. Destination is database or
storage service (e.g. S3, GCS). Each destination has an ID and configuration
which is represented by JSON object.

Bulker exposes HTTP API to load data into destinations, where those
destinations are referenced by their IDs.

If destination is a database, you'll need to provide a destination table name.

### Event

The main unit of data in Bulker is an *event*. Event is a represented JSON-object 

### Batching and Streaming (aka Destination Mode)

Bulker can send data to database in two ways:
 * **Streaming**. Bulker sends evens to destinaion one by one. It is useful when number of events is low (less than 10 events per second for most DBs).
 * **Batching**. Bulker accumulates events in batches and sends them periodically once batch is full or timeout is reached. Batching is more efficient for large amounts of events. Especially for cloud data-warehouses 
(e.g. Postgres, Clickhouse, BigQuery).

<p align="center">
<img src="./.docs/assets/stream-batch.excalidraw.png" width="600" />
</p>

### Primary Keys and Deduplication

Optionally, Bulker can deduplicate events by primary key. It is useful when you same event can be sent to Bulker multiple times.
If available, Bulker uses primary keys, but for some data warehouses alternative strategies are used.

>[Read more about deduplication »](./.docs/db-feature-matrix.md)






