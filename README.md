# Laravel Sail with Claude Code CLI

Custom Laravel Sail Docker image with pre-installed Claude Code CLI for AI-powered development within your Laravel containers.

## Features

- **Laravel Sail PHP 8.4** base image with all standard Sail features
- **Claude Code CLI** pre-installed and ready to use
- **Automatic configuration sync** from your host machine
- **GitHub Container Registry** automated builds
- **Multi-platform support** (amd64/arm64)
- **Zero secrets in image** - all configuration at runtime

## Quick Start

### 1. Use Pre-built Image

Replace the standard Sail image in your `docker-compose.yml`:

```yaml
services:
    laravel.test:
        image: ghcr.io/YOUR_GITHUB_USERNAME/sail-with-claude-code:latest
        # ... rest of your configuration
```

### 2. Set Up Your Repository

1. Fork or use this repository as a template
2. Go to Settings → Actions → General
3. Under "Workflow permissions", select "Read and write permissions"
4. Push to main branch to trigger automatic build

### 3. Configure docker-compose.yml

Use the example configuration:

```yaml
services:
    laravel.test:
        image: ghcr.io/YOUR_USERNAME/sail-with-claude-code:latest
        environment:
            ANTHROPIC_API_KEY: '${ANTHROPIC_API_KEY:-}'
        volumes:
            - '.:/var/www/html'
            - '~/.config/claude:/claude-config-host:ro,cached'
```

The mount `~/.config/claude:/claude-config-host:ro,cached` is **read-only** to protect your host configuration.

## Usage

### Running Tests with Pest/PHPUnit

```bash
# Run all tests
sail test

# Run Pest tests specifically
sail pest

# Run with coverage
sail pest --coverage

# Run specific test file
sail pest tests/Feature/ExampleTest.php

# Run tests in parallel
sail pest --parallel

# Run PHPUnit directly
sail phpunit

# Watch mode (if configured)
sail pest --watch
```

### Using Claude Code CLI

#### Basic Usage

```bash
# Enter the container shell
sail shell

# Use Claude normally
claude "explain this Laravel route"

# Use with specific files
claude "review this code" app/Http/Controllers/UserController.php
```

#### Dangerous Mode

⚠️ **Warning**: Dangerous mode allows Claude to make file system changes. Use with caution!

```bash
# Enter container first
sail shell

# Run Claude in dangerous mode
claude --dangerous-mode

# Or with a specific request
claude --dangerous-mode "refactor this controller to use dependency injection"

# With specific context
claude --dangerous-mode "update all controllers to use PHP 8.4 features" app/Http/Controllers/
```

### Common Sail Commands

```bash
# Start containers
sail up -d

# Stop containers
sail down

# View logs
sail logs -f

# Run Artisan commands
sail artisan migrate
sail artisan make:controller UserController

# Run Composer
sail composer install
sail composer update

# Run NPM
sail npm install
sail npm run dev

# Access MySQL
sail mysql

# Access Redis
sail redis
```

## Configuration

### Environment Variables

Add to your `.env`:

```env
# Required for Claude Code
ANTHROPIC_API_KEY=your-api-key-here

# Optional Sail configuration
APP_PORT=80
VITE_PORT=5173
FORWARD_DB_PORT=3306
FORWARD_REDIS_PORT=6379
```

### Custom Configuration Script

The image runs `customize-configuration.sh` after copying your Claude config. To customize:

1. Create `customize-configuration.sh` in your project
2. Mount it in docker-compose.yml:

```yaml
volumes:
    - './customize-configuration.sh:/usr/local/bin/customize-configuration:ro'
```

Example script:
```bash
#!/bin/bash
CLAUDE_CONFIG_DIR="$1"
# Add your customizations here
echo "Customizing Claude configuration..."
```

## Building Your Own Image

### Prerequisites

1. GitHub account with repository
2. No additional services needed (uses GitHub Container Registry)

### Setup Instructions

1. **Fork this repository** or create from template

2. **Enable GitHub Packages**:
   - Go to your GitHub Settings → Developer settings → Personal access tokens
   - Your `GITHUB_TOKEN` (automatic) has the required permissions

3. **Configure Repository**:
   - Settings → Actions → General → Workflow permissions
   - Select "Read and write permissions"
   - Check "Allow GitHub Actions to create and approve pull requests"

4. **Customize** (optional):
   - Edit `Dockerfile` for different PHP versions or tools
   - Modify `scripts/customize-configuration.sh` for your needs

5. **Push to trigger build**:
   ```bash
   git add .
   git commit -m "Initial setup"
   git push origin main
   ```

6. **Wait for build** (~5-10 minutes)
   - Check Actions tab for progress
   - Image will be available at `ghcr.io/YOUR_USERNAME/REPO_NAME`

### Manual Build and Push

```bash
# Build locally
docker build -t sail-claude .

# Tag for GitHub Container Registry
docker tag sail-claude ghcr.io/YOUR_USERNAME/sail-with-claude-code:latest

# Login to ghcr.io
echo $GITHUB_TOKEN | docker login ghcr.io -u YOUR_USERNAME --password-stdin

# Push
docker push ghcr.io/YOUR_USERNAME/sail-with-claude-code:latest
```

## Troubleshooting

### Claude command not found

```bash
# Check if Claude is installed
sail shell
which claude
claude --version
```

### Configuration not loading

```bash
# Check mount and permissions
sail shell
ls -la /claude-config-host/
ls -la ~/.config/claude/
```

### API key issues

```bash
# Verify environment variable
sail shell
echo $ANTHROPIC_API_KEY
```

### Tests not running

```bash
# Ensure test database exists
sail artisan migrate --database=testing

# Check Pest installation
sail composer show pestphp/pest
```

## Security Notes

- Image contains NO secrets or API keys
- Configuration copied at runtime, not build time
- Host mount is read-only to prevent container modifying your config
- API keys can be provided via environment variables

## Package Visibility

By default, packages are private. To make public:

1. Go to github.com/YOUR_USERNAME?tab=packages
2. Click on your package
3. Package settings → Change visibility → Public

## Advanced Usage

### Multi-stage Development

```yaml
# docker-compose.override.yml for local development
services:
    laravel.test:
        image: ghcr.io/YOUR_USERNAME/sail-with-claude-code:dev
        volumes:
            - './scripts/customize-configuration.sh:/usr/local/bin/customize-configuration:ro'
```

### CI/CD Integration

```yaml
# .github/workflows/tests.yml
jobs:
  test:
    runs-on: ubuntu-latest
    container:
      image: ghcr.io/YOUR_USERNAME/sail-with-claude-code:latest
      env:
        ANTHROPIC_API_KEY: ${{ secrets.ANTHROPIC_API_KEY }}
    steps:
      - uses: actions/checkout@v4
      - run: composer install
      - run: php artisan test
```

## License

MIT License - See LICENSE file for details

## Support

- Issues: [GitHub Issues](https://github.com/YOUR_USERNAME/sail-with-claude-code/issues)
- Discussions: [GitHub Discussions](https://github.com/YOUR_USERNAME/sail-with-claude-code/discussions)

## Contributing

Pull requests welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

---

Built with ❤️ for the Laravel community