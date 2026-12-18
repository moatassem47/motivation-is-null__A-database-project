## Requirement #5 (R#5): Reports, T-SQL Queries & Relational Algebra (Batch 1 of 2)

---

### Report 1 — Low-Stock & Reorder Alert

#### 1. Business Purpose & SQL Concepts Used

Identifies products whose total on-hand stock across warehouse bins has dropped to or below their reorder threshold so procurement officers can initiate restocking. Uses `INNER JOIN`, `GROUP BY`, `SUM`, `HAVING`, and `ORDER BY`.

#### 2. T-SQL Query

```sql
USE WarehouseLogisticsDB;
GO

SELECT
    p.product_id,
    p.sku,
    p.product_name,
    p.reorder_threshold,
    SUM(s.quantity) AS total_stock
FROM PRODUCT AS p
INNER JOIN INVENTORY_STOCK AS s
    ON p.product_id = s.product_id
GROUP BY
    p.product_id,
    p.sku,
    p.product_name,
    p.reorder_threshold
HAVING SUM(s.quantity) <= p.reorder_threshold
ORDER BY total_stock ASC;

```

#### 3. Relational Algebra Expression

$$TEMP_1 \leftarrow PRODUCT \bowtie_{PRODUCT.product\_id = INVENTORY\_STOCK.product\_id} INVENTORY\_STOCK$$

$$TEMP_2 \leftarrow \rho_{TEMP_2(product\_id, sku, product\_name, reorder\_threshold, total\_stock)}\big({}_{product\_id, sku, product\_name, reorder\_threshold}\mathcal{F}_{\text{SUM } quantity}(TEMP_1)\big)$$

$$RESULT \leftarrow \sigma_{total\_stock \le reorder\_threshold}(TEMP_2)$$

#### 4. Mockup Report Output

| product_id | sku | product_name | reorder_threshold | total_stock |
| --- | --- | --- | --- | --- |
| 3 | `SKU-PHR-003` | Insulin Cold Pack Box | 40 | 25.00 |
| 1 | `SKU-ELC-001` | Industrial Barcode Scanner | 50 | 30.00 |
| 6 | `SKU-ELC-006` | Thermal Label Ribbon Pack | 20 | 12.00 |

---

### Report 2 — Warehouse Storage Capacity Summary

#### 1. Business Purpose & SQL Concepts Used

Summarizes each warehouse's overall cubic capacity alongside the number of configured zones, total zone capacity, and average zone capacity for facility planning. Uses `INNER JOIN`, `GROUP BY`, `COUNT`, `SUM`, `AVG`, and `ORDER BY`.

#### 2. T-SQL Query

```sql
USE WarehouseLogisticsDB;
GO

SELECT
    w.warehouse_id,
    w.warehouse_name,
    w.capacity_m3,
    COUNT(z.zone_code) AS total_zones,
    SUM(z.max_capacity_m3) AS total_zone_capacity,
    AVG(z.max_capacity_m3) AS avg_zone_capacity
FROM WAREHOUSE AS w
INNER JOIN WAREHOUSE_ZONE AS z
    ON w.warehouse_id = z.warehouse_id
GROUP BY
    w.warehouse_id,
    w.warehouse_name,
    w.capacity_m3
ORDER BY total_zone_capacity DESC;

```

#### 3. Relational Algebra Expression

$$TEMP_1 \leftarrow WAREHOUSE \bowtie_{WAREHOUSE.warehouse\_id = WAREHOUSE\_ZONE.warehouse\_id} WAREHOUSE\_ZONE$$

$$RESULT \leftarrow \rho_{RESULT(warehouse\_id, warehouse\_name, capacity\_m3, total\_zones, total\_zone\_capacity, avg\_zone\_capacity)}\big({}_{warehouse\_id, warehouse\_name, capacity\_m3}\mathcal{F}_{\text{COUNT } zone\_code, \text{SUM } max\_capacity\_m3, \text{AVG } max\_capacity\_m3}(TEMP_1)\big)$$

