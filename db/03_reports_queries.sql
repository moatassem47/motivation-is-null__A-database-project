-- Report 1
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


-- Report 2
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


-- Report 3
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


-- Report 4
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


-- Report 5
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


-- Report 6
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


-- Report 7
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


-- Report 8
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