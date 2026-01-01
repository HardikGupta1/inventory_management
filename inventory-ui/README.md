# 🚀 Inventory Management System - Complete Setup Guide

This guide will help you set up the Inventory Management System from scratch. Follow these steps carefully.

---

## 📋 Prerequisites

Before starting, ensure you have the following installed on your system:

### Required Software

1. **Elixir** (version 1.14 or higher)
2. **Erlang** (version 24 or higher)
3. **PostgreSQL** (version 13 or higher)
4. **Node.js** (version 16 or higher)
5. **npm** or **yarn**

---

## 🔧 Installation Instructions by Operating System

### For macOS

```bash
# Install Homebrew if not already installed
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Elixir (includes Erlang)
brew install elixir

# Install PostgreSQL
brew install postgresql@15
brew services start postgresql@15

# Install Node.js
brew install node

# Verify installations
elixir --version
node --version
npm --version
psql --version
```

### For Ubuntu/Debian Linux

```bash
# Update package list
sudo apt update

# Install Erlang and Elixir
wget https://packages.erlang-solutions.com/erlang-solutions_2.0_all.deb
sudo dpkg -i erlang-solutions_2.0_all.deb
sudo apt update
sudo apt install -y esl-erlang elixir

# Install PostgreSQL
sudo apt install -y postgresql postgresql-contrib
sudo systemctl start postgresql
sudo systemctl enable postgresql

# Install Node.js
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs

# Verify installations
elixir --version
node --version
npm --version
psql --version
```

### For Windows

1. **Install Elixir:**
   - Download from: https://elixir-lang.org/install.html#windows
   - Use the Windows installer

2. **Install PostgreSQL:**
   - Download from: https://www.postgresql.org/download/windows/
   - Run the installer and remember your postgres user password

3. **Install Node.js:**
   - Download from: https://nodejs.org/
   - Use the LTS version installer

---

## 📦 Project Setup

### Step 1: Install Phoenix Framework

```bash
# Install Phoenix archive
mix local.hex --force
mix archive.install hex phx_new --force
```

### Step 2: Create Backend Project

```bash
# Create a new Phoenix API project
mix phx.new inventory_api --no-html --no-assets --binary-id

# Navigate to the project directory
cd inventory_api
```

### Step 3: Configure Database

Edit `config/dev.exs` and update the database configuration:

```elixir
config :inventory_api, InventoryApi.Repo,
  username: "postgres",        # Your PostgreSQL username
  password: "postgres",        # Your PostgreSQL password
  hostname: "localhost",
  database: "inventory_api_dev",
  stacktrace: true,
  show_sensitive_data_on_connection_error: true,
  pool_size: 10
```

### Step 4: Add CORS Support

Edit `mix.exs` and add the dependency:

```elixir
defp deps do
  [
    # ... existing dependencies ...
    {:corsica, "~> 2.1"}
  ]
end
```

Install the dependency:

```bash
mix deps.get
```

### Step 5: Configure CORS

Edit `lib/inventory_api_web/endpoint.ex` and add **before** the `plug InventoryApiWeb.Router` line:

```elixir
plug Corsica,
  origins: ["http://localhost:5173", "http://localhost:3000"],
  allow_headers: ["content-type"],
  allow_methods: ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
```

### Step 6: Create Database

```bash
mix ecto.create
```

If you get an error, ensure PostgreSQL is running:

**macOS:**
```bash
brew services start postgresql@15
```

**Linux:**
```bash
sudo systemctl start postgresql
```

**Windows:**
- Open Services and start PostgreSQL service

### Step 7: Generate Schemas and Migrations

```bash
# Generate Item schema
mix phx.gen.json Inventory Item items name:string sku:string:unique unit:string

# Generate InventoryMovement schema
mix phx.gen.json Inventory InventoryMovement inventory_movements item_id:references:items quantity:decimal movement_type:string
```

### Step 8: Update Router

Edit `lib/inventory_api_web/router.ex` and replace the `/api` scope with:

```elixir
scope "/api", InventoryApiWeb do
  pipe_through :api

  resources "/items", ItemController, except: [:new, :edit]
  get "/items/:id/movements", ItemController, :movements
  resources "/inventory_movements", InventoryMovementController, only: [:create, :index]
end
```

