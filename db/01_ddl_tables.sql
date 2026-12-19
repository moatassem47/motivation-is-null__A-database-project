USE WarehouseLogisticsDB;
GO

-- =====================================================================
-- SUBSYSTEM 1: SECURITY, USERS & HR (9 Tables)
-- =====================================================================

CREATE TABLE ADDRESS (
    address_id  INT          NOT NULL,
    street_1    VARCHAR(255) NOT NULL,
    street_2    VARCHAR(255) NULL,
    city        VARCHAR(100) NOT NULL,
    state       VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20)  NOT NULL,
    country     VARCHAR(100) NOT NULL,
    CONSTRAINT PK_ADDRESS PRIMARY KEY (address_id)
);

CREATE TABLE EMPLOYEE (
    employee_id INT          NOT NULL,
    first_name  VARCHAR(100) NOT NULL,
    last_name   VARCHAR(100) NOT NULL,
    email       VARCHAR(255) NOT NULL,
    phone       VARCHAR(20)  NOT NULL,
    hire_date   DATE         NOT NULL,
    address_id  INT          NOT NULL,
    CONSTRAINT PK_EMPLOYEE         PRIMARY KEY (employee_id),
    CONSTRAINT UQ_EMPLOYEE_EMAIL   UNIQUE (email),
    CONSTRAINT FK_EMPLOYEE_ADDRESS FOREIGN KEY (address_id)
        REFERENCES ADDRESS (address_id)
);

CREATE TABLE USER_ACCOUNT (
    user_id       INT          NOT NULL,
    username      VARCHAR(50)  NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    is_active     BIT          NOT NULL CONSTRAINT DF_USER_ACCOUNT_IS_ACTIVE DEFAULT 1,
    employee_id   INT          NOT NULL,
    CONSTRAINT PK_USER_ACCOUNT          PRIMARY KEY (user_id),
    CONSTRAINT UQ_USER_ACCOUNT_USERNAME UNIQUE (username),
    CONSTRAINT UQ_USER_ACCOUNT_EMPLOYEE UNIQUE (employee_id),
    CONSTRAINT FK_USER_ACCOUNT_EMPLOYEE FOREIGN KEY (employee_id)
        REFERENCES EMPLOYEE (employee_id)
);

CREATE TABLE ROLE (
    role_id     INT          NOT NULL,
    role_name   VARCHAR(50)  NOT NULL,
    description VARCHAR(255) NULL,
    CONSTRAINT PK_ROLE      PRIMARY KEY (role_id),
    CONSTRAINT UQ_ROLE_NAME UNIQUE (role_name)
);

CREATE TABLE PERMISSION (
    permission_id   INT         NOT NULL,
    permission_name VARCHAR(50) NOT NULL,
    CONSTRAINT PK_PERMISSION      PRIMARY KEY (permission_id),
    CONSTRAINT UQ_PERMISSION_NAME UNIQUE (permission_name)
);

CREATE TABLE SHIFT_SCHEDULE (
    shift_id   INT         NOT NULL,
    shift_name VARCHAR(50) NOT NULL,
    start_time TIME        NOT NULL,
    end_time   TIME        NOT NULL,
    CONSTRAINT PK_SHIFT_SCHEDULE       PRIMARY KEY (shift_id),
    CONSTRAINT CK_SHIFT_SCHEDULE_TIMES CHECK (start_time <> end_time)
);

CREATE TABLE USER_ROLE (
    user_id INT NOT NULL,
    role_id INT NOT NULL,
    CONSTRAINT PK_USER_ROLE      PRIMARY KEY (user_id, role_id),
    CONSTRAINT FK_USER_ROLE_USER FOREIGN KEY (user_id)
        REFERENCES USER_ACCOUNT (user_id),
    CONSTRAINT FK_USER_ROLE_ROLE FOREIGN KEY (role_id)
        REFERENCES ROLE (role_id)
);

CREATE TABLE ROLE_PERMISSION (
    role_id       INT NOT NULL,
    permission_id INT NOT NULL,
    CONSTRAINT PK_ROLE_PERMISSION            PRIMARY KEY (role_id, permission_id),
    CONSTRAINT FK_ROLE_PERMISSION_ROLE       FOREIGN KEY (role_id)
        REFERENCES ROLE (role_id),
    CONSTRAINT FK_ROLE_PERMISSION_PERMISSION FOREIGN KEY (permission_id)
        REFERENCES PERMISSION (permission_id)
);

CREATE TABLE EMPLOYEE_SHIFT (
    employee_id INT NOT NULL,
    shift_id    INT NOT NULL,
    CONSTRAINT PK_EMPLOYEE_SHIFT          PRIMARY KEY (employee_id, shift_id),
    CONSTRAINT FK_EMPLOYEE_SHIFT_EMPLOYEE FOREIGN KEY (employee_id)
        REFERENCES EMPLOYEE (employee_id),
    CONSTRAINT FK_EMPLOYEE_SHIFT_SHIFT    FOREIGN KEY (shift_id)
        REFERENCES SHIFT_SCHEDULE (shift_id)
);

-- =====================================================================
-- SUBSYSTEM 2: WAREHOUSE INFRASTRUCTURE (6 Tables)
-- =====================================================================

CREATE TABLE WAREHOUSE (
    warehouse_id   INT           NOT NULL,
    warehouse_name VARCHAR(100)  NOT NULL,
    capacity_m3    DECIMAL(10,2) NOT NULL,
    address_id     INT           NOT NULL,
    CONSTRAINT PK_WAREHOUSE          PRIMARY KEY (warehouse_id),
    CONSTRAINT UQ_WAREHOUSE_ADDRESS  UNIQUE (address_id),
    CONSTRAINT FK_WAREHOUSE_ADDRESS  FOREIGN KEY (address_id)
        REFERENCES ADDRESS (address_id),
    CONSTRAINT CK_WAREHOUSE_CAPACITY CHECK (capacity_m3 > 0)
);

CREATE TABLE ZONE_TYPE (
    zone_type_id INT         NOT NULL,
    type_name    VARCHAR(50) NOT NULL,
    CONSTRAINT PK_ZONE_TYPE      PRIMARY KEY (zone_type_id),
    CONSTRAINT UQ_ZONE_TYPE_NAME UNIQUE (type_name)
);

CREATE TABLE WAREHOUSE_ZONE (
    warehouse_id    INT           NOT NULL,
    zone_code       VARCHAR(20)   NOT NULL,
    max_capacity_m3 DECIMAL(10,2) NOT NULL,
    zone_type_id    INT           NOT NULL,
    CONSTRAINT PK_WAREHOUSE_ZONE           PRIMARY KEY (warehouse_id, zone_code),
    CONSTRAINT FK_WAREHOUSE_ZONE_WAREHOUSE FOREIGN KEY (warehouse_id)
        REFERENCES WAREHOUSE (warehouse_id),
    CONSTRAINT FK_WAREHOUSE_ZONE_TYPE      FOREIGN KEY (zone_type_id)
        REFERENCES ZONE_TYPE (zone_type_id),
    CONSTRAINT CK_WAREHOUSE_ZONE_CAPACITY  CHECK (max_capacity_m3 > 0)
);

CREATE TABLE AISLE (
    warehouse_id INT         NOT NULL,
    zone_code    VARCHAR(20) NOT NULL,
    aisle_number VARCHAR(10) NOT NULL,
    CONSTRAINT PK_AISLE                PRIMARY KEY (warehouse_id, zone_code, aisle_number),
    CONSTRAINT FK_AISLE_WAREHOUSE_ZONE FOREIGN KEY (warehouse_id, zone_code)
        REFERENCES WAREHOUSE_ZONE (warehouse_id, zone_code)
);

