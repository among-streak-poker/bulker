#!/bin/bash

# DataFlow Platform Rebranding Script
# This script updates all references from Bulker/Jitsu to DataFlow Platform

echo "🌊 Starting DataFlow Platform rebranding..."

# Define replacement mappings
declare -A replacements=(
    ["github.com/jitsucom/bulker"]="github.com/dataflow-platform"
    ["bulkerapp"]="dataflow-app"
    ["bulkerlib"]="dataflow-core"
    ["jitsubase"]="dataflow-base"
    ["kafkabase"]="messaging"
    ["ingest"]="gateway"
    ["config-keeper"]="config-manager"
    ["Bulker"]="DataFlow"
    ["BULKER"]="DATAFLOW"
    ["bulker"]="dataflow"
    ["Jitsu"]="DataFlow Platform"
    ["JITSU"]="DATAFLOW_PLATFORM"
    ["jitsu"]="dataflow"
)

# Function to update imports in Go files
update_go_files() {
    echo "📝 Updating Go imports..."
    
    # Find all Go files and update imports
    find . -name "*.go" -type f | while read -r file; do
        echo "Processing: $file"
        
        # Update module imports
        sed -i 's|github.com/jitsucom/bulker/bulkerapp|github.com/dataflow-platform/dataflow-app|g' "$file"
        sed -i 's|github.com/jitsucom/bulker/bulkerlib|github.com/dataflow-platform/dataflow-core|g' "$file"
        sed -i 's|github.com/jitsucom/bulker/jitsubase|github.com/dataflow-platform/dataflow-base|g' "$file"
        sed -i 's|github.com/jitsucom/bulker/kafkabase|github.com/dataflow-platform/messaging|g' "$file"
        sed -i 's|github.com/jitsucom/bulker/ingest|github.com/dataflow-platform/gateway|g' "$file"
        sed -i 's|github.com/jitsucom/bulker/config-keeper|github.com/dataflow-platform/config-manager|g' "$file"
        sed -i 's|github.com/jitsucom/bulker/eventslog|github.com/dataflow-platform/eventslog|g' "$file"
        sed -i 's|github.com/jitsucom/bulker/admin|github.com/dataflow-platform/admin|g' "$file"
        sed -i 's|github.com/jitsucom/bulker|github.com/dataflow-platform|g' "$file"
        
        # Update variable names and constants
        sed -i 's/BulkerRegistry/DataFlowRegistry/g' "$file"
        sed -i 's/BulkerStream/DataFlowStream/g' "$file"
        sed -i 's/CreateBulker/CreateDataFlow/g' "$file"
        sed -i 's/InitBulker/InitDataFlow/g' "$file"
        
        # Update logging messages
        sed -i 's/Starting bulker app/Starting DataFlow application/g' "$file"
        sed -i 's/bulker instance/DataFlow instance/g' "$file"
        sed -i 's/Bulker instance/DataFlow instance/g' "$file"
    done
}

# Function to update configuration files
update_config_files() {
    echo "⚙️  Updating configuration files..."
    
    # Update go.mod files
    find . -name "go.mod" -type f | while read -r file; do
        echo "Processing: $file"
        sed -i 's|github.com/jitsucom/bulker|github.com/dataflow-platform|g' "$file"
    done
    
    # Update Docker files
    find . -name "*.Dockerfile" -o -name "Dockerfile*" | while read -r file; do
        echo "Processing: $file"
        sed -i 's/bulker/dataflow/g' "$file"
        sed -i 's/Bulker/DataFlow/g' "$file"
        sed -i 's/BULKER/DATAFLOW/g' "$file"
    done
    
    # Update shell scripts
    find . -name "*.sh" -type f | while read -r file; do
        if [[ "$file" != "./rebrand.sh" ]]; then
            echo "Processing: $file"
            sed -i 's/bulker/dataflow/g' "$file"
            sed -i 's/Bulker/DataFlow/g' "$file"
            sed -i 's/BULKER/DATAFLOW/g' "$file"
        fi
    done
}

# Function to update environment variable names
update_env_vars() {
    echo "🔧 Updating environment variables..."
    
    find . -name "*.go" -type f | while read -r file; do
        # Update environment variable prefixes
        sed -i 's/BULKER_/DATAFLOW_/g' "$file"
        sed -i 's/INGEST_/GATEWAY_/g' "$file"
        sed -i 's/SYNCCTL_/DATAFLOW_SYNC_/g' "$file"
        
        # Update specific variable names
        sed -i 's/EnvPrefix:.*"BULKER"/EnvPrefix: "DATAFLOW"/g' "$file"
        sed -i 's/EnvPrefix:.*"INGEST"/EnvPrefix: "GATEWAY"/g' "$file"
    done
}

# Function to update documentation
update_docs() {
    echo "📚 Updating documentation..."
    
    find . -name "*.md" -type f | while read -r file; do
        if [[ "$file" != "./README.md" ]]; then  # Skip main README as it's already updated
            echo "Processing: $file"
            sed -i 's/Bulker/DataFlow Platform/g' "$file"
            sed -i 's/bulker/dataflow/g' "$file"
            sed -i 's/BULKER/DATAFLOW/g' "$file"
            sed -i 's/Jitsu/DataFlow Platform/g' "$file"
            sed -i 's/jitsu/dataflow/g' "$file"
        fi
    done
}

# Function to update Kubernetes manifests
update_k8s_manifests() {
    echo "☸️  Updating Kubernetes manifests..."
    
    find . -name "*.yaml" -o -name "*.yml" | while read -r file; do
        echo "Processing: $file"
        sed -i 's/bulker/dataflow/g' "$file"
        sed -i 's/Bulker/DataFlow/g' "$file"
        sed -i 's/BULKER/DATAFLOW/g' "$file"
        sed -i 's/jitsu/dataflow/g' "$file"
        sed -i 's/Jitsu/DataFlow/g' "$file"
    done
}

# Main execution
main() {
    echo "🚀 DataFlow Platform Rebranding Started"
    echo "======================================="
    
    update_go_files
    update_config_files
    update_env_vars
    update_docs
    update_k8s_manifests
    
    echo ""
    echo "✅ Rebranding completed successfully!"
    echo ""
    echo "📋 Next steps:"
    echo "1. Review and test the changes"
    echo "2. Update any remaining manual references"
    echo "3. Update CI/CD pipelines"
    echo "4. Update deployment configurations"
    echo "5. Run 'go mod tidy' in each module"
    echo ""
    echo "🌊 Welcome to DataFlow Platform!"
}

# Run the main function
main