### Step 9: Copy Backend Files

Create/replace the following files with the provided code:

```
lib/inventory_api/inventory/item.ex
lib/inventory_api/inventory/inventory_movement.ex
lib/inventory_api/inventory.ex
lib/inventory_api_web/controllers/item_controller.ex
lib/inventory_api_web/controllers/item_json.ex
lib/inventory_api_web/controllers/inventory_movement_controller.ex
lib/inventory_api_web/controllers/inventory_movement_json.ex
```

Create test files:

```
test/inventory_api/inventory_test.exs
test/support/fixtures/inventory_fixtures.ex
```

### Step 10: Run Migrations

```bash
mix ecto.migrate
```

### Step 11: Test Backend

```bash
# Run tests
mix test

# You should see: "22 tests, 0 failures"
```

---

## ⚛️ Frontend Setup

### Step 1: Create React Project

Open a **new terminal** window and navigate to your projects directory:

```bash
# Create React + TypeScript project with Vite
npm create vite@latest inventory-ui -- --template react-ts

# Navigate to the project
cd inventory-ui
```

### Step 2: Install Dependencies

```bash
npm install
npm install axios
```

### Step 3: Configure Vite Proxy

Edit `vite.config.ts`:

```typescript
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: {
      '/api': {
        target: 'http://localhost:4000',
        changeOrigin: true,
      }
    }
  }
})
```

### Step 4: Create Project Structure

```bash
# Create components directory
mkdir src/components
```

### Step 5: Copy Frontend Files

Create/replace these files with the provided code:

```
src/types.ts
src/api.ts
src/App.tsx
src/App.css
src/components/ItemList.tsx
src/components/ItemForm.tsx
src/components/MovementForm.tsx
src/components/ItemDetail.tsx
```

### Step 6: Update Main Entry

Edit `src/main.tsx` to ensure it looks like:

```typescript
import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './App.tsx'
import './index.css'

ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
)
```

---

## 🎯 Running the Application

### Terminal 1: Start Backend

```bash
cd inventory_api
mix phx.server
```

**Expected output:**
```
[info] Running InventoryApiWeb.Endpoint with cowboy 2.10.0 at 127.0.0.1:4000 (http)
```

Backend is now running at: **http://localhost:4000**

### Terminal 2: Start Frontend

```bash
cd inventory-ui
npm run dev
```

**Expected output:**
```
VITE v5.x.x  ready in xxx ms

➜  Local:   http://localhost:5173/
```

Frontend is now running at: **http://localhost:5173**

### Open Your Browser

Navigate to: **http://localhost:5173**

---

## ✅ Verification Steps

### 1. Test Backend API

```bash
# Test items endpoint
curl http://localhost:4000/api/items

# Expected: {"data":[]}
```

### 2. Run Backend Tests

```bash
cd inventory_api
mix test
```

**Expected output:**
```
......................

Finished in 0.3 seconds
22 tests, 0 failures
```

### 3. Test Frontend

1. Open http://localhost:5173
2. Click "Create Item"
3. Fill in the form:
   - Name: "Test Widget"
   - SKU: "TEST001"
   - Unit: "pcs"
4. Click "Create Item"
5. You should see the item in the list

### 4. Test Inventory Movement

1. Click "Record Movement"
2. Select the item you just created
3. Choose "IN" movement type
4. Enter quantity: 100
5. Click "Record Movement"
6. Go back to Items List
7. Current Stock should show: 100.00

---

## 🐛 Troubleshooting

### Backend Issues

**Problem: Database connection error**

```bash
# Check PostgreSQL is running
# macOS:
brew services list | grep postgresql

# Linux:
sudo systemctl status postgresql

# Start PostgreSQL if not running
brew services start postgresql@15  # macOS
sudo systemctl start postgresql     # Linux
```

**Problem: Port 4000 already in use**

```bash
# Find and kill the process
lsof -ti:4000 | xargs kill -9

# Or change the port in config/dev.exs
```

**Problem: Mix dependencies error**

