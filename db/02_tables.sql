USE WarehouseLogisticsDB;
CREATE TABLE Address(
    address_id INT PRIMARY KEY,
    street_1 VARCHAR (255),
    street_2 VARCHAR (255),
    city VARCHAR(255),
    state VARCHAR(255),
    postal_code VARCHAR (255),
    country VARCHAR (255),
);
CREATE TABLE Warehouse(
    warehouse_id INT PRIMARY KEY,
    address_id INT NOT NULL FOREIGN KEY REFERENCES Address(address_id),
    warehouse_name VARCHAR (255),
    capacity_m3 DECIMAL
);
CREATE TABLE Employee(
    employee_id INT PRIMARY KEY,
    address_id INT NOT NULL FOREIGN KEY REFERENCES Address(address_id),
    warehouse_id INT NOT NULL FOREIGN KEY REFERENCES Warehouse(warehouse_id),
    first_name VARCHAR (255),
    last_name VARCHAR(255),
    email VARCHAR (100) UNIQUE,
    phone VARCHAR (15),
    hire_date DATE
);
CREATE TABLE User_Account(
    user_id INT PRIMARY KEY,
    employee_id INT NOT NULL FOREIGN KEY REFERENCES Employee(employee_id),
    username VARCHAR(255) UNIQUE,
    password_hash VARCHAR(255),
    is_active BIT NOT NULL
);
CREATE TABLE Role(
    role_id INT PRIMARY KEY,
    role_name VARCHAR(255) UNIQUE,
    role_description VARCHAR(500),
);
CREATE TABLE Permission(
    permission_id INT PRIMARY KEY,
     permission_name VARCHAR(100) UNIQUE
);

CREATE TABLE  User_Role(
    user_id INT NOT NULL FOREIGN KEY REFERENCES User_Account(user_id),
    role_id INT NOT NULL FOREIGN KEY REFERENCES Role(role_id),
    PRIMARY KEY (user_id, role_id)
);
CREATE TABLE Role_Permission(
    role_id INT FOREIGN KEY REFERENCES Role(role_id),
    permission_id INT FOREIGN KEY REFERENCES Permission(permission_id),
    PRIMARY KEY(role_id, permission_id)
);
CREATE TABLE Shift_Schedule(
    shift_id INT PRIMARY KEY,
    shift_name VARCHAR(255),
    start_time TIME,
    end_time TIME
);
CREATE TABLE Employee_Shift(
    employee_id INT FOREIGN KEY REFERENCES Employee(employee_id),
    shift_id INT FOREIGN KEY REFERENCES Shift_Schedule(shift_id),
    PRIMARY KEY(employee_id, shift_id)
);


CREATE TABLE Zone_Type (
    zone_type_id INT PRIMARY KEY,
    type_name VARCHAR(100) UNIQUE NOT NULL
);


CREATE TABLE Warehouse_Zone (
    zone_id INT PRIMARY KEY,
    warehouse_id INT NOT NULL FOREIGN KEY REFERENCES Warehouse(warehouse_id),
    zone_type_id INT NOT NULL FOREIGN KEY REFERENCES Zone_Type(zone_type_id),
    zone_code VARCHAR(50) NOT NULL,
    max_capacity_m3 DECIMAL(18, 2)

);


CREATE TABLE Aisle (
    aisle_id INT PRIMARY KEY,
    zone_id INT NOT NULL  FOREIGN KEY REFERENCES Warehouse_Zone(zone_id),
    aisle_number VARCHAR(50) NOT NULL
);


CREATE TABLE Bin (
    bin_id INT PRIMARY KEY,
    aisle_id INT NOT NULL FOREIGN KEY  REFERENCES Aisle(aisle_id),
    bin_barcode VARCHAR(100) UNIQUE NOT NULL,
    max_weight_kg DECIMAL(18, 2),
    max_volume_m3 DECIMAL(18, 2)
);

