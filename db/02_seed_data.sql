USE WarehouseLogisticsDB;
GO

-- =====================================================================
-- SUBSYSTEM 1: SECURITY, USERS & HR (9 Tables)
-- =====================================================================

-- 1. ADDRESS (15 rows: 1-2 Warehouses, 3-5 Staff, 6-8 Suppliers, 9-11 Customers, 12-15 Carriers/Routes/Stops for Batch 2)
INSERT INTO ADDRESS (address_id, street_1, street_2, city, state, postal_code, country) VALUES
(1,  'Plot 14, Borg El Arab Industrial Zone', 'Gate 2',            'Alexandria', 'Alexandria', '21934', 'Egypt'),
(2,  '10th of Ramadan Logistics Park',        'Block C',           'Cairo',      'Sharqia',    '44629', 'Egypt'),
(3,  '45 Fouad Street',                       'Apt 6',             'Alexandria', 'Alexandria', '21519', 'Egypt'),
(4,  '18 Abbas El Akkad Street',              'Floor 4',           'Cairo',      'Cairo',      '11765', 'Egypt'),
(5,  '72 Smart Village Ring Road',            'Building B12',      'Giza',       'Giza',       '12577', 'Egypt'),
(6,  '90 Industrial Tech Avenue',             'Suite 200',         'Cairo',      'Cairo',      '11835', 'Egypt'),
(7,  '12 Free Zone Boulevard',                'Cold Hub 4',        'Alexandria', 'Alexandria', '21531', 'Egypt'),
(8,  '33 Port Tawfik Logistics Way',          NULL,                'Suez',       'Suez',       '43511', 'Egypt'),
(9,  '105 El Nasr Road',                      'Commercial Tower',  'Cairo',      'Cairo',      '11759', 'Egypt'),
(10, '28 Corniche El Nil',                    'Medical Plaza',     'Alexandria', 'Alexandria', '21526', 'Egypt'),
(11, '64 El Gomhoria Street',                 'Distribution Yard', 'Assiut',     'Assiut',     '71515', 'Egypt'),
(12, '19 Cairo-Alexandria Desert Road',       'Depot 7',           'Cairo',      'Giza',       '12556', 'Egypt'),
(13, '88 Amreya Freight Terminal',            'Bay 3',             'Alexandria', 'Alexandria', '23512', 'Egypt'),
(14, '50 Delta Agricultural Highway',         'Tanta Relay Hub',   'Tanta',      'Gharbia',    '31511', 'Egypt'),
(15, '14 Damanhour Ring Road',                'Transit Station 2', 'Damanhour',  'Beheira',    '22511', 'Egypt');

-- 2. EMPLOYEE (5 staff; employee 5 is corporate HQ and omitted from EMPLOYEE_WAREHOUSE)
INSERT INTO EMPLOYEE (employee_id, first_name, last_name, email, phone, hire_date, address_id) VALUES
(1, 'Tariq',  'Hassan',   't.hassan@wlms.eg',   '+20-100-200-1001', '2024-03-15', 3),
(2, 'Nadia',  'Mansour',  'n.mansour@wlms.eg',  '+20-100-200-1002', '2024-06-01', 3),
(3, 'Karim',  'El-Sayed', 'k.elsayed@wlms.eg',  '+20-100-200-1003', '2025-01-10', 4),
(4, 'Salma',  'Farouk',   's.farouk@wlms.eg',   '+20-100-200-1004', '2025-04-20', 4),
(5, 'Omar',   'Nabil',    'o.nabil@wlms.eg',    '+20-100-200-1005', '2024-09-01', 5);

-- 3. USER_ACCOUNT
INSERT INTO USER_ACCOUNT (user_id, username, password_hash, is_active, employee_id) VALUES
(1, 'thassan',  'sha256$9f86d081884c7d659a2feaa0c55ad015', 1, 1),
(2, 'nmansour', 'sha256$4b227777d4dd1fc61c6f884f48641d02', 1, 2),
(3, 'kelsayed', 'sha256$ef2d127de37b942baad06145e54b0c61', 1, 3),
(4, 'sfarouk',  'sha256$7902699be42c8a8e46fbbb4501726517', 1, 4),
(5, 'onabil',   'sha256$2c624232cdd221771294dfbb310aca00', 1, 5);

-- 4. ROLE
INSERT INTO ROLE (role_id, role_name, description) VALUES
(1, 'Warehouse Manager',    'Oversees multi-warehouse operations, capacity, and KPIs.'),
(2, 'Inventory Clerk',      'Handles stock counts, bin transfers, and GRN verification.'),
(3, 'Dispatch Coordinator', 'Plans carrier routes, packaging, and outbound shipments.'),
(4, 'System Administrator', 'Manages RBAC security, alerts, IoT devices, and audit logs.');

-- 5. PERMISSION
INSERT INTO PERMISSION (permission_id, permission_name) VALUES
(1, 'VIEW_INVENTORY'),
(2, 'ADJUST_INVENTORY'),
(3, 'APPROVE_PURCHASE_ORDER'),
(4, 'DISPATCH_SHIPMENT'),
(5, 'MANAGE_SYSTEM_CONFIG');

