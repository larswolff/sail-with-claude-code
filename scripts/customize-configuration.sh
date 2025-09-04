#!/bin/bash

# Claude Code CLI Custom Configuration Script
# This script is called after copying the host configuration to the container.
# You can modify this script to customize the Claude configuration for your needs.
#
# Arguments:
#   $1 - Claude config directory path (/home/sail/.config/claude)
#   $2 - Claude legacy directory path (/home/sail/.claude)
#
# Example customizations:
# - Modify claude.json settings
# - Add project-specific configurations
# - Set up aliases or shortcuts
# - Configure workspace-specific settings

CLAUDE_CONFIG_DIR="$1"
CLAUDE_LEGACY_DIR="$2"

# Add your custom configuration logic here
# Example (uncommented):
# echo "Running custom configuration..."
# if [ -f "$CLAUDE_CONFIG_DIR/claude.json" ]; then
#     # Example: Use jq to modify JSON (install jq in Dockerfile if needed)
#     # jq '.theme = "light"' "$CLAUDE_CONFIG_DIR/claude.json" > temp.json && mv temp.json "$CLAUDE_CONFIG_DIR/claude.json"
#     echo "Custom configuration applied"
# fi

# This file is intentionally left mostly empty for users to customize