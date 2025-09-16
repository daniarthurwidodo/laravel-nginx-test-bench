# Laravel Nginx Test Bench

[![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![Laravel](https://img.shields.io/badge/Laravel-FF2D20?style=for-the-badge&logo=laravel&logoColor=white)](https://laravel.com/)
[![Nginx](https://img.shields.io/badge/Nginx-009639?style=for-the-badge&logo=nginx&logoColor=white)](https://nginx.org/)

A Docker-based Laravel development environment with Nginx and PHP-FPM.

## Table of Contents

- [Description](#description)
- [Prerequisites](#prerequisites)
- [Setup](#setup)
- [Project Structure](#project-structure)
- [API Endpoints](#api-endpoints)
- [Running Tests](#running-tests)
- [Docker Commands](#docker-commands)
- [Configuration](#configuration)
- [Troubleshooting](#troubleshooting)
- [Performance](#performance)
- [Contributing](#contributing)
- [License](#license)

## Description

This project provides a complete Docker environment for running Laravel applications with Nginx as the web server and PHP-FPM for processing. It includes:

- Laravel application container (PHP 8.1-fpm)
- Nginx web server container
- Properly configured Docker setup for local development
- Automated testing scripts for both Unix/Linux/macOS and Windows
- PHPUnit test suite with feature and unit tests
- Performance testing capabilities with autocannon

## Prerequisites

- [Docker](https://www.docker.com/get-started)
- [Docker Compose](https://docs.docker.com/compose/install/)

## Setup

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd laravel-nginx-test-bench
   ```

2. Build and start the containers:
   ```bash
   docker-compose up -d
   ```

3. Verify the containers are running:
   ```bash
   docker-compose ps
   ```

4. The application will be available at `http://localhost:8000`

5. Run the automated tests to verify everything is working:
   ```bash
   # On Unix/Linux/macOS
   ./test.sh
   
   # On Windows
   test.bat
   ```

## Project Structure

```
laravel-nginx-test-bench/
├── app/                    # Laravel application code
├── config/                 # Laravel configuration files
├── database/               # Database migrations and seeds
├── public/                 # Publicly accessible files
├── resources/              # Views, language files, etc.
├── routes/                 # Application routes
├── tests/                  # PHPUnit tests
│   ├── Feature/            # Feature tests
│   └── Unit/               # Unit tests
├── Dockerfile              # Configuration for the Laravel application container
├── Dockerfile.nginx        # Configuration for the Nginx container
├── docker-compose.yml      # Docker Compose configuration
├── nginx.conf              # Nginx server configuration
├── docker-entrypoint.sh    # Entry point script for the application container
├── test.sh                 # Automated test script for Unix/Linux/macOS
├── test.bat                # Automated test script for Windows
└── phpunit.xml             # PHPUnit configuration
```

## API Endpoints

### GET /api/hello

Returns a simple JSON response with a "Hello World" message.

**Response:**
```json
{
  "message": "Hello World"
}
```

**Example:**
```bash
curl http://localhost:8000/api/hello
```

## Running Tests

### Automated Test Scripts

This project includes automated test scripts for both Unix/Linux/macOS (`test.sh`) and Windows (`test.bat`) systems:

```bash
# On Unix/Linux/macOS
./test.sh

# On Windows
test.bat
```

These scripts will:
- Verify Docker and Docker Compose are installed and running
- Check that all containers are properly running
- Test the API endpoint (`/api/hello`)
- Run PHPUnit tests (2 tests, 3 assertions)
- Perform performance tests with autocannon (if installed)
- Show container logs and resource usage

### Manual PHPUnit Tests

Run all tests:
```bash
docker-compose exec app php vendor/bin/phpunit
```

Run feature tests only:
```bash
docker-compose exec app php vendor/bin/phpunit tests/Feature
```

Run unit tests only:
```bash
docker-compose exec app php vendor/bin/phpunit tests/Unit
```

### Manual Autocannon Performance Tests

Run basic performance test:
```bash
autocannon http://localhost:8000/api/hello
```

Run intensive test with 50 connections for 30 seconds:
```bash
autocannon -c 50 -d 30 http://localhost:8000/api/hello
```

Run high-load test with 100 connections for 20 seconds:
```bash
autocannon -c 100 -d 20 http://localhost:8000/api/hello
```

### Test Structure

The project includes a comprehensive test suite:

```
tests/
├── Feature/
│   └── HelloApiTest.php     # Tests the /api/hello endpoint
├── Unit/
│   └── ExampleTest.php      # Basic unit test example
├── CreatesApplication.php   # Trait for creating Laravel application
└── TestCase.php             # Base test case class
```

## Docker Commands

| Command | Description |
|---------|-------------|
| `docker-compose up -d` | Start containers in detached mode |
| `docker-compose down` | Stop and remove containers |
| `docker-compose logs` | View container logs |
| `docker-compose ps` | Check container status |
| `docker-compose exec app bash` | Access the Laravel application container |
| `docker-compose exec nginx bash` | Access the Nginx container |

### Useful Docker Compose Commands

Start containers with build:
```bash
docker-compose up -d --build
```

View logs for a specific container:
```bash
docker-compose logs app
docker-compose logs nginx
```

Execute commands in containers:
```bash
# Run Laravel Artisan commands
docker-compose exec app php artisan list

# Run Composer commands
docker-compose exec app composer install
```

## Configuration

### Environment Variables

The application uses a standard Laravel `.env` file for configuration. The following variables are important for the Docker setup:

```env
APP_NAME=Laravel
APP_ENV=local
APP_KEY=
APP_DEBUG=true
APP_URL=http://localhost:8000

LOG_CHANNEL=stack
LOG_LEVEL=debug

DB_CONNECTION=sqlite
# DB_HOST=127.0.0.1
# DB_PORT=3306
# DB_DATABASE=laravel
# DB_USERNAME=root
# DB_PASSWORD=
```

### Docker Configuration

The Docker setup is configured with the following settings:

- **Port mapping**: 8000 (host) → 80 (nginx container)
- **Volume mapping**: Current directory is mapped to `/var/www` in both containers
- **Network**: Containers communicate through a dedicated Docker network

### Customizing the Setup

To modify the Nginx configuration, edit the `nginx.conf` file.

To change the PHP configuration, modify the `Dockerfile` and rebuild the containers:

```bash
docker-compose build
docker-compose up -d
```

## Troubleshooting

### Common Issues

1. **500 Internal Server Error**:
   - Check if all required Laravel configuration files exist in the `config` directory
   - Ensure proper permissions on storage directories:
     ```bash
     docker-compose exec app chmod -R 775 storage bootstrap/cache
     ```
   - Check container logs for detailed error messages:
     ```bash
     docker-compose logs app
     ```

2. **Connection Refused**:
   - Verify that containers are running with `docker-compose ps`
   - Check if the port is already in use:
     ```bash
     netstat -an | grep 8000
     ```
   - Restart the containers:
     ```bash
     docker-compose down
     docker-compose up -d
     ```

3. **Permission Denied Errors**:
   - On Linux, you might need to adjust file permissions:
     ```bash
     sudo chown -R $USER:$USER .
     chmod -R 775 storage bootstrap/cache
     ```

### Checking Container Logs

View all container logs:
```bash
docker-compose logs --tail=20
```

View logs for specific containers:
```bash
# Laravel application container
docker-compose logs app --tail=20

# Nginx container
docker-compose logs nginx --tail=20
```

### Debugging Inside Containers

Access the containers for debugging:

```bash
# Access the Laravel application container
docker-compose exec app bash

# Access the Nginx container
docker-compose exec nginx bash
```

## Performance

The application has been tested with autocannon and performs well under various loads:

| Load Level | Connections | Duration | Requests | Avg Latency | Throughput |
|------------|-------------|----------|----------|-------------|------------|
| Basic | 10 | 10s | 620 | 163.5ms | 61 req/s |
| Medium | 50 | 30s | 3,000 | 584.54ms | 83.34 req/s |
| High | 100 | 20s | 1,000 | 1402.98ms | 69.1 req/s |

### Performance Testing

To run performance tests, use the autocannon tool:

```bash
# Install autocannon globally
npm install -g autocannon

# Run basic performance test
autocannon http://localhost:8000/api/hello

# Run intensive test
autocannon -c 50 -d 30 http://localhost:8000/api/hello

# Run high-load test
autocannon -c 100 -d 20 http://localhost:8000/api/hello
```

### Resource Usage

The containers use minimal resources when idle:

- **Nginx container**: ~4.8MB memory
- **Laravel app container**: ~24MB memory

CPU usage remains near 0% when idle.

## Development Workflow

### Adding New Features

1. Create a new branch for your feature:
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. Develop your feature in the appropriate directories:
   - `app/` for application logic
   - `routes/` for new routes
   - `resources/views/` for views
   - `tests/` for tests

3. Add tests for your new functionality in the `tests/` directory

4. Run the test suite to ensure everything works:
   ```bash
   # On Unix/Linux/macOS
   ./test.sh
   
   # On Windows
   test.bat
   ```

5. Commit your changes and push to GitHub

### Adding New API Endpoints

1. Add new routes in `routes/api.php`:
   ```php
   Route::get('/your-endpoint', function () {
       return response()->json(['message' => 'Your response']);
   });
   ```

2. Create a feature test in `tests/Feature/` to verify the endpoint

3. Test the endpoint:
   ```bash
   curl http://localhost:8000/api/your-endpoint
   ```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a new Pull Request

## License

This project is open source and available under the [MIT License](LICENSE).