CREATE TABLE BIN (
    warehouse_id  INT          NOT NULL,
    zone_code     VARCHAR(20)  NOT NULL,
    aisle_number  VARCHAR(10)  NOT NULL,
    bin_barcode   VARCHAR(50)  NOT NULL,
    max_weight_kg DECIMAL(8,2) NOT NULL,
    max_volume_m3 DECIMAL(8,2) NULL,
    CONSTRAINT PK_BIN            PRIMARY KEY (warehouse_id, zone_code, aisle_number, bin_barcode),
    CONSTRAINT UQ_BIN_BARCODE    UNIQUE (bin_barcode),
    CONSTRAINT FK_BIN_AISLE      FOREIGN KEY (warehouse_id, zone_code, aisle_number)
        REFERENCES AISLE (warehouse_id, zone_code, aisle_number),
    CONSTRAINT CK_BIN_MAX_WEIGHT CHECK (max_weight_kg > 0),
    CONSTRAINT CK_BIN_MAX_VOLUME CHECK (max_volume_m3 IS NULL OR max_volume_m3 > 0)
);

CREATE TABLE EMPLOYEE_WAREHOUSE (
    employee_id  INT NOT NULL,
    warehouse_id INT NOT NULL,
    CONSTRAINT PK_EMPLOYEE_WAREHOUSE           PRIMARY KEY (employee_id),
    CONSTRAINT FK_EMPLOYEE_WAREHOUSE_EMPLOYEE  FOREIGN KEY (employee_id)
        REFERENCES EMPLOYEE (employee_id),
    CONSTRAINT FK_EMPLOYEE_WAREHOUSE_WAREHOUSE FOREIGN KEY (warehouse_id)
        REFERENCES WAREHOUSE (warehouse_id)
);

-- =====================================================================
-- SUBSYSTEM 3: PRODUCT MASTER DATA (6 Tables)
-- =====================================================================

CREATE TABLE PRODUCT_CATEGORY (
    category_id        INT          NOT NULL,
    category_name      VARCHAR(100) NOT NULL,
    parent_category_id INT          NULL,
    CONSTRAINT PK_PRODUCT_CATEGORY                PRIMARY KEY (category_id),
    CONSTRAINT FK_PRODUCT_CATEGORY_PARENT         FOREIGN KEY (parent_category_id)
        REFERENCES PRODUCT_CATEGORY (category_id),
    CONSTRAINT CK_PRODUCT_CATEGORY_NO_SELF_PARENT CHECK (parent_category_id IS NULL OR parent_category_id <> category_id)
);

CREATE TABLE PRODUCT_UOM (
    uom_id       INT         NOT NULL,
    uom_name     VARCHAR(50) NOT NULL,
    abbreviation VARCHAR(10) NOT NULL,
    CONSTRAINT PK_PRODUCT_UOM PRIMARY KEY (uom_id)
);

CREATE TABLE PRODUCT (
    product_id        INT          NOT NULL,
    sku               VARCHAR(50)  NOT NULL,
    product_name      VARCHAR(255) NOT NULL,
    weight_kg         DECIMAL(8,2) NOT NULL,
    reorder_threshold INT          NOT NULL,
    category_id       INT          NOT NULL,
    uom_id            INT          NOT NULL,
    CONSTRAINT PK_PRODUCT                   PRIMARY KEY (product_id),
    CONSTRAINT UQ_PRODUCT_SKU               UNIQUE (sku),
    CONSTRAINT FK_PRODUCT_CATEGORY          FOREIGN KEY (category_id)
        REFERENCES PRODUCT_CATEGORY (category_id),
    CONSTRAINT FK_PRODUCT_UOM               FOREIGN KEY (uom_id)
        REFERENCES PRODUCT_UOM (uom_id),
    CONSTRAINT CK_PRODUCT_WEIGHT            CHECK (weight_kg >= 0),
    CONSTRAINT CK_PRODUCT_REORDER_THRESHOLD CHECK (reorder_threshold >= 0)
);

CREATE TABLE PRODUCT_PRICE_HISTORY (
    product_id     INT           NOT NULL,
    effective_date DATETIME      NOT NULL,
    unit_price     DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_PRODUCT_PRICE_HISTORY            PRIMARY KEY (product_id, effective_date),
    CONSTRAINT FK_PRODUCT_PRICE_HISTORY_PRODUCT    FOREIGN KEY (product_id)
        REFERENCES PRODUCT (product_id),
    CONSTRAINT CK_PRODUCT_PRICE_HISTORY_UNIT_PRICE CHECK (unit_price >= 0)
);

CREATE TABLE SUPPLIER (
    supplier_id   INT          NOT NULL,
    supplier_name VARCHAR(150) NOT NULL,
    contact_email VARCHAR(255) NOT NULL,
    address_id    INT          NOT NULL,
    CONSTRAINT PK_SUPPLIER         PRIMARY KEY (supplier_id),
    CONSTRAINT FK_SUPPLIER_ADDRESS FOREIGN KEY (address_id)
        REFERENCES ADDRESS (address_id)
);

CREATE TABLE PRODUCT_SUPPLIER (
    product_id     INT         NOT NULL,
    supplier_id    INT         NOT NULL,
    supplier_sku   VARCHAR(50) NULL,
    lead_time_days INT         NOT NULL,
    CONSTRAINT PK_PRODUCT_SUPPLIER           PRIMARY KEY (product_id, supplier_id),
    CONSTRAINT FK_PRODUCT_SUPPLIER_PRODUCT   FOREIGN KEY (product_id)
        REFERENCES PRODUCT (product_id),
    CONSTRAINT FK_PRODUCT_SUPPLIER_SUPPLIER  FOREIGN KEY (supplier_id)
        REFERENCES SUPPLIER (supplier_id),
    CONSTRAINT CK_PRODUCT_SUPPLIER_LEAD_TIME CHECK (lead_time_days >= 0)
);

-- =====================================================================
-- SUBSYSTEM 4: INVENTORY OPERATIONS (3 Tables)
-- =====================================================================

CREATE TABLE INVENTORY_STOCK (
    stock_id          INT           NOT NULL,
    quantity          DECIMAL(10,2) NOT NULL,
    last_counted_date DATETIME      NULL,
    product_id        INT           NOT NULL,
    warehouse_id      INT           NOT NULL,
    zone_code         VARCHAR(20)   NOT NULL,
    aisle_number      VARCHAR(10)   NOT NULL,
    bin_barcode       VARCHAR(50)   NOT NULL,
    CONSTRAINT PK_INVENTORY_STOCK             PRIMARY KEY (stock_id),
    CONSTRAINT UQ_INVENTORY_STOCK_PRODUCT_BIN UNIQUE (product_id, warehouse_id, zone_code, aisle_number, bin_barcode),
    CONSTRAINT FK_INVENTORY_STOCK_PRODUCT     FOREIGN KEY (product_id)
        REFERENCES PRODUCT (product_id),
    CONSTRAINT FK_INVENTORY_STOCK_BIN         FOREIGN KEY (warehouse_id, zone_code, aisle_number, bin_barcode)
        REFERENCES BIN (warehouse_id, zone_code, aisle_number, bin_barcode),
    CONSTRAINT CK_INVENTORY_STOCK_QUANTITY    CHECK (quantity >= 0)
);