CREATE TABLE Product_Category (
    category_id INT PRIMARY KEY,
    parent_category_id INT NULL FOREIGN KEY REFERENCES Product_Category(category_id), --can be null if it's the parent 
    category_name VARCHAR(100) NOT NULL
);


CREATE TABLE Product_UOM (
    uom_id INT PRIMARY KEY,
    uom_name VARCHAR(100),
    abbreviation VARCHAR(20) NULL
);


CREATE TABLE Product (
    product_id INT PRIMARY KEY,
    category_id INT NOT NULL FOREIGN KEY REFERENCES Product_Category(category_id) ,
    uom_id INT NOT NULL  FOREIGN KEY REFERENCES Product_UOM(uom_id) ,
    sku VARCHAR(100) UNIQUE NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    weight_kg DECIMAL(18, 2),
    reorder_threshold INT
);

CREATE TABLE Product_Price_History (
    price_history_id INT PRIMARY KEY,
    product_id INT NOT NULL FOREIGN KEY  REFERENCES Product(product_id),
    effective_date DATETIME,
    unit_price DECIMAL(18, 2)
);

CREATE TABLE Supplier (
    supplier_id INT PRIMARY KEY,
    address_id INT NOT NULL FOREIGN KEY  REFERENCES Address(address_id),
    supplier_name VARCHAR(255) NOT NULL,
    contact_email VARCHAR(255)
);

CREATE TABLE Product_Supplier (
    product_id INT NOT NULL FOREIGN KEY  REFERENCES Product(product_id) ,
    supplier_id INT NOT NULL  FOREIGN KEY  REFERENCES Supplier(supplier_id) ,
    supplier_sku VARCHAR(100),
    lead_time_days INT,
    PRIMARY KEY (product_id, supplier_id),
);

CREATE TABLE Inventory_Stock (
    stock_id INT PRIMARY KEY,
    product_id INT NOT NULL  FOREIGN KEY REFERENCES Product(product_id),
    bin_id INT NOT NULL FOREIGN KEY  REFERENCES Bin(bin_id),
    quantity DECIMAL(18, 2) NOT NULL,
    last_counted_date DATETIME
);


CREATE TABLE Adjustment_Reason (
    reason_id INT PRIMARY KEY,
    reason_name VARCHAR(100) NOT NULL,
    is_positive_adjustment BIT NOT NULL
);

CREATE TABLE Inventory_Adjustment_Log (
    adjustment_id INT PRIMARY KEY,
    stock_id INT NOT NULL FOREIGN KEY REFERENCES Inventory_Stock(stock_id) ,
    reason_id INT NOT NULL FOREIGN KEY  REFERENCES Adjustment_Reason(reason_id) ,
    user_id INT NOT NULL  FOREIGN KEY  REFERENCES User_Account(user_id) ,
    adjusted_qty DECIMAL(18, 2) NOT NULL,
    adjustment_date DATETIME NOT NULL,
    remarks VARCHAR(500)
);

CREATE TABLE Supplier_Contract (
    contract_id INT PRIMARY KEY,
    supplier_id INT NOT NULL FOREIGN KEY REFERENCES Supplier(supplier_id),
    start_date DATE NOT NULL,
    end_date DATE,
    terms_file_url VARCHAR(500)
);


CREATE TABLE Contract_Term (
    term_id INT PRIMARY KEY,
    term_name VARCHAR(100),
    net_days INT NOT NULL
);


CREATE TABLE PO_Status (
    po_status_id INT PRIMARY KEY,
    status_name VARCHAR(50) UNIQUE NOT NULL
);

-- 27. Purchase_Order
CREATE TABLE Purchase_Order (
    po_id INT PRIMARY KEY,
    supplier_id INT NOT NULL FOREIGN KEY REFERENCES Supplier(supplier_id),
    warehouse_id INT NOT NULL FOREIGN KEY REFERENCES Warehouse(warehouse_id) ,
    po_status_id INT NOT NULL FOREIGN KEY REFERENCES PO_Status(po_status_id),
    term_id INT NOT NULL FOREIGN KEY REFERENCES Contract_Term(term_id),
    order_date DATETIME NOT NULL,
    expected_delivery_date DATE
);