-- 6. SHIFT_SCHEDULE
INSERT INTO SHIFT_SCHEDULE (shift_id, shift_name, start_time, end_time) VALUES
(1, 'Morning Shift',   '06:00:00', '14:00:00'),
(2, 'Afternoon Shift', '14:00:00', '22:00:00'),
(3, 'Night Shift',     '22:00:00', '06:00:00');

-- 7. USER_ROLE
INSERT INTO USER_ROLE (user_id, role_id) VALUES
(1, 1),
(2, 2),
(3, 2),
(4, 3),
(5, 4),
(5, 1);

-- 8. ROLE_PERMISSION
INSERT INTO ROLE_PERMISSION (role_id, permission_id) VALUES
(1, 1),
(1, 3),
(2, 1),
(2, 2),
(3, 1),
(3, 4),
(4, 1),
(4, 5);

-- 9. EMPLOYEE_SHIFT
INSERT INTO EMPLOYEE_SHIFT (employee_id, shift_id) VALUES
(1, 1),
(2, 1),
(3, 2),
(4, 2);

-- =====================================================================
-- SUBSYSTEM 2: WAREHOUSE INFRASTRUCTURE (6 Tables)
-- =====================================================================

-- 10. WAREHOUSE (unique address_id 1 and 2)
INSERT INTO WAREHOUSE (warehouse_id, warehouse_name, capacity_m3, address_id) VALUES
(1, 'Alexandria Central Hub',  15000.00, 1),
(2, 'Cairo Logistics Center',  20000.00, 2);

-- 11. ZONE_TYPE
INSERT INTO ZONE_TYPE (zone_type_id, type_name) VALUES
(1, 'General Storage'),
(2, 'Cold Storage'),
(3, 'Hazardous Materials');

-- 12. WAREHOUSE_ZONE
INSERT INTO WAREHOUSE_ZONE (warehouse_id, zone_code, max_capacity_m3, zone_type_id) VALUES
(1, 'Z-GEN1',  8000.00, 1),
(1, 'Z-COLD1', 4000.00, 2),
(2, 'Z-GEN2', 12000.00, 1),
(2, 'Z-COLD2', 5000.00, 2);

-- 13. AISLE
INSERT INTO AISLE (warehouse_id, zone_code, aisle_number) VALUES
(1, 'Z-GEN1',  'A01'),
(1, 'Z-COLD1', 'A02'),
(2, 'Z-GEN2',  'A01'),
(2, 'Z-COLD2', 'A02');

-- 14. BIN
INSERT INTO BIN (warehouse_id, zone_code, aisle_number, bin_barcode, max_weight_kg, max_volume_m3) VALUES
(1, 'Z-GEN1',  'A01', 'WH1-GEN1-A01-B01',  1000.00, 12.50),
(1, 'Z-GEN1',  'A01', 'WH1-GEN1-A01-B02',  1000.00, 12.50),
(1, 'Z-COLD1', 'A02', 'WH1-COLD1-A02-B01',  800.00, 10.00),
(2, 'Z-GEN2',  'A01', 'WH2-GEN2-A01-B01',  1200.00, 15.00),
(2, 'Z-GEN2',  'A01', 'WH2-GEN2-A01-B02',  1200.00, 15.00),
(2, 'Z-COLD2', 'A02', 'WH2-COLD2-A02-B01',  900.00, 11.00);

-- 15. EMPLOYEE_WAREHOUSE (Employee 5 intentionally omitted: optional corporate HQ staff)
INSERT INTO EMPLOYEE_WAREHOUSE (employee_id, warehouse_id) VALUES
(1, 1),
(2, 1),
(3, 2),
(4, 2);

-- =====================================================================
-- SUBSYSTEM 3: PRODUCT MASTER DATA (6 Tables)
-- =====================================================================

-- 16. PRODUCT_CATEGORY (Root categories first, then subcategories)
INSERT INTO PRODUCT_CATEGORY (category_id, category_name, parent_category_id) VALUES
(1, 'Electronics', NULL),
(2, 'Perishables', NULL);

INSERT INTO PRODUCT_CATEGORY (category_id, category_name, parent_category_id) VALUES
(3, 'Industrial Hardware',        1),
(4, 'Cold-Chain Pharmaceuticals', 2);

-- 17. PRODUCT_UOM
INSERT INTO PRODUCT_UOM (uom_id, uom_name, abbreviation) VALUES
(1, 'Unit',   'EA'),
(2, 'Box',    'BX'),
(3, 'Pallet', 'PLT');

-- 18. PRODUCT (Products 1 & 3 will be below reorder_threshold; Product 5 will have 0 sales orders)
INSERT INTO PRODUCT (product_id, sku, product_name, weight_kg, reorder_threshold, category_id, uom_id) VALUES
(1, 'SKU-ELC-001', 'Industrial Barcode Scanner', 0.45, 50, 3, 1),
(2, 'SKU-ELC-002', 'Thermal Label Printer',      2.80, 20, 3, 1),
(3, 'SKU-PHR-003', 'Insulin Cold Pack Box',      1.50, 40, 4, 2),
(4, 'SKU-PHR-004', 'Vaccine Cryo Vial Tray',     0.90, 30, 4, 2),
(5, 'SKU-IND-005', 'Legacy RFID Antenna Kit',    4.20, 10, 1, 1);