#### 4. Mockup Report Output

| warehouse_id | warehouse_name | capacity_m3 | total_zones | total_zone_capacity | avg_zone_capacity |
| --- | --- | --- | --- | --- | --- |
| 2 | Cairo Logistics Center | 20000.00 | 2 | 17000.00 | 8500.00 |
| 1 | Alexandria Central Hub | 15000.00 | 2 | 12000.00 | 6000.00 |
| 3 | Suez Port Distribution Hub | 12000.00 | 2 | 9500.00 | 4750.00 |

---

### Report 3 — Supplier Purchase Order Spending

#### 1. Business Purpose & SQL Concepts Used

Calculates total purchase orders placed and total monetary spend per supplier during 2026 to support vendor negotiations and procurement budgeting. Uses `INNER JOIN`, `WHERE` with `BETWEEN`, arithmetic `*`, `COUNT(DISTINCT ...)`, `SUM`, `GROUP BY`, and `ORDER BY`.

#### 2. T-SQL Query

```sql
USE WarehouseLogisticsDB;
GO

SELECT
    s.supplier_id,
    s.supplier_name,
    COUNT(DISTINCT po.po_id) AS total_orders,
    SUM(pl.ordered_qty * pl.unit_price) AS total_spend
FROM SUPPLIER AS s
INNER JOIN PURCHASE_ORDER AS po
    ON s.supplier_id = po.supplier_id
INNER JOIN PO_LINE_ITEM AS pl
    ON po.po_id = pl.po_id
WHERE po.order_date BETWEEN '2026-01-01T00:00:00' AND '2026-12-31T23:59:59'
GROUP BY
    s.supplier_id,
    s.supplier_name
ORDER BY total_spend DESC;

```

#### 3. Relational Algebra Expression

$$PO\_2026 \leftarrow \sigma_{order\_date \ge \text{'2026-01-01'} \land order\_date \le \text{'2026-12-31'}}(PURCHASE\_ORDER)$$

$$TEMP_1 \leftarrow (SUPPLIER \bowtie_{SUPPLIER.supplier\_id = PO\_2026.supplier\_id} PO\_2026) \bowtie_{PO\_2026.po\_id = PO\_LINE\_ITEM.po\_id} PO\_LINE\_ITEM$$

$$RESULT \leftarrow \rho_{RESULT(supplier\_id, supplier\_name, total\_orders, total\_spend)}\big({}_{supplier\_id, supplier\_name}\mathcal{F}_{\text{COUNT DISTINCT } po\_id, \text{SUM } (ordered\_qty \times unit\_price)}(TEMP_1)\big)$$

#### 4. Mockup Report Output

| supplier_id | supplier_name | total_orders | total_spend |
| --- | --- | --- | --- |
| 3 | RedSea Hardware Corp | 1 | 13000.00 |
| 1 | Delta Tech Supplies | 1 | 11050.00 |
| 2 | MedCold Pharma Dist. | 1 | 8800.00 |

---

### Report 4 — Delayed Shipments by Carrier

#### 1. Business Purpose & SQL Concepts Used

Counts dispatched shipments that departed later than their scheduled departure time per carrier to evaluate logistics partner punctuality. Uses `INNER JOIN`, `WHERE` with `IS NOT NULL` and `>`, `COUNT`, `GROUP BY`, and `ORDER BY`.

#### 2. T-SQL Query

```sql
USE WarehouseLogisticsDB;
GO

SELECT
    c.carrier_id,
    c.carrier_name,
    COUNT(sh.shipment_id) AS delayed_shipments
FROM CARRIER AS c
INNER JOIN VEHICLE AS v
    ON c.carrier_id = v.carrier_id
INNER JOIN SHIPMENT AS sh
    ON v.vehicle_id = sh.vehicle_id
WHERE sh.actual_departure IS NOT NULL
  AND sh.actual_departure > sh.scheduled_departure
GROUP BY
    c.carrier_id,
    c.carrier_name
ORDER BY delayed_shipments DESC;

```

