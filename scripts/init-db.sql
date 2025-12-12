-- DataFlow Platform Database Initialization
-- This script sets up the initial database schema for DataFlow Platform

-- Create extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_stat_statements";

-- Create schemas
CREATE SCHEMA IF NOT EXISTS dataflow;
CREATE SCHEMA IF NOT EXISTS config;
CREATE SCHEMA IF NOT EXISTS monitoring;

-- Set default schema
SET search_path TO dataflow, config, monitoring, public;

-- ============================================================================
-- CONFIGURATION TABLES
-- ============================================================================

-- Destinations configuration
CREATE TABLE IF NOT EXISTS config.destinations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL UNIQUE,
    type VARCHAR(100) NOT NULL, -- postgres, mysql, clickhouse, bigquery, etc.
    config JSONB NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    is_active BOOLEAN DEFAULT true
);

-- Streams configuration
CREATE TABLE IF NOT EXISTS config.streams (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    destination_id UUID NOT NULL REFERENCES config.destinations(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    table_name VARCHAR(255) NOT NULL,
    mode VARCHAR(50) NOT NULL DEFAULT 'batch', -- stream, batch, replace_partition, replace_table
    config JSONB NOT NULL DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    is_active BOOLEAN DEFAULT true,
    UNIQUE(destination_id, name)
);

-- API tokens
CREATE TABLE IF NOT EXISTS config.api_tokens (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    token_hash VARCHAR(255) NOT NULL UNIQUE,
    permissions JSONB NOT NULL DEFAULT '[]',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    expires_at TIMESTAMP WITH TIME ZONE,
    is_active BOOLEAN DEFAULT true
);

-- ============================================================================
-- OPERATIONAL TABLES
-- ============================================================================

-- Event processing log
CREATE TABLE IF NOT EXISTS dataflow.events_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    stream_id UUID REFERENCES config.streams(id),
    event_id VARCHAR(255),
    status VARCHAR(50) NOT NULL, -- received, processing, completed, failed
    payload JSONB,
    error_message TEXT,
    processing_time_ms INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Batch processing status
CREATE TABLE IF NOT EXISTS dataflow.batch_status (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    stream_id UUID NOT NULL REFERENCES config.streams(id),
    batch_id VARCHAR(255) NOT NULL,
    status VARCHAR(50) NOT NULL, -- pending, processing, completed, failed
    events_count INTEGER DEFAULT 0,
    processed_count INTEGER DEFAULT 0,
    failed_count INTEGER DEFAULT 0,
    started_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    error_message TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Schema evolution tracking
CREATE TABLE IF NOT EXISTS dataflow.schema_changes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    stream_id UUID NOT NULL REFERENCES config.streams(id),
    table_name VARCHAR(255) NOT NULL,
    column_name VARCHAR(255) NOT NULL,
    column_type VARCHAR(100) NOT NULL,
    action VARCHAR(50) NOT NULL, -- add_column, modify_column, add_table
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- MONITORING TABLES
-- ============================================================================

-- System metrics
CREATE TABLE IF NOT EXISTS monitoring.metrics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    service_name VARCHAR(100) NOT NULL,
    metric_name VARCHAR(255) NOT NULL,
    metric_value DOUBLE PRECISION NOT NULL,
    labels JSONB DEFAULT '{}',
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Health checks
CREATE TABLE IF NOT EXISTS monitoring.health_checks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    service_name VARCHAR(100) NOT NULL,
    check_name VARCHAR(255) NOT NULL,
    status VARCHAR(50) NOT NULL, -- healthy, unhealthy, unknown
    message TEXT,
    response_time_ms INTEGER,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Audit log
CREATE TABLE IF NOT EXISTS monitoring.audit_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id VARCHAR(255),
    action VARCHAR(255) NOT NULL,
    resource_type VARCHAR(100),
    resource_id VARCHAR(255),
    details JSONB DEFAULT '{}',
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- SYNC CONTROLLER TABLES (from original Bulker)
-- ============================================================================

-- Source specifications
CREATE TABLE IF NOT EXISTS dataflow.source_spec (
    connector_type VARCHAR(100) NOT NULL DEFAULT 'airbyte',
    package VARCHAR(255) NOT NULL,
    version VARCHAR(100) NOT NULL,
    spec JSONB NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    PRIMARY KEY (connector_type, package, version)
);

-- Source connection checks
CREATE TABLE IF NOT EXISTS dataflow.source_check (
    storage_key VARCHAR(255) PRIMARY KEY,
    connector_type VARCHAR(100) NOT NULL DEFAULT 'airbyte',
    package VARCHAR(255) NOT NULL,
    version VARCHAR(100) NOT NULL,
    config JSONB NOT NULL,
    check_result JSONB NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Source catalogs
CREATE TABLE IF NOT EXISTS dataflow.source_catalog (
    storage_key VARCHAR(255) PRIMARY KEY,
    connector_type VARCHAR(100) NOT NULL DEFAULT 'airbyte',
    package VARCHAR(255) NOT NULL,
    version VARCHAR(100) NOT NULL,
    config JSONB NOT NULL,
    catalog JSONB NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Source tasks
CREATE TABLE IF NOT EXISTS dataflow.source_task (
    task_id VARCHAR(255) PRIMARY KEY,
    sync_id VARCHAR(255) NOT NULL,
    connector_type VARCHAR(100) NOT NULL DEFAULT 'airbyte',
    package VARCHAR(255) NOT NULL,
    version VARCHAR(100) NOT NULL,
    config JSONB NOT NULL,
    catalog JSONB NOT NULL,
    state JSONB,
    destination_config JSONB NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'pending',
    started_at TIMESTAMP WITH TIME ZONE,
    finished_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Source states
CREATE TABLE IF NOT EXISTS dataflow.source_state (
    task_id VARCHAR(255) NOT NULL,
    state JSONB NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    PRIMARY KEY (task_id)
);

-- Task logs
CREATE TABLE IF NOT EXISTS dataflow.task_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    task_id VARCHAR(255) NOT NULL,
    level VARCHAR(20) NOT NULL,
    message TEXT NOT NULL,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- INDEXES
-- ============================================================================

-- Performance indexes
CREATE INDEX IF NOT EXISTS idx_events_log_stream_id ON dataflow.events_log(stream_id);
CREATE INDEX IF NOT EXISTS idx_events_log_status ON dataflow.events_log(status);
CREATE INDEX IF NOT EXISTS idx_events_log_created_at ON dataflow.events_log(created_at);

CREATE INDEX IF NOT EXISTS idx_batch_status_stream_id ON dataflow.batch_status(stream_id);
CREATE INDEX IF NOT EXISTS idx_batch_status_status ON dataflow.batch_status(status);
CREATE INDEX IF NOT EXISTS idx_batch_status_created_at ON dataflow.batch_status(created_at);

CREATE INDEX IF NOT EXISTS idx_metrics_service_name ON monitoring.metrics(service_name);
CREATE INDEX IF NOT EXISTS idx_metrics_timestamp ON monitoring.metrics(timestamp);

CREATE INDEX IF NOT EXISTS idx_health_checks_service_name ON monitoring.health_checks(service_name);
CREATE INDEX IF NOT EXISTS idx_health_checks_timestamp ON monitoring.health_checks(timestamp);

CREATE INDEX IF NOT EXISTS idx_audit_log_action ON monitoring.audit_log(action);
CREATE INDEX IF NOT EXISTS idx_audit_log_created_at ON monitoring.audit_log(created_at);

CREATE INDEX IF NOT EXISTS idx_source_task_sync_id ON dataflow.source_task(sync_id);
CREATE INDEX IF NOT EXISTS idx_source_task_status ON dataflow.source_task(status);
CREATE INDEX IF NOT EXISTS idx_task_log_task_id ON dataflow.task_log(task_id);

-- ============================================================================
-- FUNCTIONS AND TRIGGERS
-- ============================================================================

-- Update timestamp function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for updated_at
CREATE TRIGGER update_destinations_updated_at BEFORE UPDATE ON config.destinations FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_streams_updated_at BEFORE UPDATE ON config.streams FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_events_log_updated_at BEFORE UPDATE ON dataflow.events_log FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_source_task_updated_at BEFORE UPDATE ON dataflow.source_task FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- INITIAL DATA
-- ============================================================================

-- Insert default API token for development
INSERT INTO config.api_tokens (name, token_hash, permissions) 
VALUES (
    'Development Token',
    'dev-token-123',
    '["read", "write", "admin"]'::jsonb
) ON CONFLICT (token_hash) DO NOTHING;

-- Insert sample destination for testing
INSERT INTO config.destinations (name, type, config) 
VALUES (
    'Local PostgreSQL',
    'postgres',
    '{
        "host": "localhost",
        "port": 5432,
        "database": "dataflow_warehouse",
        "username": "dataflow",
        "password": "dataflow123",
        "schema": "public"
    }'::jsonb
) ON CONFLICT (name) DO NOTHING;

-- ============================================================================
-- VIEWS
-- ============================================================================

-- Active streams view
CREATE OR REPLACE VIEW config.active_streams AS
SELECT 
    s.id,
    s.name,
    s.table_name,
    s.mode,
    d.name as destination_name,
    d.type as destination_type,
    s.created_at,
    s.updated_at
FROM config.streams s
JOIN config.destinations d ON s.destination_id = d.id
WHERE s.is_active = true AND d.is_active = true;

-- Processing statistics view
CREATE OR REPLACE VIEW monitoring.processing_stats AS
SELECT 
    s.name as stream_name,
    d.name as destination_name,
    COUNT(e.id) as total_events,
    COUNT(CASE WHEN e.status = 'completed' THEN 1 END) as completed_events,
    COUNT(CASE WHEN e.status = 'failed' THEN 1 END) as failed_events,
    AVG(e.processing_time_ms) as avg_processing_time_ms,
    MAX(e.created_at) as last_event_at
FROM dataflow.events_log e
JOIN config.streams s ON e.stream_id = s.id
JOIN config.destinations d ON s.destination_id = d.id
WHERE e.created_at >= NOW() - INTERVAL '24 hours'
GROUP BY s.name, d.name;

-- Grant permissions
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA dataflow TO dataflow;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA config TO dataflow;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA monitoring TO dataflow;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA dataflow TO dataflow;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA config TO dataflow;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA monitoring TO dataflow;

-- Success message
DO $$
BEGIN
    RAISE NOTICE '🌊 DataFlow Platform database initialized successfully!';
    RAISE NOTICE '📊 Schemas created: dataflow, config, monitoring';
    RAISE NOTICE '🔧 Tables created: % in total', (
        SELECT COUNT(*) 
        FROM information_schema.tables 
        WHERE table_schema IN ('dataflow', 'config', 'monitoring')
    );
END $$;