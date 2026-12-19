const path = require('node:path');
require('dotenv').config({ path: path.resolve(__dirname, '../../.env') });

const cors = require('cors');
const express = require('express');
const sql = require('mssql');

const app = express();
const port = Number(process.env.API_PORT || 4000);
let poolPromise;

const allowedOrigins = new Set([
  process.env.WEB_ORIGIN || 'http://localhost:5173',
  'http://localhost:5173',
  'http://127.0.0.1:5173'
]);

function isPrivateViteOrigin(origin) {
  try {
    const url = new URL(origin);
    const octets = url.hostname.split('.');
    if (url.protocol !== 'http:' || url.port !== '5173' || octets.length !== 4 ||
      !octets.every((octet) => /^\d{1,3}$/.test(octet) && Number(octet) <= 255)) {
      return false;
    }

    const [first, second] = octets.map(Number);
    return first === 10 || (first === 172 && second >= 16 && second <= 31) ||
      (first === 192 && second === 168);
  } catch {
    return false;
  }
}

app.use(cors({
  origin: (origin, callback) => {
    if (!origin || allowedOrigins.has(origin) || isPrivateViteOrigin(origin)) return callback(null, true);
    return callback(new Error(`Origin ${origin} is not allowed by CORS`));
  }
}));
app.use(express.json());

function getPool() {
  if (!process.env.MSSQL_SA_PASSWORD) {
    throw new Error('MSSQL_SA_PASSWORD is missing. Add it to the project .env file.');
  }

  if (!poolPromise) {
    poolPromise = sql.connect({
      server: process.env.DB_SERVER || 'localhost',
      port: Number(process.env.DB_PORT || 1433),
      user: process.env.DB_USER || 'sa',
      password: process.env.MSSQL_SA_PASSWORD,
      database: process.env.DB_NAME || 'WarehouseLogisticsDB',
      options: {
        encrypt: process.env.DB_ENCRYPT === 'true',
        trustServerCertificate: process.env.DB_TRUST_SERVER_CERTIFICATE !== 'false'
      },
      pool: { max: 10, min: 0, idleTimeoutMillis: 30000 }
    }).catch((error) => {
      poolPromise = undefined;
      throw error;
    });
  }

  return poolPromise;
}

app.get('/api/health', async (_request, response) => {
  try {
    await (await getPool()).request().query('SELECT 1 AS connected');
    response.json({ api: 'online', database: 'connected' });
  } catch (error) {
    response.status(503).json({ api: 'online', database: 'disconnected', message: error.message });
  }
});

app.get('/api/dashboard', async (_request, response) => {
  try {
    const pool = await getPool();
    const result = await pool.request().query(`
      SELECT
        (SELECT COUNT(*) FROM Product) AS skuCount,
        (SELECT COALESCE(SUM(quantity), 0) FROM Inventory_Stock) AS unitsOnHand,
        (SELECT COUNT(*) FROM Purchase_Order po JOIN PO_Status ps ON ps.po_status_id = po.po_status_id
          WHERE LOWER(ps.status_name) NOT IN ('received', 'cancelled', 'closed')) AS openPurchaseOrders,
        (SELECT COUNT(*) FROM Shipment sh JOIN Shipment_Status ss ON ss.status_id = sh.current_status_id
          WHERE LOWER(ss.status_name) NOT IN ('delivered', 'cancelled', 'returned')) AS activeShipments,
        (SELECT COUNT(*) FROM Alert_Log WHERE is_resolved = 0) AS openAlerts;

      SELECT TOP 6 pc.category_name AS category,
        COALESCE(SUM(st.quantity), 0) AS units
      FROM Product_Category pc
      LEFT JOIN Product p ON p.category_id = pc.category_id
      LEFT JOIN Inventory_Stock st ON st.product_id = p.product_id
      GROUP BY pc.category_name
      ORDER BY units DESC, pc.category_name;

      SELECT TOP 6 se.tracking_id AS id, ss.status_name AS status,
        se.location_details AS location, se.event_timestamp AS eventTime,
        CONCAT(e.first_name, ' ', e.last_name) AS employee
      FROM Shipment_Tracking_Event se
      JOIN Shipment_Status ss ON ss.status_id = se.status_id
      JOIN User_Account ua ON ua.user_id = se.user_id
      JOIN Employee e ON e.employee_id = ua.employee_id
      ORDER BY se.event_timestamp DESC;
    `);

    response.json({
      metrics: result.recordsets[0][0],
      stockByCategory: result.recordsets[1],
      activity: result.recordsets[2]
    });
  } catch (error) {
    response.status(503).json({ message: error.message });
  }
});

