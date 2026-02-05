# Testsigma Services Management

Scripts to easily manage Testsigma backend and frontend services.

## Quick Start

### PowerShell (Recommended)
```powershell
# Start all services
.\run-services.ps1 start

# Stop all services
.\run-services.ps1 stop

# Restart all services
.\run-services.ps1 restart

# Check status
.\run-services.ps1 status

# View logs
.\run-services.ps1 logs

# Rebuild Docker image (after code changes)
.\run-services.ps1 rebuild
```

### Windows Batch
```cmd
# Start all services
run-services.bat start

# Stop all services
run-services.bat stop

# Restart all services
run-services.bat restart

# Check status
run-services.bat status
```

## Services

The scripts manage the following services:

- **MySQL Database** - Port 3306
- **Testsigma Server** (Backend + Frontend) - Ports 443 (HTTPS) and 9090 (API)

## Access Points

After starting services:

- **Frontend UI**: https://localhost:443/ui/
- **Backend API**: http://localhost:9090

> Note: You may need to accept the self-signed SSL certificate when accessing the frontend.

## Requirements

- Docker Desktop must be running
- Docker Compose must be installed

## Features

- **Smart Health Checking**: Automatically waits for MySQL and backend to be ready
- **Rebuild Support**: Easy image rebuilding after code changes
- **Status Monitoring**: Real-time service status checking
- **Log Viewing**: Follow logs for all services

## Troubleshooting

If services fail to start:

1. Ensure Docker Desktop is running
2. Check Docker status: `docker info`
3. View logs: `.\run-services.ps1 logs` or `docker-compose -f docker-compose.build.yml logs`
4. Rebuild image if you made code changes: `.\run-services.ps1 rebuild`

### Common Issues

**502 Bad Gateway errors:**
- The script now waits for the backend to be ready before nginx starts
- If you still see 502 errors, wait 1-2 minutes for the backend to fully start
- Check backend logs: `docker-compose -f docker-compose.build.yml logs testsigma_server`

**Backend not responding:**
- Backend takes ~15-20 seconds to start
- The script waits up to 2 minutes for the backend
- Check if Java process is running: `docker exec testsigma_server ps aux | grep java`