#### 3. Relational Algebra Expression

$$DELAYED \leftarrow \sigma_{actual\_departure \neq \text{NULL} \land actual\_departure > scheduled\_departure}(SHIPMENT)$$

$$TEMP_1 \leftarrow (CARRIER \bowtie_{CARRIER.carrier\_id = VEHICLE.carrier\_id} VEHICLE) \bowtie_{VEHICLE.vehicle\_id = DELAYED.vehicle\_id} DELAYED$$

$$RESULT \leftarrow \rho_{RESULT(carrier\_id, carrier\_name, delayed\_shipments)}\big({}_{carrier\_id, carrier\_name}\mathcal{F}_{\text{COUNT } shipment\_id}(TEMP_1)\big)$$

#### 4. Mockup Report Output

| carrier_id | carrier_name | delayed_shipments |
| --- | --- | --- |
| 2 | Alexandria Cold-Link Fleet | 2 |
| 1 | Nile Express Freight | 1 |
| 3 | Delta Express Logistics | 1 |

---

### Report 5 — Employee Warehouse Assignments

#### 1. Business Purpose & SQL Concepts Used

Lists all employees alongside their assigned facility while retaining unassigned corporate or remote staff with `NULL` in `warehouse_name` for HR staffing reviews. Uses `LEFT JOIN` and `ORDER BY`.

#### 2. T-SQL Query

```sql
USE WarehouseLogisticsDB;
GO

SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    w.warehouse_name
FROM EMPLOYEE AS e
LEFT JOIN EMPLOYEE_WAREHOUSE AS ew
    ON e.employee_id = ew.employee_id
LEFT JOIN WAREHOUSE AS w
    ON ew.warehouse_id = w.warehouse_id
ORDER BY e.employee_id ASC;

```

#### 3. Relational Algebra Expression

$$TEMP_1 \leftarrow EMPLOYEE \mathbin{\text{⟕}}_{EMPLOYEE.employee\_id = EMPLOYEE\_WAREHOUSE.employee\_id} EMPLOYEE\_WAREHOUSE$$

$$TEMP_2 \leftarrow TEMP_1 \mathbin{\text{⟕}}_{TEMP_1.warehouse\_id = WAREHOUSE.warehouse\_id} WAREHOUSE$$

$$RESULT \leftarrow \pi_{employee\_id, first\_name, last\_name, warehouse\_name}(TEMP_2)$$

#### 4. Mockup Report Output

| employee_id | first_name | last_name | warehouse_name |
| --- | --- | --- | --- |
| 1 | Tariq | Hassan | Alexandria Central Hub |
| 2 | Nadia | Mansour | Alexandria Central Hub |
| 3 | Karim | El-Sayed | Cairo Logistics Center |
| 4 | Salma | Farouk | Cairo Logistics Center |
| 5 | Omar | Nabil | `NULL` |

---

### Report 6 — Slow-Moving / Unsold Stocked Products

#### 1. Business Purpose & SQL Concepts Used

Identifies products currently occupying bin inventory (`quantity > 0`) that have never appeared on any customer sales order line so managers can clear dead stock. Uses `INNER JOIN`, `WHERE`, `EXCEPT`, and `ORDER BY`.

#### 2. T-SQL Query

```sql
USE WarehouseLogisticsDB;
GO

SELECT
    p.product_id,
    p.sku,
    p.product_name
FROM PRODUCT AS p
INNER JOIN INVENTORY_STOCK AS s
    ON p.product_id = s.product_id
WHERE s.quantity > 0

EXCEPT

SELECT
    p.product_id,
    p.sku,
    p.product_name
FROM PRODUCT AS p
INNER JOIN SALES_ORDER_LINE_ITEM AS soli
    ON p.product_id = soli.product_id
ORDER BY product_id ASC;

```