CREATE TABLE PO_Line_Item (
    po_line_id INT PRIMARY KEY,
    po_id INT NOT NULL  FOREIGN KEY REFERENCES Purchase_Order(po_id),
    product_id INT NOT NULL FOREIGN KEY REFERENCES Product(product_id) ,
    ordered_qty DECIMAL(18, 2) NOT NULL,
    unit_price DECIMAL(18, 2) NOT NULL
);

CREATE TABLE Goods_Receipt_Note (
    grn_id INT PRIMARY KEY FOREIGN KEY  REFERENCES Purchase_Order(po_id),
    po_id INT UNIQUE NOT NULL,
    employee_id INT NOT NULL  FOREIGN KEY  REFERENCES Employee(employee_id),
    receipt_date DATETIME NOT NULL
);


CREATE TABLE GRN_Line_Item (
    grn_line_id INT PRIMARY KEY,
    grn_id INT NOT NULL FOREIGN KEY REFERENCES Goods_Receipt_Note(grn_id),
    po_line_id INT NOT NULL FOREIGN KEY REFERENCES PO_Line_Item(po_line_id),
    product_id INT NOT NULL FOREIGN KEY REFERENCES Product(product_id),
    received_qty DECIMAL(18, 2) NOT NULL,
    accepted_qty DECIMAL(18, 2) NOT NULL,
    rejected_qty DECIMAL(18, 2) NOT NULL
);

CREATE TABLE Customer_Profile (
    customer_id INT PRIMARY KEY,
    address_id INT NOT NULL FOREIGN KEY REFERENCES Address(address_id),
    customer_name VARCHAR(255) NOT NULL,
    account_created_date DATETIME NOT NULL
);

CREATE TABLE Customer_Contact_Type (
    contact_type_id INT PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL
);

CREATE TABLE Customer_Contact (
    contact_id INT PRIMARY KEY,
    customer_id INT NOT NULL FOREIGN KEY REFERENCES Customer_Profile(customer_id),
    contact_type_id INT NOT NULL FOREIGN KEY REFERENCES Customer_Contact_Type(contact_type_id),
    contact_value VARCHAR(255) NOT NULL,
    is_primary BIT NOT NULL
);