CREATE TABLE ADJUSTMENT_REASON (
    reason_id              INT         NOT NULL,
    reason_name            VARCHAR(50) NOT NULL,
    is_positive_adjustment BIT         NOT NULL,
    CONSTRAINT PK_ADJUSTMENT_REASON      PRIMARY KEY (reason_id),
    CONSTRAINT UQ_ADJUSTMENT_REASON_NAME UNIQUE (reason_name)
);

CREATE TABLE INVENTORY_ADJUSTMENT_LOG (
    adjustment_id   INT           NOT NULL,
    adjusted_qty    DECIMAL(10,2) NOT NULL,
    adjustment_date DATETIME      NOT NULL,
    remarks         VARCHAR(255)  NULL,
    stock_id        INT           NOT NULL,
    reason_id       INT           NOT NULL,
    user_id         INT           NOT NULL,
    CONSTRAINT PK_INVENTORY_ADJUSTMENT_LOG        PRIMARY KEY (adjustment_id),
    CONSTRAINT FK_INVENTORY_ADJUSTMENT_LOG_STOCK  FOREIGN KEY (stock_id)
        REFERENCES INVENTORY_STOCK (stock_id),
    CONSTRAINT FK_INVENTORY_ADJUSTMENT_LOG_REASON FOREIGN KEY (reason_id)
        REFERENCES ADJUSTMENT_REASON (reason_id),
    CONSTRAINT FK_INVENTORY_ADJUSTMENT_LOG_USER   FOREIGN KEY (user_id)
        REFERENCES USER_ACCOUNT (user_id),
    CONSTRAINT CK_INVENTORY_ADJUSTMENT_LOG_QTY    CHECK (adjusted_qty <> 0)
);

-- =====================================================================
-- SUBSYSTEM 5: PROCUREMENT & PURCHASING — INBOUND (7 Tables)
-- =====================================================================

CREATE TABLE SUPPLIER_CONTRACT (
    contract_id    INT          NOT NULL,
    start_date     DATE         NOT NULL,
    end_date       DATE         NOT NULL,
    terms_file_url VARCHAR(255) NULL,
    supplier_id    INT          NOT NULL,
    CONSTRAINT PK_SUPPLIER_CONTRACT          PRIMARY KEY (contract_id),
    CONSTRAINT FK_SUPPLIER_CONTRACT_SUPPLIER FOREIGN KEY (supplier_id)
        REFERENCES SUPPLIER (supplier_id),
    CONSTRAINT CK_SUPPLIER_CONTRACT_DATES    CHECK (end_date >= start_date)
);

CREATE TABLE CONTRACT_TERM (
    term_id   INT         NOT NULL,
    term_name VARCHAR(50) NOT NULL,
    net_days  INT         NOT NULL,
    CONSTRAINT PK_CONTRACT_TERM          PRIMARY KEY (term_id),
    CONSTRAINT UQ_CONTRACT_TERM_NAME     UNIQUE (term_name),
    CONSTRAINT CK_CONTRACT_TERM_NET_DAYS CHECK (net_days >= 0)
);

CREATE TABLE PO_STATUS (
    po_status_id INT         NOT NULL,
    status_name  VARCHAR(50) NOT NULL,
    CONSTRAINT PK_PO_STATUS      PRIMARY KEY (po_status_id),
    CONSTRAINT UQ_PO_STATUS_NAME UNIQUE (status_name)
);

CREATE TABLE PURCHASE_ORDER (
    po_id                  INT      NOT NULL,
    order_date             DATETIME NOT NULL,
    expected_delivery_date DATE     NOT NULL,
    supplier_id            INT      NOT NULL,
    warehouse_id           INT      NOT NULL,
    term_id                INT      NOT NULL,
    po_status_id           INT      NOT NULL,
    CONSTRAINT PK_PURCHASE_ORDER           PRIMARY KEY (po_id),
    CONSTRAINT FK_PURCHASE_ORDER_SUPPLIER  FOREIGN KEY (supplier_id)
        REFERENCES SUPPLIER (supplier_id),
    CONSTRAINT FK_PURCHASE_ORDER_WAREHOUSE FOREIGN KEY (warehouse_id)
        REFERENCES WAREHOUSE (warehouse_id),
    CONSTRAINT FK_PURCHASE_ORDER_TERM      FOREIGN KEY (term_id)
        REFERENCES CONTRACT_TERM (term_id),
    CONSTRAINT FK_PURCHASE_ORDER_STATUS    FOREIGN KEY (po_status_id)
        REFERENCES PO_STATUS (po_status_id)
);

CREATE TABLE PO_LINE_ITEM (
    po_id       INT           NOT NULL,
    po_line_id  INT           NOT NULL,
    ordered_qty DECIMAL(10,2) NOT NULL,
    unit_price  DECIMAL(10,2) NOT NULL,
    product_id  INT           NOT NULL,
    CONSTRAINT PK_PO_LINE_ITEM            PRIMARY KEY (po_id, po_line_id),
    CONSTRAINT FK_PO_LINE_ITEM_PO         FOREIGN KEY (po_id)
        REFERENCES PURCHASE_ORDER (po_id),
    CONSTRAINT FK_PO_LINE_ITEM_PRODUCT    FOREIGN KEY (product_id)
        REFERENCES PRODUCT (product_id),
    CONSTRAINT CK_PO_LINE_ITEM_QTY        CHECK (ordered_qty > 0),
    CONSTRAINT CK_PO_LINE_ITEM_UNIT_PRICE CHECK (unit_price >= 0)
);

CREATE TABLE GOODS_RECEIPT_NOTE (
    grn_id       INT      NOT NULL,
    receipt_date DATETIME NOT NULL,
    po_id        INT      NOT NULL,
    employee_id  INT      NOT NULL,
    CONSTRAINT PK_GOODS_RECEIPT_NOTE          PRIMARY KEY (grn_id),
    CONSTRAINT UQ_GOODS_RECEIPT_NOTE_PO       UNIQUE (po_id),
    CONSTRAINT FK_GOODS_RECEIPT_NOTE_PO       FOREIGN KEY (po_id)
        REFERENCES PURCHASE_ORDER (po_id),
    CONSTRAINT FK_GOODS_RECEIPT_NOTE_EMPLOYEE FOREIGN KEY (employee_id)
        REFERENCES EMPLOYEE (employee_id)
);

CREATE TABLE GRN_LINE_ITEM (
    grn_id       INT           NOT NULL,
    grn_line_id  INT           NOT NULL,
    received_qty DECIMAL(10,2) NOT NULL,
    accepted_qty DECIMAL(10,2) NOT NULL,
    po_id        INT           NOT NULL,
    po_line_id   INT           NOT NULL,
    product_id   INT           NOT NULL,
    CONSTRAINT PK_GRN_LINE_ITEM                PRIMARY KEY (grn_id, grn_line_id),
    CONSTRAINT FK_GRN_LINE_ITEM_GRN            FOREIGN KEY (grn_id)
        REFERENCES GOODS_RECEIPT_NOTE (grn_id),
    CONSTRAINT FK_GRN_LINE_ITEM_PO_LINE        FOREIGN KEY (po_id, po_line_id)
        REFERENCES PO_LINE_ITEM (po_id, po_line_id),
    CONSTRAINT FK_GRN_LINE_ITEM_PRODUCT        FOREIGN KEY (product_id)
        REFERENCES PRODUCT (product_id),
    CONSTRAINT CK_GRN_LINE_ITEM_RECEIVED_QTY   CHECK (received_qty >= 0),
    CONSTRAINT CK_GRN_LINE_ITEM_ACCEPTED_QTY   CHECK (accepted_qty >= 0),
    CONSTRAINT CK_GRN_LINE_ITEM_ACCEPTED_BOUND CHECK (accepted_qty <= received_qty)
);

