#!/bin/bash

# Laravel Nginx Test Bench - Test Script
# This script runs a series of tests to verify the Laravel application is working correctly

echo "🚀 Laravel Nginx Test Bench - Test Suite"
echo "========================================="

# Function to check if Docker is running
check_docker() {
    if ! command -v docker &> /dev/null; then
        echo "❌ Docker is not installed or not in PATH"
        exit 1
    fi
    
    if ! docker info &> /dev/null; then
        echo "❌ Docker daemon is not running"
        exit 1
    fi
    
    echo "✅ Docker is running"
}

# Function to check if Docker Compose is available
check_docker_compose() {
    if ! command -v docker-compose &> /dev/null; then
        echo "❌ Docker Compose is not installed or not in PATH"
        exit 1
    fi
    
    echo "✅ Docker Compose is available"
}

# Function to check if containers are running
check_containers() {
    echo "🔍 Checking container status..."
    
    # Check if containers are running
    if ! docker-compose ps | grep -q "laravel_app.*Up"; then
        echo "❌ Laravel application container is not running"
        echo "💡 Try running: docker-compose up -d"
        exit 1
    fi
    
    if ! docker-compose ps | grep -q "laravel_nginx.*Up"; then
        echo "❌ Nginx container is not running"
        echo "💡 Try running: docker-compose up -d"
        exit 1
    fi
    
    echo "✅ All containers are running"
}

# Function to test API endpoint
test_api() {
    echo "🔍 Testing API endpoint..."
    
    # Wait a moment for the service to be ready
    sleep 2
    
    # Test the /api/hello endpoint
    response=$(curl -s -w "%{http_code}" http://localhost:8000/api/hello -o /tmp/api_response)
    
    if [ "$response" -eq 200 ]; then
        echo "✅ API endpoint is responding correctly"
        echo "📄 Response: $(cat /tmp/api_response)"
    else
        echo "❌ API endpoint returned status code: $response"
        echo "💡 Check container logs with: docker-compose logs"
        exit 1
    fi
    
    # Clean up
    rm -f /tmp/api_response
}

# Function to run PHPUnit tests
run_phpunit_tests() {
    echo "🔍 Running PHPUnit tests..."
    
    # Check if PHPUnit is installed
    if ! command -v phpunit &> /dev/null && [ ! -f "vendor/bin/phpunit" ]; then
        echo "⚠️  PHPUnit is not installed. Installing dependencies..."
        docker-compose exec app composer install
    fi
    
    # Run PHPUnit tests inside the container
    if docker-compose exec app php vendor/bin/phpunit --version &> /dev/null; then
        echo "Running feature tests..."
        docker-compose exec app php vendor/bin/phpunit tests/Feature/HelloApiTest.php
        echo "✅ PHPUnit tests completed"
    else
        echo "⚠️  PHPUnit is not available, skipping unit tests"
    fi
}

# Function to run performance tests
run_performance_tests() {
    echo "🔍 Running performance tests..."
    
    # Check if autocannon is installed
    if ! command -v autocannon &> /dev/null; then
        echo "⚠️  Autocannon is not installed"
        echo "💡 Install it with: npm install -g autocannon"
        return
    fi
    
    echo "📈 Running basic performance test (10 connections for 10 seconds)..."
    autocannon -c 10 -d 10 http://localhost:8000/api/hello
    
    echo "📈 Running medium performance test (50 connections for 30 seconds)..."
    autocannon -c 50 -d 30 http://localhost:8000/api/hello
    
    echo "📈 Running high-load performance test (100 connections for 20 seconds)..."
    autocannon -c 100 -d 20 http://localhost:8000/api/hello
    
    echo "✅ Performance tests completed"
}

# Function to show container logs
show_logs() {
    echo "📋 Showing recent container logs..."
    docker-compose logs --tail=10
}

# Function to show container resource usage
show_resources() {
    echo "📊 Container resource usage:"
    docker stats --no-stream
}

# Main execution
main() {
    check_docker
    check_docker_compose
    check_containers
    test_api
    run_phpunit_tests
    run_performance_tests
    show_logs
    show_resources
    
    echo "🎉 All tests completed successfully!"
}

# Run main function
main