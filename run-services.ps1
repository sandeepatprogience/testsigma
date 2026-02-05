# Testsigma Services Management Script
# Usage: .\run-services.ps1 [start|stop|restart|status|logs|rebuild]

param(
    [Parameter(Position=0)]
    [ValidateSet("start", "stop", "restart", "status", "logs", "rebuild")]
    [string]$Action = "start"
)

$ComposeFile = "docker-compose.build.yml"
$ProjectRoot = $PSScriptRoot

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Testsigma Services Management" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Change to project directory
Set-Location $ProjectRoot

switch ($Action.ToLower()) {
    "start" {
        Write-Host "Starting all services..." -ForegroundColor Green
        Write-Host ""
        
        # Check if Docker is running
        try {
            docker info | Out-Null
        } catch {
            Write-Host "ERROR: Docker Desktop is not running!" -ForegroundColor Red
            Write-Host "Please start Docker Desktop and try again." -ForegroundColor Yellow
            exit 1
        }
        
        # Start services
        docker-compose -f $ComposeFile up -d
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host ""
            Write-Host "Services started successfully!" -ForegroundColor Green
            Write-Host ""
            Write-Host "Waiting for services to be ready..." -ForegroundColor Yellow
            
            # Wait for MySQL to be healthy
            $mysqlReady = $false
            for ($i = 1; $i -le 30; $i++) {
                $mysqlStatus = docker inspect --format='{{.State.Health.Status}}' testsigma_mysql 2>$null
                if ($mysqlStatus -eq "healthy") {
                    $mysqlReady = $true
                    Write-Host "  MySQL: Ready" -ForegroundColor Green
                    break
                }
                Start-Sleep -Seconds 2
                if ($i % 5 -eq 0) {
                    Write-Host "  Waiting for MySQL... ($i/30)" -ForegroundColor Gray
                }
            }
            
            # Wait for backend to be ready (check if it responds)
            Write-Host "  Waiting for backend to start..." -ForegroundColor Yellow
            $backendReady = $false
            for ($i = 1; $i -le 60; $i++) {
                try {
                    $response = Invoke-WebRequest -Uri "http://localhost:9090" -UseBasicParsing -TimeoutSec 2 -ErrorAction SilentlyContinue
                    if ($response.StatusCode -eq 401 -or $response.StatusCode -eq 200) {
                        $backendReady = $true
                        Write-Host "  Backend: Ready" -ForegroundColor Green
                        break
                    }
                } catch {
                    # 401 is expected for unauthenticated requests, so it means backend is up
                    if ($_.Exception.Response.StatusCode -eq 401) {
                        $backendReady = $true
                        Write-Host "  Backend: Ready" -ForegroundColor Green
                        break
                    }
                }
                Start-Sleep -Seconds 2
                if ($i % 10 -eq 0) {
                    Write-Host "  Waiting for backend... ($i/60)" -ForegroundColor Gray
                }
            }
            
            if (-not $backendReady) {
                Write-Host "  Backend: Still starting (this may take up to 2 minutes)" -ForegroundColor Yellow
            }
            
            # Show status
            Write-Host ""
            docker-compose -f $ComposeFile ps
            
            Write-Host ""
            Write-Host "Access the application:" -ForegroundColor Cyan
            Write-Host "  Frontend: https://localhost:443/ui/" -ForegroundColor White
            Write-Host "  Backend:  http://localhost:9090" -ForegroundColor White
            Write-Host ""
            Write-Host "Useful commands:" -ForegroundColor Cyan
            Write-Host "  View logs:    .\run-services.ps1 logs" -ForegroundColor Gray
            Write-Host "  Check status: .\run-services.ps1 status" -ForegroundColor Gray
            Write-Host "  Rebuild:      .\run-services.ps1 rebuild" -ForegroundColor Gray
        } else {
            Write-Host "Failed to start services!" -ForegroundColor Red
            exit 1
        }
    }
    
    "stop" {
        Write-Host "Stopping all services..." -ForegroundColor Yellow
        Write-Host ""
        
        docker-compose -f $ComposeFile down
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host ""
            Write-Host "All services stopped successfully!" -ForegroundColor Green
        } else {
            Write-Host "Failed to stop services!" -ForegroundColor Red
            exit 1
        }
    }
    
    "restart" {
        Write-Host "Restarting all services..." -ForegroundColor Yellow
        Write-Host ""
        
        docker-compose -f $ComposeFile restart
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host ""
            Write-Host "Services restarted successfully!" -ForegroundColor Green
            Write-Host ""
            docker-compose -f $ComposeFile ps
        } else {
            Write-Host "Failed to restart services!" -ForegroundColor Red
            exit 1
        }
    }
    
    "status" {
        Write-Host "Service Status:" -ForegroundColor Cyan
        Write-Host ""
        
        docker-compose -f $ComposeFile ps
        
        Write-Host ""
        Write-Host "Container Health:" -ForegroundColor Cyan
        docker ps --filter "name=testsigma" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    }
    
    "logs" {
        Write-Host "Showing logs (Press Ctrl+C to exit)..." -ForegroundColor Cyan
        Write-Host ""
        
        docker-compose -f $ComposeFile logs -f
    }
    
    "rebuild" {
        Write-Host "Rebuilding Testsigma server image..." -ForegroundColor Yellow
        Write-Host ""
        Write-Host "This will rebuild the Docker image with latest code changes." -ForegroundColor Gray
        Write-Host ""
        
        # Check if Docker is running
        try {
            docker info | Out-Null
        } catch {
            Write-Host "ERROR: Docker Desktop is not running!" -ForegroundColor Red
            Write-Host "Please start Docker Desktop and try again." -ForegroundColor Yellow
            exit 1
        }
        
        # Rebuild the image
        docker-compose -f $ComposeFile build testsigma_server
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host ""
            Write-Host "Image rebuilt successfully!" -ForegroundColor Green
            Write-Host ""
            Write-Host "To apply changes, restart the services:" -ForegroundColor Cyan
            Write-Host "  .\run-services.ps1 restart" -ForegroundColor White
            Write-Host ""
            Write-Host "Or recreate the container:" -ForegroundColor Cyan
            Write-Host "  docker-compose -f $ComposeFile up -d --force-recreate testsigma_server" -ForegroundColor White
        } else {
            Write-Host "Failed to rebuild image!" -ForegroundColor Red
            exit 1
        }
    }
}

Write-Host ""