-- =====================================================================
-- SUBSYSTEM 6: ORDER MANAGEMENT & FULFILLMENT — OUTBOUND (10 Tables)
-- =====================================================================

CREATE TABLE CUSTOMER_PROFILE (
    customer_id          INT          NOT NULL,
    customer_name        VARCHAR(150) NOT NULL,
    account_created_date DATETIME     NOT NULL,
    address_id           INT          NOT NULL,
    CONSTRAINT PK_CUSTOMER_PROFILE         PRIMARY KEY (customer_id),
    CONSTRAINT FK_CUSTOMER_PROFILE_ADDRESS FOREIGN KEY (address_id)
        REFERENCES ADDRESS (address_id)
);

CREATE TABLE CUSTOMER_CONTACT_TYPE (
    contact_type_id INT         NOT NULL,
    type_name       VARCHAR(50) NOT NULL,
    CONSTRAINT PK_CUSTOMER_CONTACT_TYPE      PRIMARY KEY (contact_type_id),
    CONSTRAINT UQ_CUSTOMER_CONTACT_TYPE_NAME UNIQUE (type_name)
);

CREATE TABLE CUSTOMER_CONTACT (
    customer_id     INT          NOT NULL,
    contact_id      INT          NOT NULL,
    contact_value   VARCHAR(255) NOT NULL,
    is_primary      BIT          NOT NULL CONSTRAINT DF_CUSTOMER_CONTACT_IS_PRIMARY DEFAULT 0,
    contact_type_id INT          NOT NULL,
    CONSTRAINT PK_CUSTOMER_CONTACT          PRIMARY KEY (customer_id, contact_id),
    CONSTRAINT FK_CUSTOMER_CONTACT_CUSTOMER FOREIGN KEY (customer_id)
        REFERENCES CUSTOMER_PROFILE (customer_id),
    CONSTRAINT FK_CUSTOMER_CONTACT_TYPE     FOREIGN KEY (contact_type_id)
        REFERENCES CUSTOMER_CONTACT_TYPE (contact_type_id)
);

CREATE TABLE ORDER_STATUS (
    order_status_id INT         NOT NULL,
    status_name     VARCHAR(50) NOT NULL,
    CONSTRAINT PK_ORDER_STATUS      PRIMARY KEY (order_status_id),
    CONSTRAINT UQ_ORDER_STATUS_NAME UNIQUE (status_name)
);

CREATE TABLE SALES_ORDER (
    order_id             INT      NOT NULL,
    order_date           DATETIME NOT NULL,
    target_delivery_date DATE     NULL,
    customer_id          INT      NOT NULL,
    order_status_id      INT      NOT NULL,
    CONSTRAINT PK_SALES_ORDER          PRIMARY KEY (order_id),
    CONSTRAINT FK_SALES_ORDER_CUSTOMER FOREIGN KEY (customer_id)
        REFERENCES CUSTOMER_PROFILE (customer_id),
    CONSTRAINT FK_SALES_ORDER_STATUS   FOREIGN KEY (order_status_id)
        REFERENCES ORDER_STATUS (order_status_id)
);

CREATE TABLE SALES_ORDER_LINE_ITEM (
    order_id           INT           NOT NULL,
    order_line_id      INT           NOT NULL,
    ordered_qty        DECIMAL(10,2) NOT NULL,
    unit_price_at_sale DECIMAL(10,2) NOT NULL,
    product_id         INT           NOT NULL,
    CONSTRAINT PK_SALES_ORDER_LINE_ITEM         PRIMARY KEY (order_id, order_line_id),
    CONSTRAINT FK_SALES_ORDER_LINE_ITEM_ORDER   FOREIGN KEY (order_id)
        REFERENCES SALES_ORDER (order_id),
    CONSTRAINT FK_SALES_ORDER_LINE_ITEM_PRODUCT FOREIGN KEY (product_id)
        REFERENCES PRODUCT (product_id),
    CONSTRAINT CK_SALES_ORDER_LINE_ITEM_QTY     CHECK (ordered_qty > 0),
    CONSTRAINT CK_SALES_ORDER_LINE_ITEM_PRICE   CHECK (unit_price_at_sale >= 0)
);

CREATE TABLE INVOICE_STATUS (
    invoice_status_id INT         NOT NULL,
    status_name       VARCHAR(50) NOT NULL,
    CONSTRAINT PK_INVOICE_STATUS      PRIMARY KEY (invoice_status_id),
    CONSTRAINT UQ_INVOICE_STATUS_NAME UNIQUE (status_name)
);

CREATE TABLE INVOICE (
    invoice_id        INT      NOT NULL,
    issue_date        DATETIME NOT NULL,
    due_date          DATE     NOT NULL,
    order_id          INT      NOT NULL,
    customer_id       INT      NOT NULL,
    invoice_status_id INT      NOT NULL,
    CONSTRAINT PK_INVOICE          PRIMARY KEY (invoice_id),
    CONSTRAINT UQ_INVOICE_ORDER    UNIQUE (order_id),
    CONSTRAINT FK_INVOICE_ORDER    FOREIGN KEY (order_id)
        REFERENCES SALES_ORDER (order_id),
    CONSTRAINT FK_INVOICE_CUSTOMER FOREIGN KEY (customer_id)
        REFERENCES CUSTOMER_PROFILE (customer_id),
    CONSTRAINT FK_INVOICE_STATUS   FOREIGN KEY (invoice_status_id)
        REFERENCES INVOICE_STATUS (invoice_status_id),
    CONSTRAINT CK_INVOICE_DUE_DATE CHECK (due_date >= CAST(issue_date AS DATE))
);

CREATE TABLE PAYMENT_METHOD (
    payment_method_id INT         NOT NULL,
    method_name       VARCHAR(50) NOT NULL,
    CONSTRAINT PK_PAYMENT_METHOD      PRIMARY KEY (payment_method_id),
    CONSTRAINT UQ_PAYMENT_METHOD_NAME UNIQUE (method_name)
);

CREATE TABLE PAYMENT_TRANSACTION (
    payment_id        INT           NOT NULL,
    transaction_date  DATETIME      NOT NULL,
    amount_paid       DECIMAL(12,2) NOT NULL,
    reference_code    VARCHAR(100)  NOT NULL,
    invoice_id        INT           NOT NULL,
    payment_method_id INT           NOT NULL,
    CONSTRAINT PK_PAYMENT_TRANSACTION         PRIMARY KEY (payment_id),
    CONSTRAINT UQ_PAYMENT_TRANSACTION_REF     UNIQUE (reference_code),
    CONSTRAINT FK_PAYMENT_TRANSACTION_INVOICE FOREIGN KEY (invoice_id)
        REFERENCES INVOICE (invoice_id),
    CONSTRAINT FK_PAYMENT_TRANSACTION_METHOD  FOREIGN KEY (payment_method_id)
        REFERENCES PAYMENT_METHOD (payment_method_id),
    CONSTRAINT CK_PAYMENT_TRANSACTION_AMOUNT  CHECK (amount_paid > 0)
);

-- =====================================================================
-- SUBSYSTEM 7: RETURNS MANAGEMENT — RMA (5 Tables)
-- =====================================================================