```bash
mix deps.clean --all
mix deps.get
mix deps.compile
```

### Frontend Issues

**Problem: Module not found errors**

```bash
# Delete node_modules and reinstall
rm -rf node_modules package-lock.json
npm install
```

**Problem: Port 5173 already in use**

```bash
# Kill the process
lsof -ti:5173 | xargs kill -9

# Or change port in vite.config.ts
```

**Problem: CORS errors**

- Ensure backend is running
- Check CORS configuration in `lib/inventory_api_web/endpoint.ex`
- Restart backend server

### Database Issues

**Problem: Database doesn't exist**

```bash
cd inventory_api
mix ecto.drop
mix ecto.create
mix ecto.migrate
```

**Problem: Migration errors**

```bash
# Reset database
mix ecto.reset
```

---

## 📁 Project Structure

```
inventory_api/                  # Backend (Phoenix)
├── lib/
│   ├── inventory_api/
│   │   ├── inventory/
│   │   │   ├── item.ex        # Item schema
│   │   │   └── inventory_movement.ex
│   │   └── inventory.ex       # Business logic
│   └── inventory_api_web/
│       ├── controllers/
│       │   ├── item_controller.ex
│       │   ├── item_json.ex
│       │   ├── inventory_movement_controller.ex
│       │   └── inventory_movement_json.ex
│       └── router.ex
├── test/
│   ├── inventory_api/
│   │   └── inventory_test.exs
│   └── support/
│       └── fixtures/
│           └── inventory_fixtures.ex
├── config/
│   └── dev.exs                # Database config
└── mix.exs                    # Dependencies

inventory-ui/                   # Frontend (React)
├── src/
│   ├── components/
│   │   ├── ItemList.tsx
│   │   ├── ItemForm.tsx
│   │   ├── MovementForm.tsx
│   │   └── ItemDetail.tsx
│   ├── types.ts               # TypeScript types
│   ├── api.ts                 # API client
│   ├── App.tsx                # Main component
│   ├── App.css                # Styles
│   └── main.tsx
├── vite.config.ts
└── package.json
```

---

## 🎨 Features Implemented

✅ **Items Management**
- Create items with name, SKU, and unit
- View all items with current stock
- SKU uniqueness validation

✅ **Inventory Movements**
- Record IN movements (add stock)
- Record OUT movements (remove stock)
- Record ADJUSTMENT movements (correct stock)
- Prevent negative stock

✅ **Stock Calculation**
- Dynamic calculation: Stock = sum(IN) - sum(OUT) + sum(ADJUSTMENT)
- No direct stock storage in database
- Real-time stock updates

✅ **Movement History**
- View complete movement history per item
- See movement type, quantity, and timestamp

✅ **Testing**
- 22 comprehensive backend tests
- Stock calculation tests
- Negative stock prevention tests

---

## 📝 Testing the System

### Create Test Data

1. **Create Items:**
   - Widget A (SKU: WDG001, Unit: pcs)
   - Chemical B (SKU: CHM002, Unit: litre)
   - Raw Material C (SKU: RAW003, Unit: kg)

2. **Record Movements:**
   - Widget A: IN +100
   - Widget A: OUT -25
   - Widget A: IN +50
   - Current Stock should be: 125

3. **Test Negative Stock Prevention:**
   - Try to remove 200 units from Widget A
   - Should get error: "Stock cannot be negative"

---

## 🚀 Next Steps

After successful setup, you can:

1. **Explore the API:**
   ```bash
   # Get all items
   curl http://localhost:4000/api/items
   
   # Get item by ID
   curl http://localhost:4000/api/items/{item-id}
   
   # Get movements for an item
   curl http://localhost:4000/api/items/{item-id}/movements
   ```

2. **Run tests to understand the business logic:**
   ```bash
   cd inventory_api
   mix test --trace
   ```

3. **Modify the UI** to add custom features

4. **Add more validations** in the backend

---

## 📞 Support

If you encounter issues:

1. Check the troubleshooting section above
2. Verify all prerequisites are installed correctly
3. Ensure PostgreSQL is running
4. Check that both servers are running on correct ports
5. Look at browser console and terminal logs for errors