app.get('/api/inventory', async (request, response) => {
  try {
    const pool = await getPool();
    const result = await pool.request()
      .input('search', sql.VarChar(255), `%${request.query.search || ''}%`)
      .query(`
        SELECT p.product_id AS id, p.sku, p.product_name AS product,
          pc.category_name AS category, u.abbreviation AS unit,
          p.reorder_threshold AS reorderPoint,
          COALESCE(SUM(st.quantity), 0) AS quantity,
          STRING_AGG(CONVERT(VARCHAR(MAX), CONCAT(w.warehouse_name, ' / ', wz.zone_code, ' / ', a.aisle_number, ' / ', b.bin_barcode)), ', ') AS locations
        FROM Product p
        JOIN Product_Category pc ON pc.category_id = p.category_id
        JOIN Product_UOM u ON u.uom_id = p.uom_id
        LEFT JOIN Inventory_Stock st ON st.product_id = p.product_id
        LEFT JOIN Bin b ON b.bin_id = st.bin_id
        LEFT JOIN Aisle a ON a.aisle_id = b.aisle_id
        LEFT JOIN Warehouse_Zone wz ON wz.zone_id = a.zone_id
        LEFT JOIN Warehouse w ON w.warehouse_id = wz.warehouse_id
        WHERE p.sku LIKE @search OR p.product_name LIKE @search OR pc.category_name LIKE @search
        GROUP BY p.product_id, p.sku, p.product_name, pc.category_name,
          u.abbreviation, p.reorder_threshold
        ORDER BY p.product_name;
      `);
    response.json(result.recordset);
  } catch (error) {
    response.status(503).json({ message: error.message });
  }
});

app.get('/api/purchase-orders', async (_request, response) => {
  try {
    const result = await (await getPool()).request().query(`
      SELECT TOP 100 po.po_id AS id, s.supplier_name AS supplier,
        w.warehouse_name AS warehouse, ps.status_name AS status,
        po.order_date AS orderDate, po.expected_delivery_date AS expectedDate,
        COUNT(li.po_line_id) AS lineCount,
        COALESCE(SUM(li.ordered_qty * li.unit_price), 0) AS total
      FROM Purchase_Order po
      JOIN Supplier s ON s.supplier_id = po.supplier_id
      JOIN Warehouse w ON w.warehouse_id = po.warehouse_id
      JOIN PO_Status ps ON ps.po_status_id = po.po_status_id
      LEFT JOIN PO_Line_Item li ON li.po_id = po.po_id
      GROUP BY po.po_id, s.supplier_name, w.warehouse_name, ps.status_name,
        po.order_date, po.expected_delivery_date
      ORDER BY po.order_date DESC;
    `);
    response.json(result.recordset);
  } catch (error) {
    response.status(503).json({ message: error.message });
  }
});

app.get('/api/shipments', async (_request, response) => {
  try {
    const result = await (await getPool()).request().query(`
      SELECT TOP 100 sh.shipment_id AS id, st.type_name AS type,
        ss.status_name AS status, v.license_plate AS vehicle,
        c.carrier_name AS carrier, sh.scheduled_departure AS scheduledDeparture,
        sh.actual_departure AS actualDeparture, r.estimated_distance_km AS distanceKm
      FROM Shipment sh
      JOIN Shipment_Type st ON st.shipment_type_id = sh.shipment_type_id
      JOIN Shipment_Status ss ON ss.status_id = sh.current_status_id
      JOIN Vehicle v ON v.vehicle_id = sh.vehicle_id
      JOIN Carrier c ON c.carrier_id = v.carrier_id
      JOIN Route r ON r.route_id = sh.route_id
      ORDER BY COALESCE(sh.actual_departure, sh.scheduled_departure) DESC;
    `);
    response.json(result.recordset);
  } catch (error) {
    response.status(503).json({ message: error.message });
  }
});

app.get('/api/alerts', async (_request, response) => {
  try {
    const result = await (await getPool()).request().query(`
      SELECT TOP 100 al.alert_id AS id, art.trigger_name AS alert,
        al.generated_date AS generatedDate, al.is_resolved AS isResolved,
        COUNT(ar.recipient_id) AS recipients
      FROM Alert_Log al
      JOIN Alert_Rule_Trigger art ON art.trigger_id = al.trigger_id
      LEFT JOIN Alert_Recipient ar ON ar.alert_id = al.alert_id
      GROUP BY al.alert_id, art.trigger_name, al.generated_date, al.is_resolved
      ORDER BY al.generated_date DESC;
    `);
    response.json(result.recordset);
  } catch (error) {
    response.status(503).json({ message: error.message });
  }
});

app.listen(port, () => {
  console.log(`Warehouse API listening on http://localhost:${port}`);
});