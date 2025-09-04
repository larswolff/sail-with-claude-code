FROM laravelsail/php84-composer:latest

LABEL org.opencontainers.image.title="Laravel Sail with Claude Code"
LABEL org.opencontainers.image.description="Laravel Sail PHP 8.4 with Claude Code CLI pre-installed"
LABEL org.opencontainers.image.source="https://github.com/yourusername/sail-with-claude-code"
LABEL org.opencontainers.image.licenses="MIT"

# Switch to root for installation
USER root

# Install Node.js 20 LTS and npm (required for Claude Code CLI)
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install Claude Code CLI globally
RUN npm install -g @anthropic-ai/claude-cli

# Create directories for scripts and configuration
RUN mkdir -p /usr/local/bin/claude-scripts \
    && mkdir -p /home/sail/.claude \
    && mkdir -p /home/sail/.config/claude

# Copy initialization scripts
COPY scripts/claude-init.sh /usr/local/bin/claude-scripts/
COPY scripts/customize-configuration.sh /usr/local/bin/claude-scripts/
COPY scripts/start-container /usr/local/bin/start-container

# Make scripts executable
RUN chmod +x /usr/local/bin/claude-scripts/*.sh \
    && chmod +x /usr/local/bin/start-container

# Set proper ownership for sail user directories
RUN chown -R sail:sail /home/sail/.claude \
    && chown -R sail:sail /home/sail/.config/claude

# Switch back to sail user
USER sail

# Expose the standard Laravel development port
EXPOSE 8000

# Set the entrypoint to our custom start script
ENTRYPOINT ["start-container"]