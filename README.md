# Fieldwork | Warehouse Logistics Console

A warehouse operations website for the SQL Server schema in `db/`. The React web client reads inventory, purchase orders, shipments, tracking activity, and alerts through a Node.js/Express API.

## Requirements

- Node.js 20 or newer and npm
- Docker Desktop (or a local SQL Server instance)

## Start SQL Server

Copy `.env.example` to `.env` and set `MSSQL_SA_PASSWORD` to a strong password (SQL Server requires upper and lower case, a number, and a symbol). Then start the database:

```powershell
docker compose up -d sqlserver
```

Create the schema in SQL Server Management Studio or Azure Data Studio, in this order:

1. Run `db/01_Create_database.sql`.
2. Run `db/02_tables.sql`.

The scripts create the database structure only; they do not insert demo records. The website displays empty states until data is entered.

To load the included placeholder records for the dashboard and related workflows, run `db/03_sample_data.sql` after creating the tables. The seed script is transactional and skips the sample dataset if it has already been applied.

## Run the website

From this directory:

```powershell
npm install
npm --prefix server install
npm --prefix web install
npm run dev
```

Open `http://localhost:5173`. The API listens on `http://localhost:4000`; `GET /api/health` reports SQL Server connectivity.

Use `npm run build` to build the web client. For a production API process, use `npm start` after installing the server dependencies.

## Configuration

The Node API loads `.env` from the project root. Available settings are documented in `.env.example`. The database credentials stay server-side and are never bundled into the browser application.

## Included views

- Overview metrics, stock totals by category, open alerts, recent shipment events, and recent purchase orders
- Inventory catalog with a live SKU, product, or category search
- Purchase order, shipment, and alert tables
- Responsive desktop and mobile layouts