-- 19. PRODUCT_PRICE_HISTORY
INSERT INTO PRODUCT_PRICE_HISTORY (product_id, effective_date, unit_price) VALUES
(1, '2026-01-01T00:00:00', 110.00),
(1, '2026-09-01T00:00:00', 120.00),
(2, '2026-01-01T00:00:00', 250.00),
(3, '2026-01-01T00:00:00',  85.00),
(4, '2026-01-01T00:00:00', 140.00),
(5, '2026-01-01T00:00:00', 310.00);

-- 20. SUPPLIER
INSERT INTO SUPPLIER (supplier_id, supplier_name, contact_email, address_id) VALUES
(1, 'Delta Tech Supplies',       'sales@deltatech.eg',   6),
(2, 'MedCold Pharma Dist.',      'orders@medcold.eg',    7),
(3, 'RedSea Hardware Corp',      'supply@redseahw.eg',   8);

-- 21. PRODUCT_SUPPLIER
INSERT INTO PRODUCT_SUPPLIER (product_id, supplier_id, supplier_sku, lead_time_days) VALUES
(1, 1, 'DT-SCAN-99',  5),
(1, 3, 'RS-SCAN-01',  9),
(2, 1, 'DT-PRNT-42',  7),
(3, 2, 'MC-INS-10',   3),
(4, 2, 'MC-VAC-22',   4),
(5, 3, 'RS-RFID-05', 14);

-- =====================================================================
-- SUBSYSTEM 4: INVENTORY OPERATIONS (3 Tables)
-- =====================================================================

-- 22. INVENTORY_STOCK
-- Product 1 total = 30.00 (<= threshold 50 -> Low Stock)
-- Product 2 total = 65.00 (> threshold 20)
-- Product 3 total = 25.00 (<= threshold 40 -> Low Stock)
-- Product 4 total = 90.00 (> threshold 30)
-- Product 5 total = 45.00 (> threshold 10; 0 sales -> Slow-Moving/Dead Stock)
INSERT INTO INVENTORY_STOCK (stock_id, quantity, last_counted_date, product_id, warehouse_id, zone_code, aisle_number, bin_barcode) VALUES
(1, 18.00, '2026-12-01T08:00:00', 1, 1, 'Z-GEN1',  'A01', 'WH1-GEN1-A01-B01'),
(2, 12.00, '2026-12-01T08:30:00', 1, 2, 'Z-GEN2',  'A01', 'WH2-GEN2-A01-B01'),
(3, 65.00, '2026-12-02T09:00:00', 2, 1, 'Z-GEN1',  'A01', 'WH1-GEN1-A01-B02'),
(4, 15.00, '2026-12-03T07:45:00', 3, 1, 'Z-COLD1', 'A02', 'WH1-COLD1-A02-B01'),
(5, 10.00, '2026-12-03T08:15:00', 3, 2, 'Z-COLD2', 'A02', 'WH2-COLD2-A02-B01'),
(6, 90.00, '2026-12-04T10:00:00', 4, 2, 'Z-COLD2', 'A02', 'WH2-COLD2-A02-B01'),
(7, 45.00, '2026-11-28T11:00:00', 5, 2, 'Z-GEN2',  'A01', 'WH2-GEN2-A01-B02');

-- 23. ADJUSTMENT_REASON
INSERT INTO ADJUSTMENT_REASON (reason_id, reason_name, is_positive_adjustment) VALUES
(1, 'Damaged in Handling', 0),
(2, 'Cycle Count Surplus', 1),
(3, 'Shrinkage / Missing', 0);

-- 24. INVENTORY_ADJUSTMENT_LOG (Includes adjustment on stock_id=1 / product_id=1 for INTERSECT report)
INSERT INTO INVENTORY_ADJUSTMENT_LOG (adjustment_id, adjusted_qty, adjustment_date, remarks, stock_id, reason_id, user_id) VALUES
(1, -2.00, '2026-11-10T09:15:00', 'Two scanners dropped during pallet transfer.',       1, 1, 2),
(2,  5.00, '2026-11-15T14:30:00', 'Extra printer units located during cycle count.',    3, 2, 2),
(3, -3.00, '2026-11-22T11:00:00', 'Cold pack carton seal compromised during handling.', 4, 1, 3);

-- =====================================================================
-- SUBSYSTEM 5: PROCUREMENT & PURCHASING — INBOUND (7 Tables)
-- =====================================================================

-- 25. SUPPLIER_CONTRACT
INSERT INTO SUPPLIER_CONTRACT (contract_id, start_date, end_date, terms_file_url, supplier_id) VALUES
(1, '2026-01-01', '2026-12-31', 'https://docs.wlms.eg/contracts/sup1-2026.pdf', 1),
(2, '2026-01-01', '2027-06-30', 'https://docs.wlms.eg/contracts/sup2-2026.pdf', 2),
(3, '2026-03-01', '2027-02-28', 'https://docs.wlms.eg/contracts/sup3-2026.pdf', 3);

-- 26. CONTRACT_TERM
INSERT INTO CONTRACT_TERM (term_id, term_name, net_days) VALUES
(1, 'Net 30',         30),
(2, 'Net 60',         60),
(3, 'Due on Receipt',  0);

-- 27. PO_STATUS
INSERT INTO PO_STATUS (po_status_id, status_name) VALUES
(1, 'Approved'),
(2, 'Partially Received'),
(3, 'Fulfilled');

