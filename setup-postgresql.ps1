# PostgreSQL Setup Script for InsightWorks-1
# This script helps set up PostgreSQL for the application

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "PostgreSQL Setup for InsightWorks-1" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Check if PostgreSQL is installed
Write-Host "Checking for PostgreSQL installation..." -ForegroundColor Yellow
$psqlExists = Get-Command psql -ErrorAction SilentlyContinue

if ($psqlExists) {
    Write-Host "✓ PostgreSQL found!" -ForegroundColor Green
    $psqlVersion = psql --version
    Write-Host "  Version: $psqlVersion" -ForegroundColor Gray
} else {
    Write-Host "✗ PostgreSQL not found" -ForegroundColor Red
    Write-Host ""
    Write-Host "You need to install PostgreSQL first." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Options:" -ForegroundColor Cyan
    Write-Host "  1. Download PostgreSQL for Windows:" -ForegroundColor White
    Write-Host "     https://www.postgresql.org/download/windows/" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  2. Or use Docker (if you have Docker Desktop):" -ForegroundColor White
    Write-Host "     docker run --name insightworks-db -e POSTGRES_PASSWORD=yourpassword -e POSTGRES_DB=langgraph_agent -p 5432:5432 -d postgres:16" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  3. Or use cloud PostgreSQL (Supabase, AWS RDS, etc.)" -ForegroundColor White
    Write-Host ""
    exit 1
}

# Check if PostgreSQL service is running
Write-Host ""
Write-Host "Checking PostgreSQL service..." -ForegroundColor Yellow
$pgService = Get-Service -Name postgresql* -ErrorAction SilentlyContinue

if ($pgService) {
    $status = ($pgService | Where-Object { $_.Status -eq 'Running' })
    if ($status) {
        Write-Host "✓ PostgreSQL service is running" -ForegroundColor Green
    } else {
        Write-Host "✗ PostgreSQL service is not running" -ForegroundColor Red
        Write-Host "  Attempting to start service..." -ForegroundColor Yellow
        try {
            Start-Service -Name $pgService[0].Name
            Write-Host "✓ Service started successfully" -ForegroundColor Green
        } catch {
            Write-Host "✗ Could not start service. Please start it manually." -ForegroundColor Red
        }
    }
} else {
    Write-Host "⚠ PostgreSQL service not found (may be running via Docker)" -ForegroundColor Yellow
}

# Prompt for database credentials
Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Database Configuration" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

$dbHost = Read-Host "PostgreSQL Host [localhost]"
if ([string]::IsNullOrWhiteSpace($dbHost)) { $dbHost = "localhost" }

$dbPort = Read-Host "PostgreSQL Port [5432]"
if ([string]::IsNullOrWhiteSpace($dbPort)) { $dbPort = "5432" }

$dbUser = Read-Host "PostgreSQL User [postgres]"
if ([string]::IsNullOrWhiteSpace($dbUser)) { $dbUser = "postgres" }

$dbPassword = Read-Host "PostgreSQL Password" -AsSecureString
$dbPasswordPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($dbPassword)
)

$dbName = Read-Host "Database Name [langgraph_agent]"
if ([string]::IsNullOrWhiteSpace($dbName)) { $dbName = "langgraph_agent" }

# Test connection
Write-Host ""
Write-Host "Testing PostgreSQL connection..." -ForegroundColor Yellow

$env:PGPASSWORD = $dbPasswordPlain
$testConnection = psql -h $dbHost -p $dbPort -U $dbUser -d postgres -c "SELECT version();" 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Connection successful!" -ForegroundColor Green
} else {
    Write-Host "✗ Connection failed!" -ForegroundColor Red
    Write-Host "  Error: $testConnection" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please check:" -ForegroundColor Yellow
    Write-Host "  - PostgreSQL is running" -ForegroundColor White
    Write-Host "  - Credentials are correct" -ForegroundColor White
    Write-Host "  - Firewall allows port $dbPort" -ForegroundColor White
    $env:PGPASSWORD = ""
    exit 1
}

# Create database
Write-Host ""
Write-Host "Creating database '$dbName'..." -ForegroundColor Yellow

$createDb = psql -h $dbHost -p $dbPort -U $dbUser -d postgres -c "CREATE DATABASE $dbName;" 2>&1

if ($LASTEXITCODE -eq 0 -or $createDb -match "already exists") {
    if ($createDb -match "already exists") {
        Write-Host "✓ Database '$dbName' already exists" -ForegroundColor Yellow
    } else {
        Write-Host "✓ Database '$dbName' created successfully" -ForegroundColor Green
    }
} else {
    Write-Host "✗ Failed to create database" -ForegroundColor Red
    Write-Host "  Error: $createDb" -ForegroundColor Red
    $env:PGPASSWORD = ""
    exit 1
}

$env:PGPASSWORD = ""

# Display configuration
Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Configuration Summary" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Host: $dbHost" -ForegroundColor White
Write-Host "Port: $dbPort" -ForegroundColor White
Write-Host "User: $dbUser" -ForegroundColor White
Write-Host "Database: $dbName" -ForegroundColor White
Write-Host ""

# Update .env.development (we'll do this separately)
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Update .env.development with these credentials" -ForegroundColor White
Write-Host "2. The application will auto-create tables on first run" -ForegroundColor White
Write-Host ""

Write-Host "==========================================" -ForegroundColor Green
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green