CREATE TABLE RETURN_REASON (
    return_reason_id INT         NOT NULL,
    reason_name      VARCHAR(50) NOT NULL,
    CONSTRAINT PK_RETURN_REASON      PRIMARY KEY (return_reason_id),
    CONSTRAINT UQ_RETURN_REASON_NAME UNIQUE (reason_name)
);

CREATE TABLE RETURN_DISPOSITION (
    disposition_id   INT         NOT NULL,
    disposition_name VARCHAR(50) NOT NULL,
    CONSTRAINT PK_RETURN_DISPOSITION      PRIMARY KEY (disposition_id),
    CONSTRAINT UQ_RETURN_DISPOSITION_NAME UNIQUE (disposition_name)
);

CREATE TABLE RETURN_REQUEST (
    rma_id           INT         NOT NULL,
    request_date     DATETIME    NOT NULL,
    approval_status  VARCHAR(50) NOT NULL,
    order_id         INT         NOT NULL,
    customer_id      INT         NOT NULL,
    return_reason_id INT         NOT NULL,
    disposition_id   INT         NOT NULL,
    CONSTRAINT PK_RETURN_REQUEST             PRIMARY KEY (rma_id),
    CONSTRAINT FK_RETURN_REQUEST_ORDER       FOREIGN KEY (order_id)
        REFERENCES SALES_ORDER (order_id),
    CONSTRAINT FK_RETURN_REQUEST_CUSTOMER    FOREIGN KEY (customer_id)
        REFERENCES CUSTOMER_PROFILE (customer_id),
    CONSTRAINT FK_RETURN_REQUEST_REASON      FOREIGN KEY (return_reason_id)
        REFERENCES RETURN_REASON (return_reason_id),
    CONSTRAINT FK_RETURN_REQUEST_DISPOSITION FOREIGN KEY (disposition_id)
        REFERENCES RETURN_DISPOSITION (disposition_id)
);

CREATE TABLE RMA_LINE_ITEM (
    rma_id       INT           NOT NULL,
    rma_line_id  INT           NOT NULL,
    returned_qty DECIMAL(10,2) NOT NULL,
    product_id   INT           NOT NULL,
    CONSTRAINT PK_RMA_LINE_ITEM         PRIMARY KEY (rma_id, rma_line_id),
    CONSTRAINT FK_RMA_LINE_ITEM_RMA     FOREIGN KEY (rma_id)
        REFERENCES RETURN_REQUEST (rma_id),
    CONSTRAINT FK_RMA_LINE_ITEM_PRODUCT FOREIGN KEY (product_id)
        REFERENCES PRODUCT (product_id),
    CONSTRAINT CK_RMA_LINE_ITEM_QTY     CHECK (returned_qty > 0)
);

CREATE TABLE QUALITY_INSPECTION_LOG (
    inspection_id     INT          NOT NULL,
    inspection_date   DATETIME     NOT NULL,
    passed_inspection BIT          NOT NULL,
    inspector_notes   VARCHAR(255) NULL,
    rma_id            INT          NOT NULL,
    rma_line_id       INT          NOT NULL,
    employee_id       INT          NOT NULL,
    CONSTRAINT PK_QUALITY_INSPECTION_LOG          PRIMARY KEY (inspection_id),
    CONSTRAINT UQ_QUALITY_INSPECTION_LOG_RMA_LINE UNIQUE (rma_id, rma_line_id),
    CONSTRAINT FK_QUALITY_INSPECTION_LOG_RMA_LINE FOREIGN KEY (rma_id, rma_line_id)
        REFERENCES RMA_LINE_ITEM (rma_id, rma_line_id),
    CONSTRAINT FK_QUALITY_INSPECTION_LOG_EMPLOYEE FOREIGN KEY (employee_id)
        REFERENCES EMPLOYEE (employee_id)
);

-- =====================================================================
-- SUBSYSTEM 8: PACKAGING & HANDLING (7 Tables)
-- =====================================================================

CREATE TABLE PACKAGING_TYPE (
    packaging_type_id INT         NOT NULL,
    type_name         VARCHAR(50) NOT NULL,
    CONSTRAINT PK_PACKAGING_TYPE      PRIMARY KEY (packaging_type_id),
    CONSTRAINT UQ_PACKAGING_TYPE_NAME UNIQUE (type_name)
);

CREATE TABLE HANDLING_UNIT_CONDITION (
    condition_id   INT         NOT NULL,
    condition_name VARCHAR(50) NOT NULL,
    CONSTRAINT PK_HANDLING_UNIT_CONDITION      PRIMARY KEY (condition_id),
    CONSTRAINT UQ_HANDLING_UNIT_CONDITION_NAME UNIQUE (condition_name)
);

CREATE TABLE HANDLING_UNIT (
    hu_id             INT           NOT NULL,
    tracking_number   VARCHAR(100)  NOT NULL,
    gross_weight_kg   DECIMAL(10,2) NOT NULL,
    packaging_type_id INT           NOT NULL,
    condition_id      INT           NOT NULL,
    CONSTRAINT PK_HANDLING_UNIT           PRIMARY KEY (hu_id),
    CONSTRAINT UQ_HANDLING_UNIT_TRACKING  UNIQUE (tracking_number),
    CONSTRAINT FK_HANDLING_UNIT_PACKAGING FOREIGN KEY (packaging_type_id)
        REFERENCES PACKAGING_TYPE (packaging_type_id),
    CONSTRAINT FK_HANDLING_UNIT_CONDITION FOREIGN KEY (condition_id)
        REFERENCES HANDLING_UNIT_CONDITION (condition_id),
    CONSTRAINT CK_HANDLING_UNIT_WEIGHT    CHECK (gross_weight_kg > 0)
);

CREATE TABLE HANDLING_UNIT_ITEM (
    hu_id      INT           NOT NULL,
    hu_item_id INT           NOT NULL,
    packed_qty DECIMAL(10,2) NOT NULL,
    product_id INT           NOT NULL,
    CONSTRAINT PK_HANDLING_UNIT_ITEM         PRIMARY KEY (hu_id, hu_item_id),
    CONSTRAINT FK_HANDLING_UNIT_ITEM_HU      FOREIGN KEY (hu_id)
        REFERENCES HANDLING_UNIT (hu_id),
    CONSTRAINT FK_HANDLING_UNIT_ITEM_PRODUCT FOREIGN KEY (product_id)
        REFERENCES PRODUCT (product_id),
    CONSTRAINT CK_HANDLING_UNIT_ITEM_QTY     CHECK (packed_qty > 0)
);

CREATE TABLE HANDLING_UNIT_ITEM_ORDER_LINE (
    hu_id         INT NOT NULL,
    hu_item_id    INT NOT NULL,
    order_id      INT NOT NULL,
    order_line_id INT NOT NULL,
    CONSTRAINT PK_HANDLING_UNIT_ITEM_ORDER_LINE            PRIMARY KEY (hu_id, hu_item_id),
    CONSTRAINT FK_HANDLING_UNIT_ITEM_ORDER_LINE_HU_ITEM    FOREIGN KEY (hu_id, hu_item_id)
        REFERENCES HANDLING_UNIT_ITEM (hu_id, hu_item_id),
    CONSTRAINT FK_HANDLING_UNIT_ITEM_ORDER_LINE_ORDER_LINE FOREIGN KEY (order_id, order_line_id)
        REFERENCES SALES_ORDER_LINE_ITEM (order_id, order_line_id)
);

CREATE TABLE PACKING_SLIP (
    packing_slip_id INT      NOT NULL,
    generated_date  DATETIME NOT NULL,
    CONSTRAINT PK_PACKING_SLIP PRIMARY KEY (packing_slip_id)
);

