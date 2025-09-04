#!/bin/bash
set -e

# Claude Code CLI Container Initialization Script
# This script runs at container startup to copy and customize Claude configuration

# Configuration paths
CLAUDE_CONFIG_DIR="/home/sail/.config/claude"
CLAUDE_LEGACY_DIR="/home/sail/.claude"
HOST_CONFIG_DIR="/claude-config-host"
INITIALIZED_FLAG="$CLAUDE_CONFIG_DIR/.container_initialized"
CONTAINER_ID=$(hostname)

echo "🚀 Claude Code CLI Initialization"
echo "   Container ID: $CONTAINER_ID"
echo "   Project: $(basename /var/www/html 2>/dev/null || echo 'N/A')"
echo "   Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# Create necessary directories
mkdir -p "$CLAUDE_CONFIG_DIR" "$CLAUDE_LEGACY_DIR"

# Check if already initialized in this container
if [ ! -f "$INITIALIZED_FLAG" ]; then
    echo "📦 First run detected - setting up Claude configuration..."
    
    # Check if host config is mounted (read-only)
    if [ -d "$HOST_CONFIG_DIR" ]; then
        echo "📂 Host configuration mounted at: $HOST_CONFIG_DIR (read-only)"
        
        # List available configuration files
        if [ "$(ls -A $HOST_CONFIG_DIR 2>/dev/null)" ]; then
            echo "📋 Found configuration files:"
            ls -la "$HOST_CONFIG_DIR" 2>/dev/null | grep -E "\.(json|md|db|sqlite)$" || echo "   No config files found"
            echo ""
            
            # Copy all configuration files to container
            echo "📥 Copying configuration to container..."
            cp -r "$HOST_CONFIG_DIR"/* "$CLAUDE_CONFIG_DIR/" 2>/dev/null || {
                echo "⚠️  Warning: Could not copy some files"
            }
            
            # Also copy to legacy location if claude.json exists
            if [ -f "$HOST_CONFIG_DIR/claude.json" ]; then
                cp "$HOST_CONFIG_DIR/claude.json" "$CLAUDE_LEGACY_DIR/" 2>/dev/null || true
                echo "   ✓ Copied claude.json to legacy location"
            fi
            
            # Copy any SQLite databases carefully to avoid corruption
            for db in "$HOST_CONFIG_DIR"/*.{db,sqlite} 2>/dev/null; do
                if [ -f "$db" ]; then
                    basename_db=$(basename "$db")
                    cp "$db" "$CLAUDE_CONFIG_DIR/$basename_db"
                    echo "   ✓ Copied database: $basename_db"
                fi
            done
            
            echo "✅ Configuration copied successfully"
        else
            echo "⚠️  Host config directory is empty - will use environment variables"
        fi
    else
        echo "ℹ️  No host config mounted (expected in CI/CD environments)"
    fi
    
    # Handle API key from environment variable
    if [ -n "$ANTHROPIC_API_KEY" ]; then
        echo "🔑 API key found in environment variable"
        
        # Create minimal config if none exists
        if [ ! -f "$CLAUDE_CONFIG_DIR/claude.json" ]; then
            echo "📝 Creating minimal configuration with API key..."
            cat > "$CLAUDE_CONFIG_DIR/claude.json" <<EOF
{
    "hasCompletedOnboarding": true,
    "theme": "dark",
    "telemetryEnabled": false
}
EOF
            echo "✅ Minimal configuration created"
        fi
        
        # Ensure API key is available to Claude
        export ANTHROPIC_API_KEY="$ANTHROPIC_API_KEY"
    elif [ ! -f "$CLAUDE_CONFIG_DIR/claude.json" ]; then
        echo "⚠️  Warning: No API key found and no configuration exists"
        echo "   Please set ANTHROPIC_API_KEY in your .env or docker-compose.yml"
    fi
    
    # Run custom configuration script (user can modify this)
    if [ -f "/usr/local/bin/customize-configuration" ]; then
        echo ""
        echo "🔧 Running custom configuration script..."
        /usr/local/bin/customize-configuration "$CLAUDE_CONFIG_DIR" "$CLAUDE_LEGACY_DIR"
        echo "✅ Custom configuration complete"
    fi
    
    # Fix ownership for sail user
    chown -R sail:sail "$CLAUDE_CONFIG_DIR" "$CLAUDE_LEGACY_DIR" 2>/dev/null || true
    
    # Create initialization flag
    touch "$INITIALIZED_FLAG"
    chown sail:sail "$INITIALIZED_FLAG"
    
    echo ""
    echo "✅ Claude Code CLI initialization complete!"
    echo "   Config location: $CLAUDE_CONFIG_DIR"
    echo "   To use Claude: sail shell, then run 'claude' or 'claude --dangerous-mode'"
else
    echo "✅ Claude already configured in this container (ID: $CONTAINER_ID)"
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Continue with whatever command was passed
exec "$@"