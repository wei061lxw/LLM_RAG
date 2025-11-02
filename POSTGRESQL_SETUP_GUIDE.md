# PostgreSQL Setup Guide

## Current Status
- ❌ PostgreSQL not installed locally
- ❌ Docker not installed

## Options to Install PostgreSQL

### Option 1: Install PostgreSQL Directly (Recommended for Windows)

1. **Download PostgreSQL**:
   - Visit: https://www.postgresql.org/download/windows/
   - Download the Windows installer
   - Run the installer

2. **During Installation**:
   - **Port**: Keep default (5432)
   - **Password**: You'll be asked to set a password for the `postgres` superuser
   - **Locale**: Default is fine
   - **Components**: Install all components (includes pgAdmin)

3. **After Installation**:
   - PostgreSQL service will start automatically
   - You can use pgAdmin (GUI tool) or psql (command line)

### Option 2: Use Docker (Easier but requires Docker Desktop)

1. **Install Docker Desktop**:
   - Download from: https://www.docker.com/products/docker-desktop/
   - Install and start Docker Desktop

2. **Run PostgreSQL Container**:
   ```powershell
   docker run --name insightworks-db `
     -e POSTGRES_PASSWORD=yourpassword `
     -e POSTGRES_DB=langgraph_agent `
     -p 5432:5432 `
     -d postgres:16
   ```

### Option 3: Use Cloud PostgreSQL (No Installation Needed)

- **Supabase**: https://supabase.com/ (Free tier available)
- **AWS RDS**: https://aws.amazon.com/rds/
- **Azure Database for PostgreSQL**: https://azure.microsoft.com/services/postgresql/

## Next Steps

After you choose an option and install PostgreSQL, we'll:
1. Create the database
2. Update `.env.development` with credentials
3. Test the connection


