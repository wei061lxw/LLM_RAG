# PostgreSQL Setup - Step by Step Guide

## 📋 Current Status
- ❌ PostgreSQL not installed
- ✅ Configuration files prepared
- ✅ Setup script created

## 🚀 Installation Options

### **Option 1: Install PostgreSQL Directly (Recommended for Windows)**

#### Step 1: Download PostgreSQL
1. Visit: **https://www.postgresql.org/download/windows/**
2. Click "Download the installer"
3. Download **PostgreSQL 16.x** for Windows x86-64

#### Step 2: Install PostgreSQL
1. Run the installer (`postgresql-16.x-x64.exe`)
2. Click "Next" through the setup wizard
3. **Important settings:**
   - **Installation Directory**: Keep default (`C:\Program Files\PostgreSQL\16`)
   - **Data Directory**: Keep default
   - **Password**: **SET A PASSWORD** - You'll need this! (e.g., `yourpassword123`)
     - ⚠️ **Remember this password** - we'll use it in `.env.development`
   - **Port**: Keep default (`5432`)
   - **Locale**: Keep default
   - **Components**: Install all (including pgAdmin and Stack Builder)

#### Step 3: Complete Installation
- Wait for installation to finish
- PostgreSQL service will start automatically

#### Step 4: Verify Installation
After installation, you can verify by running:
```powershell
psql --version
```

---

### **Option 2: Use Docker (Requires Docker Desktop)**

#### Step 1: Install Docker Desktop
1. Download from: **https://www.docker.com/products/docker-desktop/**
2. Install Docker Desktop
3. Start Docker Desktop

#### Step 2: Run PostgreSQL Container
After Docker Desktop is running, execute:
```powershell
docker run --name insightworks-db `
  -e POSTGRES_PASSWORD=yourpassword123 `
  -e POSTGRES_DB=langgraph_agent `
  -p 5432:5432 `
  -d postgres:16
```

Replace `yourpassword123` with your desired password.

---

### **Option 3: Use Cloud PostgreSQL (No Installation Needed)**

#### Supabase (Free Tier Available)
1. Visit: **https://supabase.com/**
2. Sign up for free account
3. Create a new project
4. Get connection details from project settings

#### Other Cloud Options
- **AWS RDS PostgreSQL**
- **Azure Database for PostgreSQL**
- **Google Cloud SQL**

---

## ⏸️ **STOP HERE - Choose Your Option**

Please choose one of the options above and let me know:
1. Which option you prefer (Direct Install / Docker / Cloud)
2. If Direct Install: What password you set for PostgreSQL
3. If Docker: What password you want to use
4. If Cloud: Connection details from your provider

---

## 📝 After Installation - What We'll Do Next

Once you've installed PostgreSQL, I'll help you:

1. **Create the database** (`langgraph_agent`)
2. **Update `.env.development`** with your credentials
3. **Test the connection**
4. **Verify everything works**

---

## 🎯 Quick Start (If You Choose Direct Install)

After installing PostgreSQL, you can run our setup script:

```powershell
.\setup-postgresql.ps1
```

This script will:
- Check if PostgreSQL is installed
- Verify the service is running
- Prompt for credentials
- Test the connection
- Create the database
- Show you what to put in `.env.development`

---

## ❓ Questions?

If you need help with any step, just let me know!