CREATE TABLE Order_Status (
    order_status_id INT PRIMARY KEY,
    status_name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE Sales_Order (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL FOREIGN KEY REFERENCES Customer_Profile(customer_id),
    order_status_id INT NOT NULL FOREIGN KEY REFERENCES Order_Status(order_status_id),
    order_date DATETIME NOT NULL,
    target_delivery_date DATE
);


CREATE TABLE Sales_Order_Line_Item (
    order_line_id INT PRIMARY KEY,
    order_id INT NOT NULL FOREIGN KEY REFERENCES Sales_Order(order_id),
    product_id INT NOT NULL FOREIGN KEY REFERENCES Product(product_id),
    ordered_qty DECIMAL(18, 2) NOT NULL,
    unit_price_at_sale DECIMAL(18, 2) NOT NULL
);

CREATE TABLE Invoice_Status (
    invoice_status_id INT PRIMARY KEY,
    status_name VARCHAR(50) UNIQUE NOT NULL
);


CREATE TABLE Invoice (
    invoice_id INT PRIMARY KEY,
    order_id INT UNIQUE NOT NULL FOREIGN KEY REFERENCES Sales_Order(order_id),
    customer_id INT NOT NULL FOREIGN KEY REFERENCES Customer_Profile(customer_id),
    invoice_status_id INT NOT NULL FOREIGN KEY REFERENCES Invoice_Status(invoice_status_id),
    issue_date DATETIME NOT NULL,
    total_amount DECIMAL(18, 2) NOT NULL,
    due_date DATE
);


CREATE TABLE Payment_Method (
    payment_method_id INT PRIMARY KEY,
    method_name VARCHAR(100) UNIQUE NOT NULL
);


CREATE TABLE Payment_Transaction (
    payment_id INT PRIMARY KEY,
    invoice_id INT NOT NULL FOREIGN KEY REFERENCES Invoice(invoice_id),
    payment_method_id INT NOT NULL FOREIGN KEY REFERENCES Payment_Method(payment_method_id),
    transaction_date DATETIME NOT NULL,
    amount_paid DECIMAL(18, 2) NOT NULL,
    reference_code VARCHAR(100)
);

CREATE TABLE Return_Reason (
    return_reason_id INT PRIMARY KEY,
    reason_name VARCHAR(100) NOT NULL
);


CREATE TABLE Return_Disposition (
    disposition_id INT PRIMARY KEY,
    disposition_name VARCHAR(100) NOT NULL
);


CREATE TABLE Return_Request (
    rma_id INT PRIMARY KEY,
    order_id INT NOT NULL FOREIGN KEY REFERENCES Sales_Order(order_id),
    customer_id INT NOT NULL FOREIGN KEY REFERENCES Customer_Profile(customer_id),
    return_reason_id INT NOT NULL FOREIGN KEY REFERENCES Return_Reason(return_reason_id),
    disposition_id INT NOT NULL FOREIGN KEY REFERENCES Return_Disposition(disposition_id),
    request_date DATETIME NOT NULL,
    approval_status VARCHAR(50) NOT NULL
    );


CREATE TABLE RMA_Line_Item (
    rma_line_id INT PRIMARY KEY,
    rma_id INT NOT NULL FOREIGN KEY REFERENCES Return_Request(rma_id),
    product_id INT NOT NULL FOREIGN KEY REFERENCES Product(product_id),
    returned_qty DECIMAL(18, 2) NOT NULL
);


CREATE TABLE Quality_Inspection_Log (
    inspection_id INT PRIMARY KEY,
    rma_line_id INT UNIQUE NOT NULL FOREIGN KEY REFERENCES RMA_Line_Item(rma_line_id),
    employee_id INT NOT NULL FOREIGN KEY REFERENCES Employee(employee_id),
    inspection_date DATETIME NOT NULL,
    passed_inspection BIT NOT NULL,
    inspector_notes VARCHAR(MAX)
);

CREATE TABLE Packaging_Type (
    packaging_type_id INT PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL
);


CREATE TABLE Handling_Unit_Condition (
    condition_id INT PRIMARY KEY,
    condition_name VARCHAR(100) NOT NULL
);

-- (FK to Shipment added after Table 60)
CREATE TABLE Handling_Unit (
    hu_id INT PRIMARY KEY,
    packaging_type_id INT NOT NULL FOREIGN KEY REFERENCES Packaging_Type(packaging_type_id) ,
    condition_id INT NOT NULL FOREIGN KEY REFERENCES Handling_Unit_Condition(condition_id),
    shipment_id INT NULL, 
    tracking_number VARCHAR(100) UNIQUE NOT NULL,
    gross_weight_kg DECIMAL(18, 2)
);


CREATE TABLE Handling_Unit_Item (
    hu_item_id INT PRIMARY KEY,
    hu_id INT NOT NULL FOREIGN KEY REFERENCES Handling_Unit(hu_id),
    product_id INT NOT NULL FOREIGN KEY REFERENCES Product(product_id),
    order_line_id INT NULL FOREIGN KEY REFERENCES Sales_Order_Line_Item(order_line_id),
    packed_qty DECIMAL(18, 2) NOT NULL
);

CREATE TABLE Packing_Slip (
    packing_slip_id INT PRIMARY KEY,
    shipment_id INT UNIQUE NOT NULL,
    order_id INT NULL FOREIGN KEY REFERENCES Sales_Order(order_id),
    generated_date DATETIME NOT NULL
);

CREATE TABLE Carrier (
    carrier_id INT PRIMARY KEY,
    address_id INT NOT NULL FOREIGN KEY REFERENCES Address(address_id),
    carrier_name VARCHAR(255) NOT NULL,
    contact_phone VARCHAR(50)
);

CREATE TABLE Vehicle_Type (
    vehicle_type_id INT PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL
);

CREATE TABLE Vehicle (
    vehicle_id INT PRIMARY KEY,
    carrier_id INT NOT NULL FOREIGN KEY REFERENCES Carrier(carrier_id),
    vehicle_type_id INT NOT NULL FOREIGN KEY REFERENCES Vehicle_Type(vehicle_type_id),
    license_plate VARCHAR(50) UNIQUE NOT NULL,
    max_payload_kg DECIMAL(18, 2)
);

CREATE TABLE Route (
    route_id INT PRIMARY KEY,
    origin_warehouse_id INT NOT NULL FOREIGN KEY REFERENCES Warehouse(warehouse_id),
    destination_address_id INT NOT NULL FOREIGN KEY REFERENCES Address(address_id),
    estimated_distance_km DECIMAL(18, 2),
    estimated_duration_mins INT
);

CREATE TABLE Route_Stop (
    stop_id INT PRIMARY KEY,
    route_id INT NOT NULL FOREIGN KEY REFERENCES Route(route_id),
    address_id INT NOT NULL FOREIGN KEY REFERENCES Address(address_id),
    stop_sequence_number INT NOT NULL
);


CREATE TABLE Maintenance_Type (
    maint_type_id INT PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL
);


CREATE TABLE Vehicle_Maintenance_Log (
    vehicle_maint_id INT PRIMARY KEY,
    vehicle_id INT NOT NULL FOREIGN KEY REFERENCES Vehicle(vehicle_id),
    maint_type_id INT NOT NULL FOREIGN KEY REFERENCES Maintenance_Type(maint_type_id),
    service_date DATETIME NOT NULL,
    odometer_reading INT,
    cost DECIMAL(18, 2)
);

CREATE TABLE Shipment_Type (
    shipment_type_id INT PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL
);

CREATE TABLE Shipment_Status (
    status_id INT PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL
);

CREATE TABLE Shipment (
    shipment_id INT PRIMARY KEY,
    route_id INT NOT NULL FOREIGN KEY REFERENCES Route(route_id),
    vehicle_id INT NOT NULL FOREIGN KEY REFERENCES Vehicle(vehicle_id),
    shipment_type_id INT NOT NULL FOREIGN KEY REFERENCES Shipment_Type(shipment_type_id),
    current_status_id INT NOT NULL FOREIGN KEY REFERENCES Shipment_Status(status_id),
    po_id INT NULL FOREIGN KEY REFERENCES Purchase_Order(po_id),
    scheduled_departure DATETIME,
    actual_departure DATETIME
);

ALTER TABLE Handling_Unit
ADD FOREIGN KEY (shipment_id) REFERENCES Shipment(shipment_id);

ALTER TABLE Packing_Slip
ADD FOREIGN KEY (shipment_id) REFERENCES Shipment(shipment_id);

CREATE TABLE Shipment_Line_Item (
    line_item_id INT PRIMARY KEY,
    shipment_id INT NOT NULL FOREIGN KEY REFERENCES Shipment(shipment_id),
    product_id INT NOT NULL FOREIGN KEY REFERENCES Product(product_id),
    shipped_qty DECIMAL(18, 2) NOT NULL
);

CREATE TABLE Shipment_Tracking_Event (
    tracking_id INT PRIMARY KEY,
    shipment_id INT NOT NULL FOREIGN KEY REFERENCES Shipment(shipment_id),
    status_id INT NOT NULL FOREIGN KEY REFERENCES Shipment_Status(status_id),
    user_id INT NOT NULL FOREIGN KEY REFERENCES User_Account(user_id),
    event_timestamp DATETIME NOT NULL,
    location_details VARCHAR(255)
);


CREATE TABLE Notification_Type (
    notif_type_id INT PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL
);

CREATE TABLE Notification_Template (
    template_id INT PRIMARY KEY,
    template_text VARCHAR(MAX) NOT NULL
);

CREATE TABLE Alert_Rule_Trigger (
    trigger_id INT PRIMARY KEY,
    template_id INT NOT NULL FOREIGN KEY REFERENCES Notification_Template(template_id),
    trigger_name VARCHAR(100) NOT NULL,
    sql_condition VARCHAR(MAX) NOT NULL
);


CREATE TABLE Alert_Log (
    alert_id INT PRIMARY KEY,
    trigger_id INT NOT NULL FOREIGN KEY REFERENCES Alert_Rule_Trigger(trigger_id),
    generated_date DATETIME NOT NULL,
    is_resolved BIT NOT NULL
);

CREATE TABLE Alert_Recipient (
    recipient_id INT PRIMARY KEY,
    alert_id INT NOT NULL FOREIGN KEY REFERENCES Alert_Log(alert_id),
    user_id INT NOT NULL FOREIGN KEY REFERENCES User_Account(user_id),
    notif_type_id INT NOT NULL FOREIGN KEY REFERENCES Notification_Type(notif_type_id),
    sent_status VARCHAR(50) NOT NULL
);


CREATE TABLE Equipment_Type (
    equip_type_id INT PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL
);

CREATE TABLE Warehouse_Equipment (
    equipment_id INT PRIMARY KEY,
    equip_type_id INT NOT NULL FOREIGN KEY REFERENCES Equipment_Type(equip_type_id),
    warehouse_id INT NOT NULL FOREIGN KEY REFERENCES Warehouse(warehouse_id),
    serial_number VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Equipment_Maintenance_Log (
    equip_maint_id INT PRIMARY KEY,
    equipment_id INT NOT NULL FOREIGN KEY REFERENCES Warehouse_Equipment(equipment_id),
    employee_id INT NOT NULL FOREIGN KEY REFERENCES Employee(employee_id),
    maint_type_id INT NOT NULL FOREIGN KEY REFERENCES Maintenance_Type(maint_type_id),
    service_date DATETIME NOT NULL,
    cost DECIMAL(18, 2)
);


CREATE TABLE Sensor_Type (
    sensor_type_id INT PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL
);

CREATE TABLE Sensor_Device (
    sensor_id INT PRIMARY KEY,
    sensor_type_id INT NOT NULL FOREIGN KEY REFERENCES Sensor_Type(sensor_type_id),
    zone_id INT NOT NULL FOREIGN KEY REFERENCES Warehouse_Zone(zone_id),
    mac_address VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE Sensor_Reading_Log (
    reading_id INT PRIMARY KEY,
    sensor_id INT NOT NULL FOREIGN KEY REFERENCES Sensor_Device(sensor_id),
    reading_timestamp DATETIME NOT NULL,
    reading_value DECIMAL(18, 4) NOT NULL
);

CREATE TABLE System_Audit_Log (
    audit_id INT PRIMARY KEY,
    user_id INT NULL FOREIGN KEY REFERENCES User_Account(user_id),
    action_performed VARCHAR(100) NOT NULL,
    table_affected VARCHAR(100) NOT NULL,
    time_stamp DATETIME NOT NULL
);

CREATE TABLE Report_Configuration (
    report_id INT PRIMARY KEY,
    user_id INT NOT NULL FOREIGN KEY REFERENCES User_Account(user_id),
    report_name VARCHAR(255) NOT NULL,
    sql_query_string VARCHAR(MAX) NOT NULL
);

CREATE TABLE KPI_Metric_Definition (
    metric_id INT PRIMARY KEY,
    metric_name VARCHAR(100) NOT NULL
);

CREATE TABLE KPI_Snapshot (
    snapshot_id INT PRIMARY KEY,
    metric_id INT NOT NULL FOREIGN KEY REFERENCES KPI_Metric_Definition(metric_id),
    warehouse_id INT NULL FOREIGN KEY REFERENCES Warehouse(warehouse_id),
    snapshot_date DATE NOT NULL,
    metric_value DECIMAL(18, 4) NOT NULL
);