-- 28. PURCHASE_ORDER
INSERT INTO PURCHASE_ORDER (po_id, order_date, expected_delivery_date, supplier_id, warehouse_id, term_id, po_status_id) VALUES
(1, '2026-10-05T10:00:00', '2026-10-12', 1, 1, 1, 3),
(2, '2026-10-18T11:30:00', '2026-10-22', 2, 1, 1, 2),
(3, '2026-11-01T08:45:00', '2026-11-15', 3, 2, 2, 3);

-- 29. PO_LINE_ITEM
INSERT INTO PO_LINE_ITEM (po_id, po_line_id, ordered_qty, unit_price, product_id) VALUES
(1, 1, 50.00,  95.00, 1),
(1, 2, 30.00, 210.00, 2),
(2, 1, 60.00,  70.00, 3),
(2, 2, 40.00, 115.00, 4),
(3, 1, 50.00, 260.00, 5);

-- 30. GOODS_RECEIPT_NOTE (1:1 unique po_id)
INSERT INTO GOODS_RECEIPT_NOTE (grn_id, receipt_date, po_id, employee_id) VALUES
(1, '2026-10-12T09:20:00', 1, 2),
(2, '2026-10-22T13:10:00', 2, 2),
(3, '2026-11-14T15:40:00', 3, 3);

-- 31. GRN_LINE_ITEM (Lines (1,1), (2,1), and (3,1) have accepted_qty < received_qty -> rejected units)
INSERT INTO GRN_LINE_ITEM (grn_id, grn_line_id, received_qty, accepted_qty, po_id, po_line_id, product_id) VALUES
(1, 1, 50.00, 47.00, 1, 1, 1),
(1, 2, 30.00, 30.00, 1, 2, 2),
(2, 1, 55.00, 50.00, 2, 1, 3),
(2, 2, 40.00, 40.00, 2, 2, 4),
(3, 1, 50.00, 45.00, 3, 1, 5);

-- =====================================================================
-- SUBSYSTEM 6: ORDER MANAGEMENT & FULFILLMENT — OUTBOUND (10 Tables)
-- =====================================================================

-- 32. CUSTOMER_PROFILE
INSERT INTO CUSTOMER_PROFILE (customer_id, customer_name, account_created_date, address_id) VALUES
(1, 'Nile Retail Group',          '2025-06-15T10:00:00',  9),
(2, 'Alexandria Medical Clinics', '2025-09-20T12:30:00', 10),
(3, 'Upper Egypt Logistics Co',   '2026-02-10T09:00:00', 11);

-- 33. CUSTOMER_CONTACT_TYPE
INSERT INTO CUSTOMER_CONTACT_TYPE (contact_type_id, type_name) VALUES
(1, 'Email'),
(2, 'Mobile'),
(3, 'Office Phone');

-- 34. CUSTOMER_CONTACT
INSERT INTO CUSTOMER_CONTACT (customer_id, contact_id, contact_value, is_primary, contact_type_id) VALUES
(1, 1, 'orders@nileretail.eg',     1, 1),
(1, 2, '+20-100-555-0101',         0, 2),
(2, 1, 'procurement@alexmed.eg',   1, 1),
(3, 1, 'supply@upperegyptlog.eg',  1, 1);

-- 35. ORDER_STATUS
INSERT INTO ORDER_STATUS (order_status_id, status_name) VALUES
(1, 'Processing'),
(2, 'Shipped'),
(3, 'Delivered');

-- 36. SALES_ORDER (Late 2026 orders; Order 4 left uninvoiced to show optional 1:1)
INSERT INTO SALES_ORDER (order_id, order_date, target_delivery_date, customer_id, order_status_id) VALUES
(1, '2026-11-05T09:30:00', '2026-11-10', 1, 3),
(2, '2026-11-18T14:00:00', '2026-11-23', 2, 3),
(3, '2026-12-01T11:15:00', '2026-12-06', 3, 2),
(4, '2026-12-10T16:45:00', '2026-12-16', 1, 1);

-- 37. SALES_ORDER_LINE_ITEM (Product 5 intentionally excluded -> 0 sales for EXCEPT slow-moving report)
INSERT INTO SALES_ORDER_LINE_ITEM (order_id, order_line_id, ordered_qty, unit_price_at_sale, product_id) VALUES
(1, 1, 10.00, 120.00, 1),
(1, 2,  5.00, 250.00, 2),
(2, 1, 20.00,  85.00, 3),
(2, 2, 10.00, 140.00, 4),
(3, 1,  8.00, 120.00, 1),
(3, 2,  6.00, 250.00, 2),
(4, 1, 15.00,  85.00, 3);

-- 38. INVOICE_STATUS
INSERT INTO INVOICE_STATUS (invoice_status_id, status_name) VALUES
(1, 'Paid'),
(2, 'Partially Paid'),
(3, 'Unpaid');

-- 39. INVOICE (Invoice 1 Paid = 2450.00; Invoice 2 Partially Paid = 1500/3100; Invoice 3 Unpaid = 0/2460)
INSERT INTO INVOICE (invoice_id, issue_date, due_date, order_id, customer_id, invoice_status_id) VALUES
(1, '2026-11-06T08:00:00', '2026-12-06', 1, 1, 1),
(2, '2026-11-19T09:00:00', '2026-12-19', 2, 2, 2),
(3, '2026-12-02T10:00:00', '2027-01-01', 3, 3, 3);