CREATE TABLE PACKING_SLIP_ORDER (
    packing_slip_id INT NOT NULL,
    order_id        INT NOT NULL,
    CONSTRAINT PK_PACKING_SLIP_ORDER       PRIMARY KEY (packing_slip_id),
    CONSTRAINT FK_PACKING_SLIP_ORDER_SLIP  FOREIGN KEY (packing_slip_id)
        REFERENCES PACKING_SLIP (packing_slip_id),
    CONSTRAINT FK_PACKING_SLIP_ORDER_ORDER FOREIGN KEY (order_id)
        REFERENCES SALES_ORDER (order_id)
);

-- =====================================================================
-- SUBSYSTEM 9: CARRIER & LOGISTICS (7 Tables)
-- =====================================================================

CREATE TABLE CARRIER (
    carrier_id    INT          NOT NULL,
    carrier_name  VARCHAR(150) NOT NULL,
    contact_phone VARCHAR(20)  NULL,
    address_id    INT          NOT NULL,
    CONSTRAINT PK_CARRIER         PRIMARY KEY (carrier_id),
    CONSTRAINT FK_CARRIER_ADDRESS FOREIGN KEY (address_id)
        REFERENCES ADDRESS (address_id)
);

CREATE TABLE VEHICLE_TYPE (
    vehicle_type_id INT         NOT NULL,
    type_name       VARCHAR(50) NOT NULL,
    CONSTRAINT PK_VEHICLE_TYPE      PRIMARY KEY (vehicle_type_id),
    CONSTRAINT UQ_VEHICLE_TYPE_NAME UNIQUE (type_name)
);

CREATE TABLE VEHICLE (
    vehicle_id      INT           NOT NULL,
    license_plate   VARCHAR(50)   NOT NULL,
    max_payload_kg  DECIMAL(10,2) NOT NULL,
    carrier_id      INT           NOT NULL,
    vehicle_type_id INT           NOT NULL,
    CONSTRAINT PK_VEHICLE         PRIMARY KEY (vehicle_id),
    CONSTRAINT UQ_VEHICLE_PLATE   UNIQUE (license_plate),
    CONSTRAINT FK_VEHICLE_CARRIER FOREIGN KEY (carrier_id)
        REFERENCES CARRIER (carrier_id),
    CONSTRAINT FK_VEHICLE_TYPE    FOREIGN KEY (vehicle_type_id)
        REFERENCES VEHICLE_TYPE (vehicle_type_id),
    CONSTRAINT CK_VEHICLE_PAYLOAD CHECK (max_payload_kg > 0)
);

CREATE TABLE ROUTE (
    route_id                INT          NOT NULL,
    estimated_distance_km   DECIMAL(8,2) NOT NULL,
    estimated_duration_mins INT          NOT NULL,
    origin_warehouse_id     INT          NOT NULL,
    destination_address_id  INT          NOT NULL,
    CONSTRAINT PK_ROUTE                     PRIMARY KEY (route_id),
    CONSTRAINT FK_ROUTE_ORIGIN_WAREHOUSE    FOREIGN KEY (origin_warehouse_id)
        REFERENCES WAREHOUSE (warehouse_id),
    CONSTRAINT FK_ROUTE_DESTINATION_ADDRESS FOREIGN KEY (destination_address_id)
        REFERENCES ADDRESS (address_id),
    CONSTRAINT CK_ROUTE_DISTANCE            CHECK (estimated_distance_km > 0),
    CONSTRAINT CK_ROUTE_DURATION            CHECK (estimated_duration_mins > 0)
);

CREATE TABLE ROUTE_STOP (
    route_id             INT NOT NULL,
    stop_sequence_number INT NOT NULL,
    address_id           INT NOT NULL,
    CONSTRAINT PK_ROUTE_STOP         PRIMARY KEY (route_id, stop_sequence_number),
    CONSTRAINT FK_ROUTE_STOP_ROUTE   FOREIGN KEY (route_id)
        REFERENCES ROUTE (route_id),
    CONSTRAINT FK_ROUTE_STOP_ADDRESS FOREIGN KEY (address_id)
        REFERENCES ADDRESS (address_id),
    CONSTRAINT CK_ROUTE_STOP_SEQ     CHECK (stop_sequence_number > 0)
);

CREATE TABLE MAINTENANCE_TYPE (
    maint_type_id INT         NOT NULL,
    type_name     VARCHAR(50) NOT NULL,
    CONSTRAINT PK_MAINTENANCE_TYPE      PRIMARY KEY (maint_type_id),
    CONSTRAINT UQ_MAINTENANCE_TYPE_NAME UNIQUE (type_name)
);

CREATE TABLE VEHICLE_MAINTENANCE_LOG (
    vehicle_maint_id INT           NOT NULL,
    service_date     DATETIME      NOT NULL,
    odometer_reading INT           NOT NULL,
    cost             DECIMAL(10,2) NULL,
    vehicle_id       INT           NOT NULL,
    maint_type_id    INT           NOT NULL,
    CONSTRAINT PK_VEHICLE_MAINTENANCE_LOG          PRIMARY KEY (vehicle_maint_id),
    CONSTRAINT FK_VEHICLE_MAINTENANCE_LOG_VEHICLE  FOREIGN KEY (vehicle_id)
        REFERENCES VEHICLE (vehicle_id),
    CONSTRAINT FK_VEHICLE_MAINTENANCE_LOG_TYPE     FOREIGN KEY (maint_type_id)
        REFERENCES MAINTENANCE_TYPE (maint_type_id),
    CONSTRAINT CK_VEHICLE_MAINTENANCE_LOG_ODOMETER CHECK (odometer_reading >= 0),
    CONSTRAINT CK_VEHICLE_MAINTENANCE_LOG_COST     CHECK (cost IS NULL OR cost >= 0)
);

-- =====================================================================
-- SUBSYSTEM 10: SHIPPING & TRACKING (8 Tables)
-- =====================================================================

CREATE TABLE SHIPMENT_TYPE (
    shipment_type_id INT         NOT NULL,
    type_name        VARCHAR(50) NOT NULL,
    CONSTRAINT PK_SHIPMENT_TYPE      PRIMARY KEY (shipment_type_id),
    CONSTRAINT UQ_SHIPMENT_TYPE_NAME UNIQUE (type_name)
);

CREATE TABLE SHIPMENT_STATUS (
    status_id   INT         NOT NULL,
    status_name VARCHAR(50) NOT NULL,
    CONSTRAINT PK_SHIPMENT_STATUS      PRIMARY KEY (status_id),
    CONSTRAINT UQ_SHIPMENT_STATUS_NAME UNIQUE (status_name)
);

CREATE TABLE SHIPMENT (
    shipment_id         INT      NOT NULL,
    scheduled_departure DATETIME NOT NULL,
    actual_departure    DATETIME NULL,
    route_id            INT      NOT NULL,
    vehicle_id          INT      NOT NULL,
    shipment_type_id    INT      NOT NULL,
    current_status_id   INT      NOT NULL,
    CONSTRAINT PK_SHIPMENT         PRIMARY KEY (shipment_id),
    CONSTRAINT FK_SHIPMENT_ROUTE   FOREIGN KEY (route_id)
        REFERENCES ROUTE (route_id),
    CONSTRAINT FK_SHIPMENT_VEHICLE FOREIGN KEY (vehicle_id)
        REFERENCES VEHICLE (vehicle_id),
    CONSTRAINT FK_SHIPMENT_TYPE    FOREIGN KEY (shipment_type_id)
        REFERENCES SHIPMENT_TYPE (shipment_type_id),
    CONSTRAINT FK_SHIPMENT_STATUS  FOREIGN KEY (current_status_id)
        REFERENCES SHIPMENT_STATUS (status_id)
);