#### 3. Relational Algebra Expression

$$STOCKED \leftarrow \pi_{product\_id, sku, product\_name}\big(PRODUCT \bowtie_{PRODUCT.product\_id = INVENTORY\_STOCK.product\_id} \sigma_{quantity > 0}(INVENTORY\_STOCK)\big)$$

$$SOLD \leftarrow \pi_{product\_id, sku, product\_name}(PRODUCT \bowtie_{PRODUCT.product\_id = SALES\_ORDER\_LINE\_ITEM.product\_id} SALES\_ORDER\_LINE\_ITEM)$$

$$RESULT \leftarrow STOCKED - SOLD$$

#### 4. Mockup Report Output

| product_id | sku | product_name |
| --- | --- | --- |
| 5 | `SKU-IND-005` | Legacy RFID Antenna Kit |
| 8 | `SKU-ELC-008` | Wired Serial Barcode Cradle |
| 11 | `SKU-IND-011` | Heavy-Duty Pallet Strapping Roll |

---

### Report 7 — Unified Asset Maintenance Ledger

#### 1. Business Purpose & SQL Concepts Used

Combines fleet vehicle maintenance logs and warehouse equipment maintenance logs into a single chronological ledger for facility and fleet budgeting. Uses `INNER JOIN`, column aliasing (`AS`), `UNION`, and `ORDER BY`.

#### 2. T-SQL Query

```sql
USE WarehouseLogisticsDB;
GO

SELECT
    v.license_plate AS asset_code,
    vm.service_date,
    vm.cost
FROM VEHICLE_MAINTENANCE_LOG AS vm
INNER JOIN VEHICLE AS v
    ON vm.vehicle_id = v.vehicle_id

UNION

SELECT
    eq.serial_number AS asset_code,
    em.service_date,
    em.cost
FROM EQUIPMENT_MAINTENANCE_LOG AS em
INNER JOIN WAREHOUSE_EQUIPMENT AS eq
    ON em.equipment_id = eq.equipment_id
ORDER BY service_date DESC;

```

#### 3. Relational Algebra Expression

$$VEH\_M \leftarrow \rho_{VEH\_M(asset\_code, service\_date, cost)}\big(\pi_{license\_plate, service\_date, cost}(VEHICLE\_MAINTENANCE\_LOG \bowtie_{VEHICLE\_MAINTENANCE\_LOG.vehicle\_id = VEHICLE.vehicle\_id} VEHICLE)\big)$$

$$EQUIP\_M \leftarrow \rho_{EQUIP\_M(asset\_code, service\_date, cost)}\big(\pi_{serial\_number, service\_date, cost}(EQUIPMENT\_MAINTENANCE\_LOG \bowtie_{EQUIPMENT\_MAINTENANCE\_LOG.equipment\_id = WAREHOUSE\_EQUIPMENT.equipment\_id} WAREHOUSE\_EQUIPMENT)\big)$$

$$RESULT \leftarrow VEH\_M \cup EQUIP\_M$$

#### 4. Mockup Report Output

| asset_code | service_date | cost |
| --- | --- | --- |
| `RF-EG-2025-0884` | 2026-12-01 11:30:00 | 650.00 |
| `EG-CA-7712` | 2026-11-28 10:00:00 | 4100.00 |
| `FL-EG-2024-0205` | 2026-11-11 14:00:00 | 4200.00 |
| `EG-AX-9034` | 2026-11-02 13:30:00 | 7450.00 |
| `FL-EG-2024-0101` | 2026-10-20 09:00:00 | 1850.00 |

---

### Report 8 — Problem Products with Both Returns & Stock Adjustments

#### 1. Business Purpose & SQL Concepts Used

Identifies products that appear in both customer return line items and internal manual stock adjustment logs so QA teams can prioritize root-cause audits. Uses `INNER JOIN`, `INTERSECT`, and `ORDER BY`.