-- 40. PAYMENT_METHOD
INSERT INTO PAYMENT_METHOD (payment_method_id, method_name) VALUES
(1, 'Bank Transfer'),
(2, 'Corporate Credit Card'),
(3, 'Certified Check');

-- 41. PAYMENT_TRANSACTION
INSERT INTO PAYMENT_TRANSACTION (payment_id, transaction_date, amount_paid, reference_code, invoice_id, payment_method_id) VALUES
(1, '2026-11-12T10:30:00', 1450.00, 'TXN-20261112-0001', 1, 1),
(2, '2026-11-20T15:00:00', 1000.00, 'TXN-20261120-0002', 1, 2),
(3, '2026-11-25T11:45:00', 1500.00, 'TXN-20261125-0003', 2, 1);

-- =====================================================================
-- SUBSYSTEM 7: RETURNS MANAGEMENT — RMA (5 Tables)
-- =====================================================================

-- 42. RETURN_REASON
INSERT INTO RETURN_REASON (return_reason_id, reason_name) VALUES
(1, 'Defective / Hardware Fault'),
(2, 'Damaged in Transit'),
(3, 'Wrong Item Shipped');

-- 43. RETURN_DISPOSITION
INSERT INTO RETURN_DISPOSITION (disposition_id, disposition_name) VALUES
(1, 'Scrap / Write-Off'),
(2, 'Refurbish / Vendor Repair'),
(3, 'Return to Sellable Stock');

-- 44. RETURN_REQUEST (Aligned with Batch 1 SALES_ORDER customer_id values)
INSERT INTO RETURN_REQUEST (rma_id, request_date, approval_status, order_id, customer_id, return_reason_id, disposition_id) VALUES
(1, '2026-11-14T10:00:00', 'Approved', 1, 1, 1, 2),
(2, '2026-11-26T13:20:00', 'Approved', 2, 2, 2, 1),
(3, '2026-12-08T09:45:00', 'Approved', 3, 3, 3, 3);

-- 45. RMA_LINE_ITEM (Includes product_id=1 and product_id=3 which also have Batch 1 adjustments)
INSERT INTO RMA_LINE_ITEM (rma_id, rma_line_id, returned_qty, product_id) VALUES
(1, 1, 2.00, 1),
(2, 1, 3.00, 3),
(3, 1, 1.00, 2);

-- 46. QUALITY_INSPECTION_LOG (RMA 1/1 for product_id=1 and RMA 2/1 for product_id=3 fail inspection -> passed_inspection = 0)
INSERT INTO QUALITY_INSPECTION_LOG (inspection_id, inspection_date, passed_inspection, inspector_notes, rma_id, rma_line_id, employee_id) VALUES
(1, '2026-11-15T11:30:00', 0, 'Laser optics misaligned on both returned scanners; route to vendor repair.', 1, 1, 2),
(2, '2026-11-27T15:00:00', 0, 'Cold-chain thermal indicator tripped; unsafe for restocking.',              2, 1, 3),
(3, '2026-12-09T10:15:00', 1, 'Unopened retail box intact; cleared for return to stock.',                    3, 1, 2);

-- =====================================================================
-- SUBSYSTEM 8: PACKAGING & HANDLING (7 Tables)
-- =====================================================================

-- 47. PACKAGING_TYPE
INSERT INTO PACKAGING_TYPE (packaging_type_id, type_name) VALUES
(1, 'Standard Euro Pallet'),
(2, 'Corrugated Carton'),
(3, 'Insulated Cold-Chain Tote');

-- 48. HANDLING_UNIT_CONDITION
INSERT INTO HANDLING_UNIT_CONDITION (condition_id, condition_name) VALUES
(1, 'Intact'),
(2, 'Minor Scuffing'),
(3, 'Damaged');

-- 49. HANDLING_UNIT (HU 4 intentionally unstaged in HANDLING_UNIT_SHIPMENT to demonstrate optional link)
INSERT INTO HANDLING_UNIT (hu_id, tracking_number, gross_weight_kg, packaging_type_id, condition_id) VALUES
(1, 'HU-TRK-2026-0001', 21.50, 1, 1),
(2, 'HU-TRK-2026-0002', 42.00, 3, 1),
(3, 'HU-TRK-2026-0003', 23.40, 2, 1),
(4, 'HU-TRK-2026-0004', 18.20, 3, 2);

-- 50. HANDLING_UNIT_ITEM (HU 4 item intentionally unlinked to a sales order line -> internal stock unit)
INSERT INTO HANDLING_UNIT_ITEM (hu_id, hu_item_id, packed_qty, product_id) VALUES
(1, 1, 10.00, 1),
(1, 2,  5.00, 2),
(2, 1, 20.00, 3),
(3, 1,  8.00, 1),
(4, 1, 12.00, 4);

-- 51. HANDLING_UNIT_ITEM_ORDER_LINE (References exact composite PKs from Batch 1 SALES_ORDER_LINE_ITEM)
INSERT INTO HANDLING_UNIT_ITEM_ORDER_LINE (hu_id, hu_item_id, order_id, order_line_id) VALUES
(1, 1, 1, 1),
(1, 2, 1, 2),
(2, 1, 2, 1),
(3, 1, 3, 1);

