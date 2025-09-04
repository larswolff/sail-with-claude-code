# Laravel Sail with Claude Code - Implementation Plan

## Project Overview
Create a custom Laravel Sail Docker image with Claude Code CLI pre-installed, featuring automatic configuration synchronization from the host machine and GitHub Container Registry deployment.

## Architecture Decisions

### 1. Base Image Strategy
- **Base**: Laravel Sail PHP 8.4 (`laravelsail/php84-composer:latest`)
- **Rationale**: Latest PHP version with all Sail features included
- **Extensions**: Node.js 20 LTS for Claude Code CLI

### 2. Configuration Management
- **Problem**: SQLite database locking when multiple containers access same config
- **Solution**: Copy configuration at runtime (not build time)
- **Security**: Read-only mount from host (`ro` flag)
- **Customization**: Hook script for user modifications

### 3. File Structure
```
sail-with-claude-code/
├── Dockerfile                 # Main image definition
├── scripts/
│   ├── claude-init.sh        # Runtime config copying
│   ├── customize-configuration.sh  # User customization hook
│   └── start-container        # Modified Sail entrypoint
├── .github/
│   └── workflows/
│       └── docker-publish.yml # CI/CD automation
├── examples/
│   └── docker-compose.yml    # Laravel project example
├── README.md                  # Documentation
└── .gitignore                # Standard exclusions
```

## Implementation Details

### Phase 1: Docker Image
1. **Dockerfile Creation**
   - Install Claude Code globally via npm
   - Copy initialization scripts
   - Maintain Sail user permissions
   - No secrets or configs in image

2. **Initialization Script** (`claude-init.sh`)
   - Detect first run via flag file
   - Copy host config to container filesystem
   - Handle both `.config/claude` and `.claude` paths
   - Call customization hook
   - Fix ownership for sail user

3. **Start Container** (`start-container`)
   - Run Claude init before Sail startup
   - Preserve standard Sail functionality
   - Handle both interactive and daemon modes

### Phase 2: GitHub Actions
1. **Automated Building**
   - Trigger on main branch push and tags
   - Multi-platform builds (amd64/arm64)
   - Use GitHub Container Registry (ghcr.io)
   - No external services required

2. **Versioning Strategy**
   - `latest` tag for main branch
   - `php8.4` tag for PHP version
   - Semantic versioning from git tags
   - Branch-based tags for development

### Phase 3: User Experience
1. **Configuration**
   - Mount: `~/.config/claude:/claude-config-host:ro,cached`
   - Environment: `ANTHROPIC_API_KEY` support
   - Custom script for project-specific needs

2. **Usage Patterns**
   - `sail shell` → `claude` for normal use
   - `sail shell` → `claude --dangerous-mode` for file changes
   - `sail pest` for running tests
   - `sail artisan` for Laravel commands

## Security Considerations

1. **No Embedded Secrets**
   - API keys via environment variables only
   - Configuration copied at runtime
   - Image is safe for public registry

2. **Read-Only Mounts**
   - Host config protected from container writes
   - Prevents accidental config corruption
   - Each container gets isolated copy

3. **User Permissions**
   - Sail user (non-root) for operations
   - Root only for initialization
   - Proper ownership of copied files

## Testing Strategy

1. **Local Testing**
   ```bash
   docker build -t test-sail-claude .
   docker run --rm -it test-sail-claude claude --version
   ```

2. **Integration Testing**
   - Create sample Laravel project
   - Replace Sail image in docker-compose.yml
   - Verify Claude access and config loading
   - Test Pest/PHPUnit execution

3. **CI/CD Validation**
   - GitHub Actions build verification
   - Multi-platform build success
   - Registry push confirmation

## Deployment Process

1. **Repository Setup**
   - Enable GitHub Actions write permissions
   - Configure repository as public (optional)
   - No additional secrets needed (uses GITHUB_TOKEN)

2. **First Push**
   ```bash
   git add .
   git commit -m "Initial Laravel Sail with Claude Code"
   git push origin main
   ```

3. **Image Availability**
   - Wait for GitHub Actions completion (~5-10 minutes)
   - Image available at `ghcr.io/USERNAME/REPO:latest`
   - Can be made public via package settings

## Maintenance Plan

1. **Regular Updates**
   - Monthly base image updates
   - Claude Code CLI version bumps
   - Security patches as needed

2. **Version Support**
   - Maintain PHP 8.4 as primary
   - Consider PHP 8.3 branch for compatibility
   - Tag releases for stability

3. **Community Contributions**
   - Accept PRs for improvements
   - Document customization patterns
   - Maintain examples directory

## Success Metrics

1. **Technical**
   - Zero SQLite locking errors
   - Sub-second Claude initialization
   - No configuration conflicts

2. **User Experience**
   - Single command to start development
   - Seamless Claude integration
   - Preserved Sail functionality

3. **Adoption**
   - Public image availability
   - Clear documentation
   - Working examples

## Risk Mitigation

1. **Config Corruption**
   - Read-only mounts prevent writes
   - Each container gets fresh copy
   - Flag file prevents re-copying

2. **Version Conflicts**
   - Pin Claude Code version in Dockerfile
   - Use specific Sail base image tags
   - Test before releasing

3. **Performance**
   - Config copying is one-time per container
   - Cached mounts for performance
   - Minimal initialization overhead

## Future Enhancements

1. **Additional Tools**
   - GitHub Copilot CLI
   - Other AI assistants
   - Development utilities

2. **Configuration Management**
   - Config templating system
   - Project-specific presets
   - Team sharing mechanisms

3. **Monitoring**
   - Usage analytics (opt-in)
   - Error reporting
   - Performance metrics