#### 2. T-SQL Query

```sql
USE WarehouseLogisticsDB;
GO

SELECT
    p.product_id,
    p.sku,
    p.product_name
FROM PRODUCT AS p
INNER JOIN RMA_LINE_ITEM AS r
    ON p.product_id = r.product_id

INTERSECT

SELECT
    p.product_id,
    p.sku,
    p.product_name
FROM PRODUCT AS p
INNER JOIN INVENTORY_STOCK AS s
    ON p.product_id = s.product_id
INNER JOIN INVENTORY_ADJUSTMENT_LOG AS a
    ON s.stock_id = a.stock_id
ORDER BY product_id ASC;

```

#### 3. Relational Algebra Expression

$$RETURNED \leftarrow \pi_{product\_id, sku, product\_name}(PRODUCT \bowtie_{PRODUCT.product\_id = RMA\_LINE\_ITEM.product\_id} RMA\_LINE\_ITEM)$$

$$ADJ\_STOCK \leftarrow INVENTORY\_STOCK \bowtie_{INVENTORY\_STOCK.stock\_id = INVENTORY\_ADJUSTMENT\_LOG.stock\_id} INVENTORY\_ADJUSTMENT\_LOG$$

$$ADJUSTED \leftarrow \pi_{product\_id, sku, product\_name}(PRODUCT \bowtie_{PRODUCT.product\_id = ADJ\_STOCK.product\_id} ADJ\_STOCK)$$

$$RESULT \leftarrow RETURNED \cap ADJUSTED$$

#### 4. Mockup Report Output

| product_id | sku | product_name |
| --- | --- | --- |
| 1 | `SKU-ELC-001` | Industrial Barcode Scanner |
| 2 | `SKU-ELC-002` | Thermal Label Printer |
| 3 | `SKU-PHR-003` | Insulin Cold Pack Box |

---

### R#5 Requirements Coverage Matrix

| Report # | Title | SQL Concepts Demonstrated | RA Operators Used |
| --- | --- | --- | --- |
| **1** | Low-Stock & Reorder Alert | `INNER JOIN`, `GROUP BY`, `SUM`, `HAVING`, `ORDER BY` | $\bowtie$, $\mathcal{F}$, $\rho$, $\sigma$ |
| **2** | Warehouse Storage Capacity Summary | `INNER JOIN`, `GROUP BY`, `COUNT`, `SUM`, `AVG`, `ORDER BY` | $\bowtie$, $\mathcal{F}$, $\rho$ |
| **3** | Supplier Purchase Order Spending | `INNER JOIN`, `WHERE` (`BETWEEN`), `*`, `COUNT(DISTINCT)`, `SUM`, `GROUP BY`, `ORDER BY` | $\sigma$, $\bowtie$, $\mathcal{F}$, $\rho$ |
| **4** | Delayed Shipments by Carrier | `INNER JOIN`, `WHERE` (`IS NOT NULL`, `>`), `COUNT`, `GROUP BY`, `ORDER BY` | $\sigma$, $\bowtie$, $\mathcal{F}$, $\rho$ |
| **5** | Employee Warehouse Assignments | `LEFT JOIN`, `ORDER BY` | $\mathbin{\text{⟕}}$, $\pi$ |
| **6** | Slow-Moving / Unsold Stocked Products | `INNER JOIN`, `WHERE`, `EXCEPT`, `ORDER BY` | $\sigma$, $\bowtie$, $\pi$, $-$ |
| **7** | Unified Asset Maintenance Ledger | `INNER JOIN`, `AS`, `UNION`, `ORDER BY` | $\bowtie$, $\pi$, $\rho$, $\cup$ |
| **8** | Problem Products with Both Returns & Stock Adjustments | `INNER JOIN`, `INTERSECT`, `ORDER BY` | $\bowtie$, $\pi$, $\cap$ |