-- 52. PACKING_SLIP (Slip 4 intentionally unlinked to an order/shipment -> internal transfer slip)
INSERT INTO PACKING_SLIP (packing_slip_id, generated_date) VALUES
(1, '2026-11-06T06:30:00'),
(2, '2026-11-19T07:15:00'),
(3, '2026-12-02T08:00:00'),
(4, '2026-12-11T10:30:00');

-- 53. PACKING_SLIP_ORDER
INSERT INTO PACKING_SLIP_ORDER (packing_slip_id, order_id) VALUES
(1, 1),
(2, 2),
(3, 3);

-- =====================================================================
-- SUBSYSTEM 9: CARRIER & LOGISTICS (7 Tables)
-- =====================================================================

-- 54. CARRIER (Uses Batch 1 addresses 12 and 13)
INSERT INTO CARRIER (carrier_id, carrier_name, contact_phone, address_id) VALUES
(1, 'Nile Express Freight',       '+20-2-2700-4100', 12),
(2, 'Alexandria Cold-Link Fleet', '+20-3-4500-8200', 13);

-- 55. VEHICLE_TYPE
INSERT INTO VEHICLE_TYPE (vehicle_type_id, type_name) VALUES
(1, 'Dry Box Truck'),
(2, 'Refrigerated Van'),
(3, 'Heavy Flatbed Semi');

-- 56. VEHICLE
INSERT INTO VEHICLE (vehicle_id, license_plate, max_payload_kg, carrier_id, vehicle_type_id) VALUES
(1, 'EG-CA-4821',  5000.00, 1, 1),
(2, 'EG-AX-9034',  3500.00, 2, 2),
(3, 'EG-CA-7712', 12000.00, 1, 3);

-- 57. ROUTE (Origins: Warehouses 1 & 2; Destinations: Batch 1 addresses 1, 9, 10, 11)
INSERT INTO ROUTE (route_id, estimated_distance_km, estimated_duration_mins, origin_warehouse_id, destination_address_id) VALUES
(1, 220.00, 180, 1,  9),
(2,  45.00,  60, 1, 10),
(3, 385.00, 310, 2, 11),
(4, 215.00, 175, 2,  1);

-- 58. ROUTE_STOP (Intermediate waypoints using Batch 1 addresses 14 and 15)
INSERT INTO ROUTE_STOP (route_id, stop_sequence_number, address_id) VALUES
(1, 1, 15),
(1, 2, 14),
(4, 1, 14);

-- 59. MAINTENANCE_TYPE (Shared with Subsystem 12 EQUIPMENT_MAINTENANCE_LOG)
INSERT INTO MAINTENANCE_TYPE (maint_type_id, type_name) VALUES
(1, 'Preventive Maintenance'),
(2, 'Reactive Repair'),
(3, 'Safety Calibration');

-- 60. VEHICLE_MAINTENANCE_LOG (Paired with EQUIPMENT_MAINTENANCE_LOG in UNION ALL report)
INSERT INTO VEHICLE_MAINTENANCE_LOG (vehicle_maint_id, service_date, odometer_reading, cost, vehicle_id, maint_type_id) VALUES
(1, '2026-10-15T08:00:00', 48500, 3200.00, 1, 1),
(2, '2026-11-02T13:30:00', 61200, 7450.00, 2, 2),
(3, '2026-11-28T10:00:00', 92400, 4100.00, 3, 1);

-- =====================================================================
-- SUBSYSTEM 10: SHIPPING & TRACKING (8 Tables)
-- =====================================================================

-- 61. SHIPMENT_TYPE
INSERT INTO SHIPMENT_TYPE (shipment_type_id, type_name) VALUES
(1, 'Inbound'),
(2, 'Outbound'),
(3, 'Internal Transfer');

-- 62. SHIPMENT_STATUS
INSERT INTO SHIPMENT_STATUS (status_id, status_name) VALUES
(1, 'Scheduled'),
(2, 'Loading'),
(3, 'In-Transit'),
(4, 'Delayed'),
(5, 'Delivered');

-- 63. SHIPMENT
-- Shipment 1 (Inbound,  PO 1):    On-Time  (actual 07:50 <= scheduled 08:00)
-- Shipment 2 (Inbound,  PO 2):    Delayed  (actual 11:30 >  scheduled 09:00, +150 mins)
-- Shipment 3 (Outbound, Order 1): On-Time  (actual 06:55 <= scheduled 07:00)
-- Shipment 4 (Outbound, Order 2): Delayed  (actual 10:15 >  scheduled 08:00, +135 mins)
-- Shipment 5 (Outbound, Order 3): Delayed  (actual 12:45 >  scheduled 09:00, +225 mins)
INSERT INTO SHIPMENT (shipment_id, scheduled_departure, actual_departure, route_id, vehicle_id, shipment_type_id, current_status_id) VALUES
(1, '2026-10-11T08:00:00', '2026-10-11T07:50:00', 4, 3, 1, 5),
(2, '2026-10-21T09:00:00', '2026-10-21T11:30:00', 2, 2, 1, 5),
(3, '2026-11-06T07:00:00', '2026-11-06T06:55:00', 1, 1, 2, 5),
(4, '2026-11-19T08:00:00', '2026-11-19T10:15:00', 2, 2, 2, 5),
(5, '2026-12-02T09:00:00', '2026-12-02T12:45:00', 3, 1, 2, 3);