CREATE TABLE SHIPMENT_PO (
    shipment_id INT NOT NULL,
    po_id       INT NOT NULL,
    CONSTRAINT PK_SHIPMENT_PO          PRIMARY KEY (shipment_id),
    CONSTRAINT FK_SHIPMENT_PO_SHIPMENT FOREIGN KEY (shipment_id)
        REFERENCES SHIPMENT (shipment_id),
    CONSTRAINT FK_SHIPMENT_PO_ORDER    FOREIGN KEY (po_id)
        REFERENCES PURCHASE_ORDER (po_id)
);

CREATE TABLE HANDLING_UNIT_SHIPMENT (
    hu_id       INT NOT NULL,
    shipment_id INT NOT NULL,
    CONSTRAINT PK_HANDLING_UNIT_SHIPMENT          PRIMARY KEY (hu_id),
    CONSTRAINT FK_HANDLING_UNIT_SHIPMENT_HU       FOREIGN KEY (hu_id)
        REFERENCES HANDLING_UNIT (hu_id),
    CONSTRAINT FK_HANDLING_UNIT_SHIPMENT_SHIPMENT FOREIGN KEY (shipment_id)
        REFERENCES SHIPMENT (shipment_id)
);

CREATE TABLE SHIPMENT_PACKING_SLIP (
    packing_slip_id INT NOT NULL,
    shipment_id     INT NOT NULL,
    CONSTRAINT PK_SHIPMENT_PACKING_SLIP          PRIMARY KEY (packing_slip_id),
    CONSTRAINT UQ_SHIPMENT_PACKING_SLIP_SHIPMENT UNIQUE (shipment_id),
    CONSTRAINT FK_SHIPMENT_PACKING_SLIP_SLIP     FOREIGN KEY (packing_slip_id)
        REFERENCES PACKING_SLIP (packing_slip_id),
    CONSTRAINT FK_SHIPMENT_PACKING_SLIP_SHIPMENT FOREIGN KEY (shipment_id)
        REFERENCES SHIPMENT (shipment_id)
);

CREATE TABLE SHIPMENT_LINE_ITEM (
    shipment_id  INT           NOT NULL,
    line_item_id INT           NOT NULL,
    shipped_qty  DECIMAL(10,2) NOT NULL,
    product_id   INT           NOT NULL,
    CONSTRAINT PK_SHIPMENT_LINE_ITEM          PRIMARY KEY (shipment_id, line_item_id),
    CONSTRAINT FK_SHIPMENT_LINE_ITEM_SHIPMENT FOREIGN KEY (shipment_id)
        REFERENCES SHIPMENT (shipment_id),
    CONSTRAINT FK_SHIPMENT_LINE_ITEM_PRODUCT  FOREIGN KEY (product_id)
        REFERENCES PRODUCT (product_id),
    CONSTRAINT CK_SHIPMENT_LINE_ITEM_QTY      CHECK (shipped_qty > 0)
);

CREATE TABLE SHIPMENT_TRACKING_EVENT (
    shipment_id      INT          NOT NULL,
    tracking_id      INT          NOT NULL,
    event_timestamp  DATETIME     NOT NULL,
    location_details VARCHAR(255) NULL,
    status_id        INT          NOT NULL,
    user_id          INT          NOT NULL,
    CONSTRAINT PK_SHIPMENT_TRACKING_EVENT          PRIMARY KEY (shipment_id, tracking_id),
    CONSTRAINT FK_SHIPMENT_TRACKING_EVENT_SHIPMENT FOREIGN KEY (shipment_id)
        REFERENCES SHIPMENT (shipment_id),
    CONSTRAINT FK_SHIPMENT_TRACKING_EVENT_STATUS   FOREIGN KEY (status_id)
        REFERENCES SHIPMENT_STATUS (status_id),
    CONSTRAINT FK_SHIPMENT_TRACKING_EVENT_USER     FOREIGN KEY (user_id)
        REFERENCES USER_ACCOUNT (user_id)
);

-- =====================================================================
-- SUBSYSTEM 11: ALERTS & NOTIFICATIONS (5 Tables)
-- =====================================================================

CREATE TABLE NOTIFICATION_TYPE (
    notif_type_id INT         NOT NULL,
    type_name     VARCHAR(50) NOT NULL,
    CONSTRAINT PK_NOTIFICATION_TYPE      PRIMARY KEY (notif_type_id),
    CONSTRAINT UQ_NOTIFICATION_TYPE_NAME UNIQUE (type_name)
);

CREATE TABLE NOTIFICATION_TEMPLATE (
    template_id   INT          NOT NULL,
    template_text VARCHAR(500) NOT NULL,
    CONSTRAINT PK_NOTIFICATION_TEMPLATE PRIMARY KEY (template_id)
);

CREATE TABLE ALERT_RULE_TRIGGER (
    trigger_id    INT          NOT NULL,
    trigger_name  VARCHAR(100) NOT NULL,
    sql_condition VARCHAR(500) NOT NULL,
    template_id   INT          NOT NULL,
    CONSTRAINT PK_ALERT_RULE_TRIGGER          PRIMARY KEY (trigger_id),
    CONSTRAINT FK_ALERT_RULE_TRIGGER_TEMPLATE FOREIGN KEY (template_id)
        REFERENCES NOTIFICATION_TEMPLATE (template_id)
);

CREATE TABLE ALERT_LOG (
    alert_id       INT      NOT NULL,
    generated_date DATETIME NOT NULL,
    is_resolved    BIT      NOT NULL CONSTRAINT DF_ALERT_LOG_IS_RESOLVED DEFAULT 0,
    trigger_id     INT      NOT NULL,
    CONSTRAINT PK_ALERT_LOG         PRIMARY KEY (alert_id),
    CONSTRAINT FK_ALERT_LOG_TRIGGER FOREIGN KEY (trigger_id)
        REFERENCES ALERT_RULE_TRIGGER (trigger_id)
);

CREATE TABLE ALERT_RECIPIENT (
    alert_id      INT         NOT NULL,
    recipient_id  INT         NOT NULL,
    sent_status   VARCHAR(50) NOT NULL,
    user_id       INT         NOT NULL,
    notif_type_id INT         NOT NULL,
    CONSTRAINT PK_ALERT_RECIPIENT       PRIMARY KEY (alert_id, recipient_id),
    CONSTRAINT FK_ALERT_RECIPIENT_ALERT FOREIGN KEY (alert_id)
        REFERENCES ALERT_LOG (alert_id),
    CONSTRAINT FK_ALERT_RECIPIENT_USER  FOREIGN KEY (user_id)
        REFERENCES USER_ACCOUNT (user_id),
    CONSTRAINT FK_ALERT_RECIPIENT_TYPE  FOREIGN KEY (notif_type_id)
        REFERENCES NOTIFICATION_TYPE (notif_type_id)
);

-- =====================================================================
-- SUBSYSTEM 12: EQUIPMENT & IOT SENSORS (6 Tables)
-- =====================================================================

CREATE TABLE EQUIPMENT_TYPE (
    equip_type_id INT         NOT NULL,
    type_name     VARCHAR(50) NOT NULL,
    CONSTRAINT PK_EQUIPMENT_TYPE      PRIMARY KEY (equip_type_id),
    CONSTRAINT UQ_EQUIPMENT_TYPE_NAME UNIQUE (type_name)
);

