USE WarehouseLogisticsDB;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF EXISTS (
        SELECT 1
        FROM dbo.System_Audit_Log
        WHERE action_performed = 'SAMPLE_DATA_V1'
          AND table_affected = 'DemoSeed'
    )
    BEGIN
        PRINT 'Sample data is already present; no rows were changed.';
        COMMIT TRANSACTION;
        RETURN;
    END;

    INSERT INTO dbo.Address (address_id, street_1, street_2, city, state, postal_code, country) VALUES
        (1001, '1200 North Loop', NULL, 'Minneapolis', 'MN', '55401', 'USA'),
        (1002, '8400 River Parkway', NULL, 'Eagan', 'MN', '55121', 'USA'),
        (1003, '42 Cedar Avenue', 'Unit 3', 'Minneapolis', 'MN', '55404', 'USA'),
        (1004, '7800 Supply Way', NULL, 'Madison', 'WI', '53704', 'USA'),
        (1005, '19 Market Street', NULL, 'St. Paul', 'MN', '55101', 'USA'),
        (1006, '500 Freight Road', NULL, 'Bloomington', 'MN', '55420', 'USA'),
        (1007, '300 Commerce Drive', NULL, 'Rochester', 'MN', '55901', 'USA');

    INSERT INTO dbo.Warehouse (warehouse_id, address_id, warehouse_name, capacity_m3) VALUES
        (1001, 1001, 'North Hub', 18500),
        (1002, 1002, 'South Crossdock', 9200);

    INSERT INTO dbo.Employee (employee_id, address_id, warehouse_id, first_name, last_name, email, phone, hire_date) VALUES
        (1001, 1003, 1001, 'Morgan', 'Lee', 'morgan.lee@example.test', '6125550101', '2022-04-18'),
        (1002, 1003, 1002, 'Riley', 'Patel', 'riley.patel@example.test', '6125550102', '2023-08-07');

    INSERT INTO dbo.User_Account (user_id, employee_id, username, password_hash, is_active) VALUES
        (1001, 1001, 'mlee', 'demo-placeholder-not-for-authentication', 1),
        (1002, 1002, 'rpatel', 'demo-placeholder-not-for-authentication', 1);

    INSERT INTO dbo.Role (role_id, role_name, role_description) VALUES
        (1001, 'Operations Admin', 'Manages warehouse operations and reporting.'),
        (1002, 'Warehouse Associate', 'Records receiving, picking, and shipment activity.');

    INSERT INTO dbo.Permission (permission_id, permission_name) VALUES
        (1001, 'view_inventory'),
        (1002, 'manage_purchase_orders'),
        (1003, 'record_shipment_events');

    INSERT INTO dbo.User_Role (user_id, role_id) VALUES
        (1001, 1001),
        (1002, 1002);

    INSERT INTO dbo.Role_Permission (role_id, permission_id) VALUES
        (1001, 1001), (1001, 1002), (1001, 1003),
        (1002, 1001), (1002, 1003);

    INSERT INTO dbo.Shift_Schedule (shift_id, shift_name, start_time, end_time) VALUES
        (1001, 'Day Shift', '07:00', '15:30'),
        (1002, 'Evening Shift', '15:00', '23:30');

    INSERT INTO dbo.Employee_Shift (employee_id, shift_id) VALUES
        (1001, 1001),
        (1002, 1002);

    INSERT INTO dbo.Zone_Type (zone_type_id, type_name) VALUES
        (1001, 'Bulk Storage'),
        (1002, 'Forward Pick'),
        (1003, 'Cold Storage');

    INSERT INTO dbo.Warehouse_Zone (zone_id, warehouse_id, zone_type_id, zone_code, max_capacity_m3) VALUES
        (1001, 1001, 1001, 'N-BULK', 12000),
        (1002, 1001, 1002, 'N-PICK', 4200),
        (1003, 1002, 1001, 'S-BULK', 7000),
        (1004, 1002, 1003, 'S-COLD', 1200);

    INSERT INTO dbo.Aisle (aisle_id, zone_id, aisle_number) VALUES
        (1001, 1001, 'A-01'), (1002, 1001, 'A-02'),
        (1003, 1002, 'P-01'), (1004, 1003, 'S-01'),
        (1005, 1004, 'C-01');

    INSERT INTO dbo.Bin (bin_id, aisle_id, bin_barcode, max_weight_kg, max_volume_m3) VALUES
        (1001, 1001, 'N-A01-001', 900, 12),
        (1002, 1001, 'N-A01-002', 900, 12),
        (1003, 1002, 'N-A02-001', 700, 9),
        (1004, 1003, 'N-P01-001', 250, 3),
        (1005, 1004, 'S-S01-001', 900, 12),
        (1006, 1005, 'S-C01-001', 400, 5);

    INSERT INTO dbo.Product_Category (category_id, parent_category_id, category_name) VALUES
        (1001, NULL, 'Hardware'),
        (1002, NULL, 'Packaging'),
        (1003, NULL, 'Safety'),
        (1004, 1001, 'Fasteners'),
        (1005, 1002, 'Shipping Supplies');

    INSERT INTO dbo.Product_UOM (uom_id, uom_name, abbreviation) VALUES
        (1001, 'Each', 'ea'),
        (1002, 'Box', 'box'),
        (1003, 'Pack', 'pk');

    INSERT INTO dbo.Product (product_id, category_id, uom_id, sku, product_name, weight_kg, reorder_threshold) VALUES
        (1001, 1004, 1002, 'HW-BOLT-M8', 'M8 Hex Bolt Box', 2.40, 18),
        (1002, 1004, 1002, 'HW-NUT-M8', 'M8 Lock Nut Box', 1.10, 15),
        (1003, 1002, 1001, 'PK-BOX-M', 'Shipping Carton Medium', 0.35, 40),
        (1004, 1005, 1003, 'PK-TAPE-CLR', 'Clear Packing Tape 6-Pack', 1.20, 12),
        (1005, 1003, 1001, 'SF-GLOVE-L', 'Cut-Resistant Gloves Large', 0.18, 20),
        (1006, 1001, 1001, 'HW-DRILL-18V', 'Cordless Drill 18V', 2.85, 6);

    INSERT INTO dbo.Product_Price_History (price_history_id, product_id, effective_date, unit_price) VALUES
        (1001, 1001, '2026-10-01', 24.50),
        (1002, 1002, '2026-10-01', 16.25),
        (1003, 1003, '2026-10-01', 2.15),
        (1004, 1004, '2026-10-01', 11.80),
        (1005, 1005, '2026-10-01', 8.90),
        (1006, 1006, '2026-10-01', 129.00);

    INSERT INTO dbo.Supplier (supplier_id, address_id, supplier_name, contact_email) VALUES
        (1001, 1004, 'Lakeside Industrial Supply', 'orders@lakeside.example.test'),
        (1002, 1007, 'Midwest Packaging Co.', 'service@midwestpack.example.test');

    INSERT INTO dbo.Product_Supplier (product_id, supplier_id, supplier_sku, lead_time_days) VALUES
        (1001, 1001, 'LIS-M8HB', 5), (1002, 1001, 'LIS-M8LN', 5),
        (1006, 1001, 'LIS-CD18', 8), (1003, 1002, 'MPC-CART-M', 4),
        (1004, 1002, 'MPC-TAPE-6', 4), (1005, 1001, 'LIS-CRG-L', 6);

    INSERT INTO dbo.Inventory_Stock (stock_id, product_id, bin_id, quantity, last_counted_date) VALUES
        (1001, 1001, 1001, 84, '2026-12-15T08:00:00'),
        (1002, 1002, 1002, 11, '2026-12-15T08:10:00'),
        (1003, 1003, 1004, 126, '2026-12-15T08:20:00'),
        (1004, 1004, 1004, 9, '2026-12-15T08:30:00'),
        (1005, 1005, 1006, 32, '2026-12-14T16:00:00'),
        (1006, 1006, 1003, 4, '2026-12-14T16:15:00');

    INSERT INTO dbo.Adjustment_Reason (reason_id, reason_name, is_positive_adjustment) VALUES
        (1001, 'Cycle count correction', 1),
        (1002, 'Damaged in handling', 0);

    INSERT INTO dbo.Inventory_Adjustment_Log (adjustment_id, stock_id, reason_id, user_id, adjusted_qty, adjustment_date, remarks) VALUES
        (1001, 1001, 1001, 1001, 4, '2026-12-15T09:05:00', 'Cycle count found four additional boxes.'),
        (1002, 1004, 1002, 1002, -1, '2026-12-15T14:20:00', 'One damaged tape pack removed from stock.');

    INSERT INTO dbo.Supplier_Contract (contract_id, supplier_id, start_date, end_date, terms_file_url) VALUES
        (1001, 1001, '2026-01-01', '2026-12-31', 'sample://contracts/lakeside-2026'),
        (1002, 1002, '2026-04-01', '2027-03-31', 'sample://contracts/midwest-packaging');

    INSERT INTO dbo.Contract_Term (term_id, term_name, net_days) VALUES
        (1001, 'Net 15', 15),
        (1002, 'Net 30', 30),
        (1003, 'Due on receipt', 0);

    INSERT INTO dbo.PO_Status (po_status_id, status_name) VALUES
        (1001, 'Pending Approval'),
        (1002, 'Approved'),
        (1003, 'Received'),
        (1004, 'Cancelled');

    INSERT INTO dbo.Purchase_Order (po_id, supplier_id, warehouse_id, po_status_id, term_id, order_date, expected_delivery_date) VALUES
        (1001, 1001, 1001, 1001, 1002, '2026-12-12T09:15:00', '2026-12-22'),
        (1002, 1002, 1001, 1002, 1001, '2026-12-09T14:40:00', '2026-12-19'),
        (1003, 1001, 1002, 1003, 1002, '2026-11-25T10:00:00', '2026-12-03');

    INSERT INTO dbo.PO_Line_Item (po_line_id, po_id, product_id, ordered_qty, unit_price) VALUES
        (1001, 1001, 1001, 40, 23.75),
        (1002, 1001, 1002, 30, 15.90),
        (1003, 1002, 1003, 100, 2.05),
        (1004, 1002, 1004, 24, 11.25),
        (1005, 1003, 1005, 50, 8.50),
        (1006, 1003, 1006, 4, 124.00);

    INSERT INTO dbo.Goods_Receipt_Note (grn_id, po_id, employee_id, receipt_date) VALUES
        (1003, 1003, 1002, '2026-12-02T11:25:00');

    INSERT INTO dbo.GRN_Line_Item (grn_line_id, grn_id, po_line_id, product_id, received_qty, accepted_qty, rejected_qty) VALUES
        (1001, 1003, 1005, 1005, 50, 49, 1),
        (1002, 1003, 1006, 1006, 4, 4, 0);

    INSERT INTO dbo.Customer_Profile (customer_id, address_id, customer_name, account_created_date) VALUES
        (1001, 1005, 'Twin Cities Workshop', '2025-03-12T10:00:00'),
        (1002, 1007, 'Rochester Facilities Group', '2025-08-21T13:30:00');

    INSERT INTO dbo.Customer_Contact_Type (contact_type_id, type_name) VALUES
        (1001, 'Email'),
        (1002, 'Phone');

    INSERT INTO dbo.Customer_Contact (contact_id, customer_id, contact_type_id, contact_value, is_primary) VALUES
        (1001, 1001, 1001, 'receiving@twincities.example.test', 1),
        (1002, 1001, 1002, '6515550130', 0),
        (1003, 1002, 1001, 'purchasing@rochestergroup.example.test', 1);

    INSERT INTO dbo.Order_Status (order_status_id, status_name) VALUES
        (1001, 'Delivered'),
        (1002, 'Processing'),
        (1003, 'Cancelled');

    INSERT INTO dbo.Sales_Order (order_id, customer_id, order_status_id, order_date, target_delivery_date) VALUES
        (1001, 1001, 1001, '2026-12-04T08:45:00', '2026-12-08'),
        (1002, 1002, 1002, '2026-12-13T15:10:00', '2026-12-21');

    INSERT INTO dbo.Sales_Order_Line_Item (order_line_id, order_id, product_id, ordered_qty, unit_price_at_sale) VALUES
        (1001, 1001, 1003, 20, 3.25),
        (1002, 1001, 1004, 4, 15.75),
        (1003, 1002, 1005, 12, 12.50),
        (1004, 1002, 1006, 2, 159.00);

    INSERT INTO dbo.Invoice_Status (invoice_status_id, status_name) VALUES
        (1001, 'Paid'),
        (1002, 'Pending');

    INSERT INTO dbo.Invoice (invoice_id, order_id, customer_id, invoice_status_id, issue_date, total_amount, due_date) VALUES
        (1001, 1001, 1001, 1001, '2026-12-04T09:00:00', 128.00, '2026-12-19'),
        (1002, 1002, 1002, 1002, '2026-12-13T15:30:00', 489.00, '2027-01-12');

    INSERT INTO dbo.Payment_Method (payment_method_id, method_name) VALUES
        (1001, 'Credit Card'),
        (1002, 'ACH Transfer');

    INSERT INTO dbo.Payment_Transaction (payment_id, invoice_id, payment_method_id, transaction_date, amount_paid, reference_code) VALUES
        (1001, 1001, 1002, '2026-12-05T10:20:00', 128.00, 'DEMO-ACH-1001');

    INSERT INTO dbo.Return_Reason (return_reason_id, reason_name) VALUES
        (1001, 'Incorrect item received'),
        (1002, 'Packaging damaged');

    INSERT INTO dbo.Return_Disposition (disposition_id, disposition_name) VALUES
        (1001, 'Restock after inspection'),
        (1002, 'Vendor return');

    INSERT INTO dbo.Return_Request (rma_id, order_id, customer_id, return_reason_id, disposition_id, request_date, approval_status) VALUES
        (1001, 1001, 1001, 1002, 1001, '2026-12-09T09:30:00', 'Approved');

    INSERT INTO dbo.RMA_Line_Item (rma_line_id, rma_id, product_id, returned_qty) VALUES
        (1001, 1001, 1004, 1);

    INSERT INTO dbo.Quality_Inspection_Log (inspection_id, rma_line_id, employee_id, inspection_date, passed_inspection, inspector_notes) VALUES
        (1001, 1001, 1002, '2026-12-10T13:15:00', 1, 'Outer wrap damaged; product is unopened and suitable for restock.');

    INSERT INTO dbo.Packaging_Type (packaging_type_id, type_name) VALUES
        (1001, 'Pallet'),
        (1002, 'Carton');

    INSERT INTO dbo.Handling_Unit_Condition (condition_id, condition_name) VALUES
        (1001, 'Good'),
        (1002, 'Inspect on arrival');

    INSERT INTO dbo.Carrier (carrier_id, address_id, carrier_name, contact_phone) VALUES
        (1001, 1006, 'Northstar Freight', '9525550160'),
        (1002, 1006, 'Great Lakes Parcel', '9525550161');

    INSERT INTO dbo.Vehicle_Type (vehicle_type_id, type_name) VALUES
        (1001, 'Box Truck'),
        (1002, 'Regional Tractor');

    INSERT INTO dbo.Vehicle (vehicle_id, carrier_id, vehicle_type_id, license_plate, max_payload_kg) VALUES
        (1001, 1001, 1001, 'MN-4821-NF', 6800),
        (1002, 1001, 1002, 'MN-7315-NF', 18100),
        (1003, 1002, 1001, 'WI-2094-GL', 5200);

    INSERT INTO dbo.Route (route_id, origin_warehouse_id, destination_address_id, estimated_distance_km, estimated_duration_mins) VALUES
        (1001, 1001, 1007, 138, 105),
        (1002, 1001, 1005, 24, 35),
        (1003, 1002, 1004, 420, 300);

    INSERT INTO dbo.Route_Stop (stop_id, route_id, address_id, stop_sequence_number) VALUES
        (1001, 1001, 1005, 1),
        (1002, 1001, 1007, 2),
        (1003, 1003, 1001, 1);

    INSERT INTO dbo.Maintenance_Type (maint_type_id, type_name) VALUES
        (1001, 'Preventive Service'),
        (1002, 'Safety Inspection');

    INSERT INTO dbo.Vehicle_Maintenance_Log (vehicle_maint_id, vehicle_id, maint_type_id, service_date, odometer_reading, cost) VALUES
        (1001, 1001, 1002, '2026-11-28T08:00:00', 48210, 185.00);

    INSERT INTO dbo.Shipment_Type (shipment_type_id, type_name) VALUES
        (1001, 'Inbound Purchase Order'),
        (1002, 'Customer Delivery');

    INSERT INTO dbo.Shipment_Status (status_id, status_name) VALUES
        (1001, 'Scheduled'),
        (1002, 'In Transit'),
        (1003, 'Delivered'),
        (1004, 'Delayed');

    INSERT INTO dbo.Shipment (shipment_id, route_id, vehicle_id, shipment_type_id, current_status_id, po_id, scheduled_departure, actual_departure) VALUES
        (1001, 1001, 1002, 1001, 1002, 1002, '2026-12-16T07:30:00', '2026-12-16T07:42:00'),
        (1002, 1002, 1001, 1002, 1003, NULL, '2026-12-12T10:00:00', '2026-12-12T10:08:00'),
        (1003, 1003, 1003, 1001, 1001, 1001, '2026-12-20T06:00:00', NULL);

    INSERT INTO dbo.Handling_Unit (hu_id, packaging_type_id, condition_id, shipment_id, tracking_number, gross_weight_kg) VALUES
        (1001, 1001, 1001, 1001, 'NF-TRACK-1001', 486.50),
        (1002, 1002, 1002, 1002, 'NF-TRACK-1002', 38.20);

    INSERT INTO dbo.Handling_Unit_Item (hu_item_id, hu_id, product_id, order_line_id, packed_qty) VALUES
        (1001, 1001, 1003, NULL, 60),
        (1002, 1002, 1004, 1002, 4);

    INSERT INTO dbo.Packing_Slip (packing_slip_id, shipment_id, order_id, generated_date) VALUES
        (1001, 1002, 1001, '2026-12-12T09:30:00');

    INSERT INTO dbo.Shipment_Line_Item (line_item_id, shipment_id, product_id, shipped_qty) VALUES
        (1001, 1001, 1003, 60),
        (1002, 1001, 1004, 24),
        (1003, 1002, 1003, 20),
        (1004, 1002, 1004, 4);

    INSERT INTO dbo.Shipment_Tracking_Event (tracking_id, shipment_id, status_id, user_id, event_timestamp, location_details) VALUES
        (1001, 1001, 1001, 1001, '2026-12-16T07:30:00', 'North Hub, Minneapolis, MN'),
        (1002, 1001, 1002, 1002, '2026-12-16T12:05:00', 'I-35W weigh station, Lakeville, MN'),
        (1003, 1002, 1003, 1001, '2026-12-12T13:10:00', 'Twin Cities Workshop, St. Paul, MN');

    INSERT INTO dbo.Notification_Type (notif_type_id, type_name) VALUES
        (1001, 'Email'),
        (1002, 'In-App');

    INSERT INTO dbo.Notification_Template (template_id, template_text) VALUES
        (1001, 'Stock for {sku} is at or below its reorder point.'),
        (1002, 'Shipment {shipment_id} has a new tracking event.');

    INSERT INTO dbo.Alert_Rule_Trigger (trigger_id, template_id, trigger_name, sql_condition) VALUES
        (1001, 1001, 'Low stock threshold', 'quantity <= reorder_threshold'),
        (1002, 1002, 'Shipment status changed', 'shipment status has changed');

    INSERT INTO dbo.Alert_Log (alert_id, trigger_id, generated_date, is_resolved) VALUES
        (1001, 1001, '2026-12-15T08:35:00', 0),
        (1002, 1002, '2026-12-12T13:15:00', 1);

    INSERT INTO dbo.Alert_Recipient (recipient_id, alert_id, user_id, notif_type_id, sent_status) VALUES
        (1001, 1001, 1001, 1002, 'Delivered'),
        (1002, 1001, 1002, 1001, 'Sent'),
        (1003, 1002, 1001, 1002, 'Delivered');

    INSERT INTO dbo.Equipment_Type (equip_type_id, type_name) VALUES
        (1001, 'Forklift'),
        (1002, 'Pallet Jack');

    INSERT INTO dbo.Warehouse_Equipment (equipment_id, equip_type_id, warehouse_id, serial_number) VALUES
        (1001, 1001, 1001, 'FL-NH-0042'),
        (1002, 1002, 1001, 'PJ-NH-0118');

    INSERT INTO dbo.Equipment_Maintenance_Log (equip_maint_id, equipment_id, employee_id, maint_type_id, service_date, cost) VALUES
        (1001, 1001, 1001, 1001, '2026-12-01T07:30:00', 240.00);

    INSERT INTO dbo.Sensor_Type (sensor_type_id, type_name) VALUES
        (1001, 'Temperature'),
        (1002, 'Humidity');

    INSERT INTO dbo.Sensor_Device (sensor_id, sensor_type_id, zone_id, mac_address) VALUES
        (1001, 1001, 1004, '02:00:00:00:10:01'),
        (1002, 1002, 1004, '02:00:00:00:10:02');

    INSERT INTO dbo.Sensor_Reading_Log (reading_id, sensor_id, reading_timestamp, reading_value) VALUES
        (1001, 1001, '2026-12-16T08:00:00', 3.8000),
        (1002, 1002, '2026-12-16T08:00:00', 42.5000),
        (1003, 1001, '2026-12-16T12:00:00', 4.1000);

    INSERT INTO dbo.Report_Configuration (report_id, user_id, report_name, sql_query_string) VALUES
        (1001, 1001, 'Daily Inventory Snapshot', 'SELECT product_id, SUM(quantity) AS quantity FROM dbo.Inventory_Stock GROUP BY product_id');

    INSERT INTO dbo.KPI_Metric_Definition (metric_id, metric_name) VALUES
        (1001, 'Units on hand'),
        (1002, 'Open purchase orders'),
        (1003, 'On-time shipment rate');

    INSERT INTO dbo.KPI_Snapshot (snapshot_id, metric_id, warehouse_id, snapshot_date, metric_value) VALUES
        (1001, 1001, 1001, '2026-12-16', 266),
        (1002, 1002, 1001, '2026-12-16', 2),
        (1003, 1003, 1001, '2026-12-16', 96.5000),
        (1004, 1001, 1002, '2026-12-16', 36);

    INSERT INTO dbo.System_Audit_Log (audit_id, user_id, action_performed, table_affected, time_stamp) VALUES
        (1001, 1001, 'Created sample warehouse records', 'Warehouse', '2026-12-16T08:00:00'),
        (1002, 1002, 'Recorded sample receiving activity', 'Goods_Receipt_Note', '2026-12-16T11:30:00'),
        (1003, 1001, 'SAMPLE_DATA_V1', 'DemoSeed', '2026-12-16T12:00:00');

    COMMIT TRANSACTION;
    PRINT 'Sample data inserted successfully.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;