-- 64. SHIPMENT_PO (Links Inbound shipments 1 and 2 to Batch 1 Purchase Orders 1 and 2)
INSERT INTO SHIPMENT_PO (shipment_id, po_id) VALUES
(1, 1),
(2, 2);

-- 65. HANDLING_UNIT_SHIPMENT (Links Outbound HUs 1-3 to Outbound Shipments 3-5)
INSERT INTO HANDLING_UNIT_SHIPMENT (hu_id, shipment_id) VALUES
(1, 3),
(2, 4),
(3, 5);

-- 66. SHIPMENT_PACKING_SLIP (Unique 1:1 linkage between Packing Slips 1-3 and Shipments 3-5)
INSERT INTO SHIPMENT_PACKING_SLIP (packing_slip_id, shipment_id) VALUES
(1, 3),
(2, 4),
(3, 5);

-- 67. SHIPMENT_LINE_ITEM
INSERT INTO SHIPMENT_LINE_ITEM (shipment_id, line_item_id, shipped_qty, product_id) VALUES
(1, 1, 50.00, 1),
(1, 2, 30.00, 2),
(2, 1, 55.00, 3),
(3, 1, 10.00, 1),
(3, 2,  5.00, 2),
(4, 1, 20.00, 3),
(5, 1,  8.00, 1);

-- 68. SHIPMENT_TRACKING_EVENT
INSERT INTO SHIPMENT_TRACKING_EVENT (shipment_id, tracking_id, event_timestamp, location_details, status_id, user_id) VALUES
(3, 1, '2026-11-06T06:55:00', 'Departed Alexandria Central Hub Gate 2',   3, 4),
(3, 2, '2026-11-06T10:05:00', 'Delivered to Nile Retail Group Cairo',     5, 4),
(4, 1, '2026-11-19T08:30:00', 'Cold van reefer pre-cooling delay at bay', 4, 4),
(4, 2, '2026-11-19T11:20:00', 'Delivered to Alexandria Medical Clinics',  5, 4),
(5, 1, '2026-12-02T12:45:00', 'Departed Cairo Logistics Center late',     4, 4),
(5, 2, '2026-12-02T15:10:00', 'Passing Beni Suef highway checkpoint',     3, 4);

-- =====================================================================
-- SUBSYSTEM 11: ALERTS & NOTIFICATIONS (5 Tables)
-- =====================================================================

-- 69. NOTIFICATION_TYPE
INSERT INTO NOTIFICATION_TYPE (notif_type_id, type_name) VALUES
(1, 'Email'),
(2, 'SMS'),
(3, 'In-App Dashboard');

-- 70. NOTIFICATION_TEMPLATE
INSERT INTO NOTIFICATION_TEMPLATE (template_id, template_text) VALUES
(1, 'ALERT: Product SKU stock level has fallen at or below its configured reorder threshold.'),
(2, 'CRITICAL: Cold Storage zone temperature sensor reading exceeded 8.0 C compliance ceiling.'),
(3, 'DISPATCH NOTICE: Outbound shipment departure exceeded scheduled window by more than 60 minutes.');

-- 71. ALERT_RULE_TRIGGER
INSERT INTO ALERT_RULE_TRIGGER (trigger_id, trigger_name, sql_condition, template_id) VALUES
(1, 'Low Stock Reorder Trigger',      'SUM(INVENTORY_STOCK.quantity) <= PRODUCT.reorder_threshold', 1),
(2, 'Cold Chain Temperature Breach',  'SENSOR_READING_LOG.reading_value > 8.00',                    2),
(3, 'Shipment Departure Delay Alert', 'DATEDIFF(MINUTE, scheduled_departure, actual_departure) > 60', 3);

-- 72. ALERT_LOG (Alert 1 resolved = 1; Alerts 2 & 3 unresolved = 0)
INSERT INTO ALERT_LOG (alert_id, generated_date, is_resolved, trigger_id) VALUES
(1, '2026-11-19T10:20:00', 1, 3),
(2, '2026-12-03T08:25:00', 0, 1),
(3, '2026-12-05T14:10:00', 0, 2);

-- 73. ALERT_RECIPIENT
INSERT INTO ALERT_RECIPIENT (alert_id, recipient_id, sent_status, user_id, notif_type_id) VALUES
(1, 1, 'Delivered', 4, 3),
(2, 1, 'Delivered', 1, 1),
(2, 2, 'Delivered', 2, 3),
(3, 1, 'Sent',      1, 2),
(3, 2, 'Delivered', 5, 1);

-- =====================================================================
-- SUBSYSTEM 12: EQUIPMENT & IOT SENSORS (6 Tables)
-- =====================================================================

-- 74. EQUIPMENT_TYPE
INSERT INTO EQUIPMENT_TYPE (equip_type_id, type_name) VALUES
(1, 'Electric Forklift'),
(2, 'Pallet Jack'),
(3, 'Handheld RFID Scanner');

-- 75. WAREHOUSE_EQUIPMENT
INSERT INTO WAREHOUSE_EQUIPMENT (equipment_id, serial_number, equip_type_id, warehouse_id) VALUES
(1, 'FL-EG-2024-0101', 1, 1),
(2, 'FL-EG-2024-0205', 1, 2),
(3, 'PJ-EG-2025-0312', 2, 1),
(4, 'RF-EG-2025-0884', 3, 2);