CREATE TABLE WAREHOUSE_EQUIPMENT (
    equipment_id  INT          NOT NULL,
    serial_number VARCHAR(100) NOT NULL,
    equip_type_id INT          NOT NULL,
    warehouse_id  INT          NOT NULL,
    CONSTRAINT PK_WAREHOUSE_EQUIPMENT           PRIMARY KEY (equipment_id),
    CONSTRAINT UQ_WAREHOUSE_EQUIPMENT_SERIAL    UNIQUE (serial_number),
    CONSTRAINT FK_WAREHOUSE_EQUIPMENT_TYPE      FOREIGN KEY (equip_type_id)
        REFERENCES EQUIPMENT_TYPE (equip_type_id),
    CONSTRAINT FK_WAREHOUSE_EQUIPMENT_WAREHOUSE FOREIGN KEY (warehouse_id)
        REFERENCES WAREHOUSE (warehouse_id)
);

CREATE TABLE EQUIPMENT_MAINTENANCE_LOG (
    equip_maint_id INT           NOT NULL,
    service_date   DATETIME      NOT NULL,
    cost           DECIMAL(10,2) NOT NULL,
    equipment_id   INT           NOT NULL,
    employee_id    INT           NOT NULL,
    maint_type_id  INT           NOT NULL,
    CONSTRAINT PK_EQUIPMENT_MAINTENANCE_LOG           PRIMARY KEY (equip_maint_id),
    CONSTRAINT FK_EQUIPMENT_MAINTENANCE_LOG_EQUIPMENT FOREIGN KEY (equipment_id)
        REFERENCES WAREHOUSE_EQUIPMENT (equipment_id),
    CONSTRAINT FK_EQUIPMENT_MAINTENANCE_LOG_EMPLOYEE  FOREIGN KEY (employee_id)
        REFERENCES EMPLOYEE (employee_id),
    CONSTRAINT FK_EQUIPMENT_MAINTENANCE_LOG_TYPE      FOREIGN KEY (maint_type_id)
        REFERENCES MAINTENANCE_TYPE (maint_type_id),
    CONSTRAINT CK_EQUIPMENT_MAINTENANCE_LOG_COST      CHECK (cost >= 0)
);

CREATE TABLE SENSOR_TYPE (
    sensor_type_id INT         NOT NULL,
    type_name      VARCHAR(50) NOT NULL,
    CONSTRAINT PK_SENSOR_TYPE      PRIMARY KEY (sensor_type_id),
    CONSTRAINT UQ_SENSOR_TYPE_NAME UNIQUE (type_name)
);

CREATE TABLE SENSOR_DEVICE (
    sensor_id      INT         NOT NULL,
    mac_address    VARCHAR(50) NOT NULL,
    sensor_type_id INT         NOT NULL,
    warehouse_id   INT         NOT NULL,
    zone_code      VARCHAR(20) NOT NULL,
    CONSTRAINT PK_SENSOR_DEVICE      PRIMARY KEY (sensor_id),
    CONSTRAINT UQ_SENSOR_DEVICE_MAC  UNIQUE (mac_address),
    CONSTRAINT FK_SENSOR_DEVICE_TYPE FOREIGN KEY (sensor_type_id)
        REFERENCES SENSOR_TYPE (sensor_type_id),
    CONSTRAINT FK_SENSOR_DEVICE_ZONE FOREIGN KEY (warehouse_id, zone_code)
        REFERENCES WAREHOUSE_ZONE (warehouse_id, zone_code)
);

CREATE TABLE SENSOR_READING_LOG (
    sensor_id         INT          NOT NULL,
    reading_id        INT          NOT NULL,
    reading_timestamp DATETIME     NOT NULL,
    reading_value     DECIMAL(8,2) NOT NULL,
    CONSTRAINT PK_SENSOR_READING_LOG        PRIMARY KEY (sensor_id, reading_id),
    CONSTRAINT FK_SENSOR_READING_LOG_SENSOR FOREIGN KEY (sensor_id)
        REFERENCES SENSOR_DEVICE (sensor_id)
);

-- =====================================================================
-- SUBSYSTEM 13: ANALYTICS & AUDITING (6 Tables)
-- =====================================================================

CREATE TABLE SYSTEM_AUDIT_LOG (
    audit_id         INT          NOT NULL,
    action_performed VARCHAR(50)  NOT NULL,
    table_affected   VARCHAR(100) NOT NULL,
    [timestamp]      DATETIME     NOT NULL,
    CONSTRAINT PK_SYSTEM_AUDIT_LOG PRIMARY KEY (audit_id)
);

CREATE TABLE SYSTEM_AUDIT_LOG_USER (
    audit_id INT NOT NULL,
    user_id  INT NOT NULL,
    CONSTRAINT PK_SYSTEM_AUDIT_LOG_USER       PRIMARY KEY (audit_id),
    CONSTRAINT FK_SYSTEM_AUDIT_LOG_USER_AUDIT FOREIGN KEY (audit_id)
        REFERENCES SYSTEM_AUDIT_LOG (audit_id),
    CONSTRAINT FK_SYSTEM_AUDIT_LOG_USER_USER  FOREIGN KEY (user_id)
        REFERENCES USER_ACCOUNT (user_id)
);

CREATE TABLE REPORT_CONFIGURATION (
    report_id        INT           NOT NULL,
    report_name      VARCHAR(150)  NOT NULL,
    sql_query_string VARCHAR(2000) NOT NULL,
    user_id          INT           NOT NULL,
    CONSTRAINT PK_REPORT_CONFIGURATION      PRIMARY KEY (report_id),
    CONSTRAINT FK_REPORT_CONFIGURATION_USER FOREIGN KEY (user_id)
        REFERENCES USER_ACCOUNT (user_id)
);

CREATE TABLE KPI_METRIC_DEFINITION (
    metric_id   INT          NOT NULL,
    metric_name VARCHAR(100) NOT NULL,
    CONSTRAINT PK_KPI_METRIC_DEFINITION      PRIMARY KEY (metric_id),
    CONSTRAINT UQ_KPI_METRIC_DEFINITION_NAME UNIQUE (metric_name)
);

CREATE TABLE KPI_SNAPSHOT (
    snapshot_id   INT           NOT NULL,
    snapshot_date DATE          NOT NULL,
    metric_value  DECIMAL(10,2) NOT NULL,
    metric_id     INT           NOT NULL,
    CONSTRAINT PK_KPI_SNAPSHOT        PRIMARY KEY (snapshot_id),
    CONSTRAINT FK_KPI_SNAPSHOT_METRIC FOREIGN KEY (metric_id)
        REFERENCES KPI_METRIC_DEFINITION (metric_id)
);

CREATE TABLE KPI_SNAPSHOT_WAREHOUSE (
    snapshot_id  INT NOT NULL,
    warehouse_id INT NOT NULL,
    CONSTRAINT PK_KPI_SNAPSHOT_WAREHOUSE           PRIMARY KEY (snapshot_id),
    CONSTRAINT FK_KPI_SNAPSHOT_WAREHOUSE_SNAPSHOT  FOREIGN KEY (snapshot_id)
        REFERENCES KPI_SNAPSHOT (snapshot_id),
    CONSTRAINT FK_KPI_SNAPSHOT_WAREHOUSE_WAREHOUSE FOREIGN KEY (warehouse_id)
        REFERENCES WAREHOUSE (warehouse_id)
);
GO