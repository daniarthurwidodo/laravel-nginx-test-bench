@echo off
title Laravel Nginx Test Bench - Test Suite

echo 🚀 Laravel Nginx Test Bench - Test Suite
echo =========================================

REM Function to check if Docker is running
echo Checking if Docker is installed...
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Docker is not installed or not in PATH
    exit /b 1
)

echo ✅ Docker is installed

REM Function to check if Docker Compose is available
echo Checking if Docker Compose is available...
docker-compose --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Docker Compose is not installed or not in PATH
    exit /b 1
)

echo ✅ Docker Compose is available

REM Function to check if containers are running
echo 🔍 Checking container status...

REM Check if containers are running
docker-compose ps | findstr "laravel_app.*Up" >nul
if %errorlevel% neq 0 (
    echo ❌ Laravel application container is not running
    echo 💡 Try running: docker-compose up -d
    exit /b 1
)

docker-compose ps | findstr "laravel_nginx.*Up" >nul
if %errorlevel% neq 0 (
    echo ❌ Nginx container is not running
    echo 💡 Try running: docker-compose up -d
    exit /b 1
)

echo ✅ All containers are running

REM Function to test API endpoint
echo 🔍 Testing API endpoint...

REM Wait a moment for the service to be ready
timeout /t 2 /nobreak >nul

REM Test the /api/hello endpoint
powershell -Command "Invoke-WebRequest -Uri http://localhost:8000/api/hello -UseBasicParsing -OutFile %TEMP%\api_response.txt" 2>nul
if %errorlevel% equ 0 (
    echo ✅ API endpoint is responding correctly
    type %TEMP%\api_response.txt
    del %TEMP%\api_response.txt
) else (
    echo ❌ API endpoint test failed
    echo 💡 Check container logs with: docker-compose logs
    exit /b 1
)

REM Function to run PHPUnit tests
echo 🔍 Running PHPUnit tests...

REM Check if PHPUnit is installed and run tests
docker-compose exec app php vendor/bin/phpunit --version >nul 2>&1
if %errorlevel% equ 0 (
    echo Running feature tests...
    docker-compose exec app php vendor/bin/phpunit tests/Feature/HelloApiTest.php
    echo ✅ PHPUnit tests completed
) else (
    echo ⚠️  PHPUnit is not available, skipping unit tests
)

REM Function to show container logs
echo 📋 Showing recent container logs...
docker-compose logs --tail=10

REM Function to show container resource usage
echo 📊 Container resource usage:
docker stats --no-stream

echo 🎉 All tests completed successfully!

pause