-- 76. EQUIPMENT_MAINTENANCE_LOG (References MAINTENANCE_TYPE from Subsystem 9; paired in UNION ALL report)
INSERT INTO EQUIPMENT_MAINTENANCE_LOG (equip_maint_id, service_date, cost, equipment_id, employee_id, maint_type_id) VALUES
(1, '2026-10-20T09:00:00', 1850.00, 1, 1, 1),
(2, '2026-11-11T14:00:00', 4200.00, 2, 3, 2),
(3, '2026-12-01T11:30:00',  650.00, 4, 4, 3);

-- 77. SENSOR_TYPE
INSERT INTO SENSOR_TYPE (sensor_type_id, type_name) VALUES
(1, 'Temperature Sensor (C)'),
(2, 'Relative Humidity Sensor (%)');

-- 78. SENSOR_DEVICE (Exact composite FK tuples from Batch 1 WAREHOUSE_ZONE)
INSERT INTO SENSOR_DEVICE (sensor_id, mac_address, sensor_type_id, warehouse_id, zone_code) VALUES
(1, 'AA:BB:CC:01:10:01', 1, 1, 'Z-COLD1'),
(2, 'AA:BB:CC:01:10:02', 2, 1, 'Z-COLD1'),
(3, 'AA:BB:CC:02:20:01', 1, 2, 'Z-COLD2'),
(4, 'AA:BB:CC:01:30:01', 1, 1, 'Z-GEN1');

-- 79. SENSOR_READING_LOG (Includes 9.40 C cold-chain breach on Sensor 1 matching Alert 3)
INSERT INTO SENSOR_READING_LOG (sensor_id, reading_id, reading_timestamp, reading_value) VALUES
(1, 1, '2026-12-05T12:00:00',  4.20),
(1, 2, '2026-12-05T14:05:00',  9.40),
(2, 1, '2026-12-05T14:05:00', 54.50),
(3, 1, '2026-12-05T14:05:00',  3.80),
(4, 1, '2026-12-05T14:05:00', 22.10);

-- =====================================================================
-- SUBSYSTEM 13: ANALYTICS & AUDITING (6 Tables)
-- =====================================================================

-- 80. SYSTEM_AUDIT_LOG (audit_id = 4 omitted from SYSTEM_AUDIT_LOG_USER -> automated background job)
INSERT INTO SYSTEM_AUDIT_LOG (audit_id, action_performed, table_affected, [timestamp]) VALUES
(1, 'INSERT', 'INVENTORY_ADJUSTMENT_LOG', '2026-11-10T09:15:05'),
(2, 'UPDATE', 'PURCHASE_ORDER',           '2026-11-14T15:42:00'),
(3, 'INSERT', 'QUALITY_INSPECTION_LOG',   '2026-11-15T11:31:00'),
(4, 'INSERT', 'ALERT_LOG',                '2026-12-05T14:10:01');

-- 81. SYSTEM_AUDIT_LOG_USER (Only user-initiated audits 1-3; audit 4 is automated system task)
INSERT INTO SYSTEM_AUDIT_LOG_USER (audit_id, user_id) VALUES
(1, 2),
(2, 3),
(3, 2);

-- 82. REPORT_CONFIGURATION
INSERT INTO REPORT_CONFIGURATION (report_id, report_name, sql_query_string, user_id) VALUES
(1, 'Daily Low-Stock Replenishment Monitor',  'SELECT p.sku, SUM(s.quantity) AS total_qty FROM PRODUCT p JOIN INVENTORY_STOCK s ON p.product_id = s.product_id GROUP BY p.sku, p.reorder_threshold HAVING SUM(s.quantity) <= p.reorder_threshold;', 1),
(2, 'Unresolved Operational Exceptions Feed', 'SELECT a.alert_id, t.trigger_name, a.generated_date FROM ALERT_LOG a JOIN ALERT_RULE_TRIGGER t ON a.trigger_id = t.trigger_id WHERE a.is_resolved = 0;', 5);

-- 83. KPI_METRIC_DEFINITION
INSERT INTO KPI_METRIC_DEFINITION (metric_id, metric_name) VALUES
(1, 'Warehouse Space Utilization (%)'),
(2, 'On-Time Dispatch Rate (%)'),
(3, 'Order Accuracy Rate (%)');

-- 84. KPI_SNAPSHOT (snapshot_id = 4 omitted from KPI_SNAPSHOT_WAREHOUSE -> enterprise-wide KPI)
INSERT INTO KPI_SNAPSHOT (snapshot_id, snapshot_date, metric_value, metric_id) VALUES
(1, '2026-12-01', 78.50, 1),
(2, '2026-12-01', 82.40, 1),
(3, '2026-12-01', 66.70, 2),
(4, '2026-12-01', 96.20, 3);

-- 85. KPI_SNAPSHOT_WAREHOUSE (Facility-scoped snapshots 1-3; snapshot 4 is company-wide)
INSERT INTO KPI_SNAPSHOT_WAREHOUSE (snapshot_id, warehouse_id) VALUES
(1, 1),
(2, 2),
(3, 1);
GO