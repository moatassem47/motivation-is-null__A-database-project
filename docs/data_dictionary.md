# Warehouse & Logistics Management System — Complete Data Dictionary

- **Subsystems:** 13
- **Mapped Relations (Tables):** 85
- **Total Attributes (Columns):** 324
- **Foreign Key References:** 121

---

## Subsystem 1: Security, Users & HR

### Table: `ADDRESS`
*Mapping Rule:* Step 1: Regular Entity (Composite Street_Address decomposed)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `address_id` | INT | PK | No | - | Unique identifier for physical locations. |
| `street_1` | VARCHAR(255) | - | No | - | Primary street line from composite Street_Address. |
| `street_2` | VARCHAR(255) | - | Yes | - | Secondary street line from composite Street_Address. |
| `city` | VARCHAR(100) | - | No | - | City name. |
| `state` | VARCHAR(100) | - | No | - | State or governorate name. |
| `postal_code` | VARCHAR(20) | - | No | - | ZIP or postal routing code. |
| `country` | VARCHAR(100) | - | No | - | Country name. |

### Table: `EMPLOYEE`
*Mapping Rule:* Step 1: Regular Entity (Composite Full_Name decomposed) + Step 4: 1:N Mandatory (Lives_At)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `employee_id` | INT | PK | No | - | Unique identifier for staff. |
| `first_name` | VARCHAR(100) | - | No | - | First name from composite Full_Name. |
| `last_name` | VARCHAR(100) | - | No | - | Last name from composite Full_Name. |
| `email` | VARCHAR(255) | UQ | No | - | Unique corporate email address. |
| `phone` | VARCHAR(20) | - | No | - | Contact phone number. |
| `hire_date` | DATE | - | No | - | Employment start date. |
| `address_id` | INT | FK | No | `ADDRESS(address_id)` | References home address via Lives_At. |

### Table: `USER_ACCOUNT`
*Mapping Rule:* Step 1: Regular Entity + Step 3: 1:1 Optional-Mandatory (Has_Account)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `user_id` | INT | PK | No | - | Unique system user account identifier. |
| `username` | VARCHAR(50) | UQ | No | - | Unique system login username. |
| `password_hash` | VARCHAR(255) | - | No | - | Hashed password credential. |
| `is_active` | BOOLEAN | - | No | - | Indicates whether the account is enabled. |
| `employee_id` | INT | FK, UQ | No | `EMPLOYEE(employee_id)` | References owning employee via 1:1 Has_Account. |

### Table: `ROLE`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `role_id` | INT | PK | No | - | Unique role identifier. |
| `role_name` | VARCHAR(50) | UQ | No | - | Unique job or access role name. |
| `description` | VARCHAR(255) | - | Yes | - | Description of role responsibilities. |

### Table: `PERMISSION`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `permission_id` | INT | PK | No | - | Unique permission identifier. |
| `permission_name` | VARCHAR(50) | UQ | No | - | Unique granular system action name. |

### Table: `SHIFT_SCHEDULE`
*Mapping Rule:* Step 1: Regular Entity (Derived attribute shift_duration omitted)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `shift_id` | INT | PK | No | - | Unique shift schedule identifier. |
| `shift_name` | VARCHAR(50) | - | No | - | Name of shift (e.g., Morning, Night). |
| `start_time` | TIME | - | No | - | Shift start time. |
| `end_time` | TIME | - | No | - | Shift end time. |

### Table: `USER_ROLE`
*Mapping Rule:* Step 5: Binary M:N Relationship (Assigned_Role)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `user_id` | INT | PK, FK | No | `USER_ACCOUNT(user_id)` | Part of composite PK; references USER_ACCOUNT. |
| `role_id` | INT | PK, FK | No | `ROLE(role_id)` | Part of composite PK; references ROLE. |

### Table: `ROLE_PERMISSION`
*Mapping Rule:* Step 5: Binary M:N Relationship (Grants_Permission)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `role_id` | INT | PK, FK | No | `ROLE(role_id)` | Part of composite PK; references ROLE. |
| `permission_id` | INT | PK, FK | No | `PERMISSION(permission_id)` | Part of composite PK; references PERMISSION. |

### Table: `EMPLOYEE_SHIFT`
*Mapping Rule:* Step 5: Binary M:N Relationship (Works_Shift)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `employee_id` | INT | PK, FK | No | `EMPLOYEE(employee_id)` | Part of composite PK; references EMPLOYEE. |
| `shift_id` | INT | PK, FK | No | `SHIFT_SCHEDULE(shift_id)` | Part of composite PK; references SHIFT_SCHEDULE. |

## Subsystem 2: Warehouse Infrastructure

### Table: `WAREHOUSE`
*Mapping Rule:* Step 1: Regular Entity + Step 3: 1:1 Optional-Mandatory (Located_At)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `warehouse_id` | INT | PK | No | - | Unique warehouse facility identifier. |
| `warehouse_name` | VARCHAR(100) | - | No | - | Display name of the warehouse. |
| `capacity_m3` | DECIMAL(10,2) | - | No | - | Total storage capacity in cubic meters. |
| `address_id` | INT | FK, UQ | No | `ADDRESS(address_id)` | References physical location via 1:1 Located_At. |

### Table: `ZONE_TYPE`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `zone_type_id` | INT | PK | No | - | Unique zone classification identifier. |
| `type_name` | VARCHAR(50) | UQ | No | - | Name of zone type (e.g., Cold Storage, Hazardous). |

### Table: `WAREHOUSE_ZONE`
*Mapping Rule:* Step 2: Weak Entity (Owner: WAREHOUSE via Contains_Zone) + Step 4: 1:N Mandatory (Categorizes_Zone)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `warehouse_id` | INT | PK, FK | No | `WAREHOUSE(warehouse_id)` | Owner PK; part of composite PK referencing WAREHOUSE. |
| `zone_code` | VARCHAR(20) | PK | No | - | Partial key identifying zone within a warehouse. |
| `max_capacity_m3` | DECIMAL(10,2) | - | No | - | Maximum volume capacity of this zone. |
| `zone_type_id` | INT | FK | No | `ZONE_TYPE(zone_type_id)` | References ZONE_TYPE via Categorizes_Zone. |

### Table: `AISLE`
*Mapping Rule:* Step 2: Nested Weak Entity (Owner: WAREHOUSE_ZONE via Contains_Aisle)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `warehouse_id` | INT | PK, FK | No | `WAREHOUSE_ZONE(warehouse_id)` | Inherited owner PK; part of composite PK referencing WAREHOUSE_ZONE. |
| `zone_code` | VARCHAR(20) | PK, FK | No | `WAREHOUSE_ZONE(zone_code)` | Inherited owner PK; part of composite PK referencing WAREHOUSE_ZONE. |
| `aisle_number` | VARCHAR(10) | PK | No | - | Partial key identifying aisle within a zone. |

### Table: `BIN`
*Mapping Rule:* Step 2: Nested Weak Entity (Owner: AISLE via Contains_Bin)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `warehouse_id` | INT | PK, FK | No | `AISLE(warehouse_id)` | Inherited owner PK; part of composite PK referencing AISLE. |
| `zone_code` | VARCHAR(20) | PK, FK | No | `AISLE(zone_code)` | Inherited owner PK; part of composite PK referencing AISLE. |
| `aisle_number` | VARCHAR(10) | PK, FK | No | `AISLE(aisle_number)` | Inherited owner PK; part of composite PK referencing AISLE. |
| `bin_barcode` | VARCHAR(50) | PK | No | - | Partial key and unique physical shelf barcode. |
| `max_weight_kg` | DECIMAL(8,2) | - | No | - | Safe working weight limit in kilograms. |
| `max_volume_m3` | DECIMAL(8,2) | - | Yes | - | Maximum bin volume in cubic meters. |

### Table: `EMPLOYEE_WAREHOUSE`
*Mapping Rule:* Step 4: Binary 1:N Optional Many-side (Works_At: Warehouse 1:N Employee Optional)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `employee_id` | INT | PK, FK | No | `EMPLOYEE(employee_id)` | PK of optional N-side; references EMPLOYEE. |
| `warehouse_id` | INT | FK | No | `WAREHOUSE(warehouse_id)` | FK to 1-side; references WAREHOUSE. |

## Subsystem 3: Product Master Data

### Table: `PRODUCT_CATEGORY`
*Mapping Rule:* Step 1: Regular Entity + Step 7: Unary 1:N Recursive (Parent_Of)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `category_id` | INT | PK | No | - | Unique product category identifier. |
| `category_name` | VARCHAR(100) | - | No | - | Name of product category. |
| `parent_category_id` | INT | FK | Yes | `PRODUCT_CATEGORY(category_id)` | Recursive FK to parent category via Parent_Of. |

### Table: `PRODUCT_UOM`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `uom_id` | INT | PK | No | - | Unique unit of measure identifier. |
| `uom_name` | VARCHAR(50) | - | No | - | Full unit of measure name (e.g., Kilogram, Box). |
| `abbreviation` | VARCHAR(10) | - | No | - | Short abbreviation (e.g., kg, bx). |

### Table: `PRODUCT`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Belongs_To_Category, Measured_In)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `product_id` | INT | PK | No | - | Unique master product identifier. |
| `sku` | VARCHAR(50) | UQ | No | - | Unique Stock Keeping Unit code. |
| `product_name` | VARCHAR(255) | - | No | - | Commercial product name. |
| `weight_kg` | DECIMAL(8,2) | - | No | - | Weight per single unit in kilograms. |
| `reorder_threshold` | INT | - | No | - | Minimum quantity triggering low-stock alerts. |
| `category_id` | INT | FK | No | `PRODUCT_CATEGORY(category_id)` | References PRODUCT_CATEGORY via Belongs_To_Category. |
| `uom_id` | INT | FK | No | `PRODUCT_UOM(uom_id)` | References PRODUCT_UOM via Measured_In. |

### Table: `PRODUCT_PRICE_HISTORY`
*Mapping Rule:* Step 2: Weak Entity (Owner: PRODUCT via Has_Price_History)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `product_id` | INT | PK, FK | No | `PRODUCT(product_id)` | Owner PK; part of composite PK referencing PRODUCT. |
| `effective_date` | DATETIME | PK | No | - | Partial key indicating when this price became effective. |
| `unit_price` | DECIMAL(10,2) | - | No | - | Historical unit price value. |

### Table: `SUPPLIER`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Supplier_Address)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `supplier_id` | INT | PK | No | - | Unique vendor identifier. |
| `supplier_name` | VARCHAR(150) | - | No | - | Registered vendor name. |
| `contact_email` | VARCHAR(255) | - | No | - | Primary supplier contact email. |
| `address_id` | INT | FK | No | `ADDRESS(address_id)` | References vendor headquarters via Supplier_Address. |

### Table: `PRODUCT_SUPPLIER`
*Mapping Rule:* Step 5: Binary M:N Relationship with Attributes (Supplied_By)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `product_id` | INT | PK, FK | No | `PRODUCT(product_id)` | Part of composite PK; references PRODUCT. |
| `supplier_id` | INT | PK, FK | No | `SUPPLIER(supplier_id)` | Part of composite PK; references SUPPLIER. |
| `supplier_sku` | VARCHAR(50) | - | Yes | - | Relationship attribute: vendor internal SKU. |
| `lead_time_days` | INT | - | No | - | Relationship attribute: average replenishment lead time in days. |

## Subsystem 4: Inventory Operations

### Table: `INVENTORY_STOCK`
*Mapping Rule:* Step 1: Regular/Associative Entity + Step 4: 1:N Mandatory (Tracks_Product_Stock, Stored_In_Bin)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `stock_id` | INT | PK | No | - | Unique identifier for a stock balance record. |
| `quantity` | DECIMAL(10,2) | - | No | - | Current on-hand product quantity in this bin. |
| `last_counted_date` | DATETIME | - | Yes | - | Timestamp of the most recent cycle count. |
| `product_id` | INT | FK | No | `PRODUCT(product_id)` | References PRODUCT via Tracks_Product_Stock. |
| `warehouse_id` | INT | FK | No | `BIN(warehouse_id)` | Part of composite FK to BIN via Stored_In_Bin. |
| `zone_code` | VARCHAR(20) | FK | No | `BIN(zone_code)` | Part of composite FK to BIN via Stored_In_Bin. |
| `aisle_number` | VARCHAR(10) | FK | No | `BIN(aisle_number)` | Part of composite FK to BIN via Stored_In_Bin. |
| `bin_barcode` | VARCHAR(50) | FK | No | `BIN(bin_barcode)` | Part of composite FK to BIN via Stored_In_Bin. |

### Table: `ADJUSTMENT_REASON`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `reason_id` | INT | PK | No | - | Unique adjustment reason identifier. |
| `reason_name` | VARCHAR(50) | UQ | No | - | Reason classification (e.g., Shrinkage, Damaged, Found). |
| `is_positive_adjustment` | BOOLEAN | - | No | - | Indicates whether this reason adds or subtracts stock. |

### Table: `INVENTORY_ADJUSTMENT_LOG`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Has_Adjustment, Adjustment_Has_Reason, Adjusted_By)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `adjustment_id` | INT | PK | No | - | Unique inventory adjustment audit identifier. |
| `adjusted_qty` | DECIMAL(10,2) | - | No | - | Quantity added or deducted. |
| `adjustment_date` | DATETIME | - | No | - | Timestamp of the inventory adjustment. |
| `remarks` | VARCHAR(255) | - | Yes | - | Optional clerk notes explaining the adjustment. |
| `stock_id` | INT | FK | No | `INVENTORY_STOCK(stock_id)` | References INVENTORY_STOCK via Has_Adjustment. |
| `reason_id` | INT | FK | No | `ADJUSTMENT_REASON(reason_id)` | References ADJUSTMENT_REASON via Adjustment_Has_Reason. |
| `user_id` | INT | FK | No | `USER_ACCOUNT(user_id)` | References USER_ACCOUNT via Adjusted_By. |

## Subsystem 5: Procurement & Purchasing (Inbound)

### Table: `SUPPLIER_CONTRACT`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Has_Contract)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `contract_id` | INT | PK | No | - | Unique supplier SLA contract identifier. |
| `start_date` | DATE | - | No | - | Contract effective start date. |
| `end_date` | DATE | - | No | - | Contract expiration date. |
| `terms_file_url` | VARCHAR(255) | - | Yes | - | Link to the signed contract document. |
| `supplier_id` | INT | FK | No | `SUPPLIER(supplier_id)` | References SUPPLIER via Has_Contract. |

### Table: `CONTRACT_TERM`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `term_id` | INT | PK | No | - | Unique payment term identifier. |
| `term_name` | VARCHAR(50) | UQ | No | - | Payment term label (e.g., Net 30, Net 60). |
| `net_days` | INT | - | No | - | Number of days until payment is due. |

### Table: `PO_STATUS`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `po_status_id` | INT | PK | No | - | Unique purchase order status identifier. |
| `status_name` | VARCHAR(50) | UQ | No | - | Purchase order lifecycle status (e.g., Draft, Approved, Fulfilled). |

### Table: `PURCHASE_ORDER`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Placed_With_Supplier, Delivered_To_Warehouse, Governed_By_Term, Has_PO_Status)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `po_id` | INT | PK | No | - | Unique purchase order identifier. |
| `order_date` | DATETIME | - | No | - | Timestamp when the purchase order was issued. |
| `expected_delivery_date` | DATE | - | No | - | Expected inbound delivery date from vendor. |
| `supplier_id` | INT | FK | No | `SUPPLIER(supplier_id)` | References SUPPLIER via Placed_With_Supplier. |
| `warehouse_id` | INT | FK | No | `WAREHOUSE(warehouse_id)` | References destination WAREHOUSE via Delivered_To_Warehouse. |
| `term_id` | INT | FK | No | `CONTRACT_TERM(term_id)` | References CONTRACT_TERM via Governed_By_Term. |
| `po_status_id` | INT | FK | No | `PO_STATUS(po_status_id)` | References PO_STATUS via Has_PO_Status. |

### Table: `PO_LINE_ITEM`
*Mapping Rule:* Step 2: Weak Entity (Owner: PURCHASE_ORDER via Contains_PO_Line) + Step 4: 1:N Mandatory (Orders_Product)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `po_id` | INT | PK, FK | No | `PURCHASE_ORDER(po_id)` | Owner PK; part of composite PK referencing PURCHASE_ORDER. |
| `po_line_id` | INT | PK | No | - | Partial key identifying line item within a purchase order. |
| `ordered_qty` | DECIMAL(10,2) | - | No | - | Quantity requested from supplier. |
| `unit_price` | DECIMAL(10,2) | - | No | - | Agreed purchase unit price. |
| `product_id` | INT | FK | No | `PRODUCT(product_id)` | References PRODUCT via Orders_Product. |

### Table: `GOODS_RECEIPT_NOTE`
*Mapping Rule:* Step 1: Regular Entity + Step 3: 1:1 Optional-Mandatory (Fulfilled_By_GRN) + Step 4: 1:N Mandatory (Received_By)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `grn_id` | INT | PK | No | - | Unique goods receipt note identifier. |
| `receipt_date` | DATETIME | - | No | - | Timestamp when inbound goods were physically received. |
| `po_id` | INT | FK, UQ | No | `PURCHASE_ORDER(po_id)` | References PURCHASE_ORDER via 1:1 Fulfilled_By_GRN. |
| `employee_id` | INT | FK | No | `EMPLOYEE(employee_id)` | References receiving EMPLOYEE via Received_By. |

### Table: `GRN_LINE_ITEM`
*Mapping Rule:* Step 2: Weak Entity (Owner: GOODS_RECEIPT_NOTE via Contains_GRN_Line; Derived rejected_qty omitted) + Step 4: 1:N Mandatory (Reconciles_PO_Line, Receives_Product)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `grn_id` | INT | PK, FK | No | `GOODS_RECEIPT_NOTE(grn_id)` | Owner PK; part of composite PK referencing GOODS_RECEIPT_NOTE. |
| `grn_line_id` | INT | PK | No | - | Partial key identifying received line within a GRN. |
| `received_qty` | DECIMAL(10,2) | - | No | - | Total quantity physically delivered at the dock. |
| `accepted_qty` | DECIMAL(10,2) | - | No | - | Quantity passing receipt verification into inventory. |
| `po_id` | INT | FK | No | `PO_LINE_ITEM(po_id)` | Part of composite FK to PO_LINE_ITEM via Reconciles_PO_Line. |
| `po_line_id` | INT | FK | No | `PO_LINE_ITEM(po_line_id)` | Part of composite FK to PO_LINE_ITEM via Reconciles_PO_Line. |
| `product_id` | INT | FK | No | `PRODUCT(product_id)` | References PRODUCT via Receives_Product. |

## Subsystem 6: Order Management & Fulfillment (Outbound)

### Table: `CUSTOMER_PROFILE`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Customer_Address)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `customer_id` | INT | PK | No | - | Unique customer identifier. |
| `customer_name` | VARCHAR(150) | - | No | - | Full name or company name of customer. |
| `account_created_date` | DATETIME | - | No | - | Timestamp when customer profile was registered. |
| `address_id` | INT | FK | No | `ADDRESS(address_id)` | References ADDRESS via Customer_Address. |

### Table: `CUSTOMER_CONTACT_TYPE`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `contact_type_id` | INT | PK | No | - | Unique contact channel type identifier. |
| `type_name` | VARCHAR(50) | UQ | No | - | Channel label (e.g., Email, Mobile, Fax). |

### Table: `CUSTOMER_CONTACT`
*Mapping Rule:* Step 2: Weak Entity (Owner: CUSTOMER_PROFILE via Has_Contact) + Step 4: 1:N Mandatory (Contact_Has_Type)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `customer_id` | INT | PK, FK | No | `CUSTOMER_PROFILE(customer_id)` | Owner PK; part of composite PK referencing CUSTOMER_PROFILE. |
| `contact_id` | INT | PK | No | - | Partial key identifying contact record for a customer. |
| `contact_value` | VARCHAR(255) | - | No | - | Email address, phone number, or fax value. |
| `is_primary` | BOOLEAN | - | No | - | Flags whether this is the preferred contact channel. |
| `contact_type_id` | INT | FK | No | `CUSTOMER_CONTACT_TYPE(contact_type_id)` | References CUSTOMER_CONTACT_TYPE via Contact_Has_Type. |

### Table: `ORDER_STATUS`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `order_status_id` | INT | PK | No | - | Unique sales order status identifier. |
| `status_name` | VARCHAR(50) | UQ | No | - | Order status label (e.g., Pending, Processing, Shipped). |

### Table: `SALES_ORDER`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Places_Order, Has_Order_Status)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `order_id` | INT | PK | No | - | Unique sales order identifier. |
| `order_date` | DATETIME | - | No | - | Timestamp when the customer order was placed. |
| `target_delivery_date` | DATE | - | Yes | - | Requested delivery date. |
| `customer_id` | INT | FK | No | `CUSTOMER_PROFILE(customer_id)` | References CUSTOMER_PROFILE via Places_Order. |
| `order_status_id` | INT | FK | No | `ORDER_STATUS(order_status_id)` | References ORDER_STATUS via Has_Order_Status. |

### Table: `SALES_ORDER_LINE_ITEM`
*Mapping Rule:* Step 2: Weak Entity (Owner: SALES_ORDER via Contains_Order_Line) + Step 4: 1:N Mandatory (Sells_Product)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `order_id` | INT | PK, FK | No | `SALES_ORDER(order_id)` | Owner PK; part of composite PK referencing SALES_ORDER. |
| `order_line_id` | INT | PK | No | - | Partial key identifying line item within a sales order. |
| `ordered_qty` | DECIMAL(10,2) | - | No | - | Quantity ordered by the customer. |
| `unit_price_at_sale` | DECIMAL(10,2) | - | No | - | Unit price locked at checkout. |
| `product_id` | INT | FK | No | `PRODUCT(product_id)` | References PRODUCT via Sells_Product. |

### Table: `INVOICE_STATUS`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `invoice_status_id` | INT | PK | No | - | Unique invoice status identifier. |
| `status_name` | VARCHAR(50) | UQ | No | - | Billing status label (e.g., Paid, Unpaid, Overdue). |

### Table: `INVOICE`
*Mapping Rule:* Step 1: Regular Entity (Derived total_amount omitted) + Step 3: 1:1 Optional-Mandatory (Billed_By) + Step 4: 1:N Mandatory (Billed_To, Has_Invoice_Status)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `invoice_id` | INT | PK | No | - | Unique billing invoice identifier. |
| `issue_date` | DATETIME | - | No | - | Timestamp when invoice was issued. |
| `due_date` | DATE | - | No | - | Payment due date. |
| `order_id` | INT | FK, UQ | No | `SALES_ORDER(order_id)` | References SALES_ORDER via 1:1 Billed_By. |
| `customer_id` | INT | FK | No | `CUSTOMER_PROFILE(customer_id)` | References CUSTOMER_PROFILE via Billed_To. |
| `invoice_status_id` | INT | FK | No | `INVOICE_STATUS(invoice_status_id)` | References INVOICE_STATUS via Has_Invoice_Status. |

### Table: `PAYMENT_METHOD`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `payment_method_id` | INT | PK | No | - | Unique payment method identifier. |
| `method_name` | VARCHAR(50) | UQ | No | - | Payment method label (e.g., Credit, Bank Transfer). |

### Table: `PAYMENT_TRANSACTION`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Paid_Via, Uses_Payment_Method)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `payment_id` | INT | PK | No | - | Unique payment transaction identifier. |
| `transaction_date` | DATETIME | - | No | - | Timestamp when payment was processed. |
| `amount_paid` | DECIMAL(12,2) | - | No | - | Monetary amount paid in this transaction. |
| `reference_code` | VARCHAR(100) | UQ | No | - | Unique external bank or gateway transaction reference. |
| `invoice_id` | INT | FK | No | `INVOICE(invoice_id)` | References INVOICE via Paid_Via. |
| `payment_method_id` | INT | FK | No | `PAYMENT_METHOD(payment_method_id)` | References PAYMENT_METHOD via Uses_Payment_Method. |

## Subsystem 7: Returns Management (RMA)

### Table: `RETURN_REASON`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `return_reason_id` | INT | PK | No | - | Unique return reason identifier. |
| `reason_name` | VARCHAR(50) | UQ | No | - | Return reason label (e.g., Wrong item, Damaged). |

### Table: `RETURN_DISPOSITION`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `disposition_id` | INT | PK | No | - | Unique return disposition identifier. |
| `disposition_name` | VARCHAR(50) | UQ | No | - | Disposition outcome (e.g., Return to stock, Scrap, Refurbish). |

### Table: `RETURN_REQUEST`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Has_Return_Request, Submits_Return, Return_Has_Reason, Assigned_Disposition)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `rma_id` | INT | PK | No | - | Unique Return Merchandise Authorization identifier. |
| `request_date` | DATETIME | - | No | - | Timestamp when the return request was submitted. |
| `approval_status` | VARCHAR(50) | - | No | - | Current approval status of the RMA request. |
| `order_id` | INT | FK | No | `SALES_ORDER(order_id)` | References SALES_ORDER via Has_Return_Request. |
| `customer_id` | INT | FK | No | `CUSTOMER_PROFILE(customer_id)` | References CUSTOMER_PROFILE via Submits_Return. |
| `return_reason_id` | INT | FK | No | `RETURN_REASON(return_reason_id)` | References RETURN_REASON via Return_Has_Reason. |
| `disposition_id` | INT | FK | No | `RETURN_DISPOSITION(disposition_id)` | References RETURN_DISPOSITION via Assigned_Disposition. |

### Table: `RMA_LINE_ITEM`
*Mapping Rule:* Step 2: Weak Entity (Owner: RETURN_REQUEST via Contains_RMA_Line) + Step 4: 1:N Mandatory (Returns_Product)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `rma_id` | INT | PK, FK | No | `RETURN_REQUEST(rma_id)` | Owner PK; part of composite PK referencing RETURN_REQUEST. |
| `rma_line_id` | INT | PK | No | - | Partial key identifying a returned line within an RMA. |
| `returned_qty` | DECIMAL(10,2) | - | No | - | Quantity of product returned on this line. |
| `product_id` | INT | FK | No | `PRODUCT(product_id)` | References PRODUCT via Returns_Product. |

### Table: `QUALITY_INSPECTION_LOG`
*Mapping Rule:* Step 1: Regular Entity + Step 3: 1:1 Optional-Mandatory (Inspected_By_Log) + Step 4: 1:N Mandatory (Conducts_Inspection)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `inspection_id` | INT | PK | No | - | Unique quality inspection log identifier. |
| `inspection_date` | DATETIME | - | No | - | Timestamp when physical inspection was completed. |
| `passed_inspection` | BOOLEAN | - | No | - | Indicates whether returned goods passed quality checks. |
| `inspector_notes` | VARCHAR(255) | - | Yes | - | Detailed inspection findings and remarks. |
| `rma_id` | INT | FK | No | `RMA_LINE_ITEM(rma_id)` | Part of composite unique FK to RMA_LINE_ITEM via 1:1 Inspected_By_Log. |
| `rma_line_id` | INT | FK | No | `RMA_LINE_ITEM(rma_line_id)` | Part of composite unique FK to RMA_LINE_ITEM via 1:1 Inspected_By_Log. |
| `employee_id` | INT | FK | No | `EMPLOYEE(employee_id)` | References inspecting EMPLOYEE via Conducts_Inspection. |

## Subsystem 8: Packaging & Handling

### Table: `PACKAGING_TYPE`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `packaging_type_id` | INT | PK | No | - | Unique packaging type identifier. |
| `type_name` | VARCHAR(50) | UQ | No | - | Packaging format label (e.g., Pallet, Carton, Tote). |

### Table: `HANDLING_UNIT_CONDITION`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `condition_id` | INT | PK | No | - | Unique handling unit condition identifier. |
| `condition_name` | VARCHAR(50) | UQ | No | - | Physical condition label (e.g., Intact, Damaged). |

### Table: `HANDLING_UNIT`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Uses_Packaging_Type, Has_HU_Condition)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `hu_id` | INT | PK | No | - | Unique handling unit container identifier. |
| `tracking_number` | VARCHAR(100) | UQ | No | - | Unique physical tracking barcode on the container. |
| `gross_weight_kg` | DECIMAL(10,2) | - | No | - | Total gross weight including packaging in kilograms. |
| `packaging_type_id` | INT | FK | No | `PACKAGING_TYPE(packaging_type_id)` | References PACKAGING_TYPE via Uses_Packaging_Type. |
| `condition_id` | INT | FK | No | `HANDLING_UNIT_CONDITION(condition_id)` | References HANDLING_UNIT_CONDITION via Has_HU_Condition. |

### Table: `HANDLING_UNIT_ITEM`
*Mapping Rule:* Step 2: Weak Entity (Owner: HANDLING_UNIT via Contains_HU_Item) + Step 4: 1:N Mandatory (Packs_Product)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `hu_id` | INT | PK, FK | No | `HANDLING_UNIT(hu_id)` | Owner PK; part of composite PK referencing HANDLING_UNIT. |
| `hu_item_id` | INT | PK | No | - | Partial key identifying an item line within a handling unit. |
| `packed_qty` | DECIMAL(10,2) | - | No | - | Quantity of product packed into this handling unit. |
| `product_id` | INT | FK | No | `PRODUCT(product_id)` | References PRODUCT via Packs_Product. |

### Table: `HANDLING_UNIT_ITEM_ORDER_LINE`
*Mapping Rule:* Step 4: Binary 1:N Optional Many-side (Fulfills_Order_Line: Sales_Order_Line_Item 1:N Handling_Unit_Item Optional)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `hu_id` | INT | PK, FK | No | `HANDLING_UNIT_ITEM(hu_id)` | Part of composite PK of optional N-side; references HANDLING_UNIT_ITEM. |
| `hu_item_id` | INT | PK, FK | No | `HANDLING_UNIT_ITEM(hu_item_id)` | Part of composite PK of optional N-side; references HANDLING_UNIT_ITEM. |
| `order_id` | INT | FK | No | `SALES_ORDER_LINE_ITEM(order_id)` | Part of composite FK to 1-side; references SALES_ORDER_LINE_ITEM. |
| `order_line_id` | INT | FK | No | `SALES_ORDER_LINE_ITEM(order_line_id)` | Part of composite FK to 1-side; references SALES_ORDER_LINE_ITEM. |

### Table: `PACKING_SLIP`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `packing_slip_id` | INT | PK | No | - | Unique packing slip document identifier. |
| `generated_date` | DATETIME | - | No | - | Timestamp when the packing slip was generated. |

### Table: `PACKING_SLIP_ORDER`
*Mapping Rule:* Step 4: Binary 1:N Optional Many-side (Documented_By_Slip: Sales_Order 1:N Packing_Slip Optional)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `packing_slip_id` | INT | PK, FK | No | `PACKING_SLIP(packing_slip_id)` | PK of optional N-side; references PACKING_SLIP. |
| `order_id` | INT | FK | No | `SALES_ORDER(order_id)` | FK to 1-side; references SALES_ORDER. |

## Subsystem 9: Carrier & Logistics

### Table: `CARRIER`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Carrier_Address)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `carrier_id` | INT | PK | No | - | Unique logistics carrier identifier. |
| `carrier_name` | VARCHAR(150) | - | No | - | Registered carrier company name. |
| `contact_phone` | VARCHAR(20) | - | Yes | - | Primary carrier dispatch phone number. |
| `address_id` | INT | FK | No | `ADDRESS(address_id)` | References carrier headquarters ADDRESS via Carrier_Address. |

### Table: `VEHICLE_TYPE`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `vehicle_type_id` | INT | PK | No | - | Unique vehicle classification identifier. |
| `type_name` | VARCHAR(50) | UQ | No | - | Vehicle type label (e.g., Flatbed, Box Truck). |

### Table: `VEHICLE`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Operates_Vehicle, Classifies_Vehicle)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `vehicle_id` | INT | PK | No | - | Unique fleet vehicle identifier. |
| `license_plate` | VARCHAR(50) | UQ | No | - | Unique vehicle license plate registration. |
| `max_payload_kg` | DECIMAL(10,2) | - | No | - | Maximum legal cargo payload weight in kilograms. |
| `carrier_id` | INT | FK | No | `CARRIER(carrier_id)` | References operating CARRIER via Operates_Vehicle. |
| `vehicle_type_id` | INT | FK | No | `VEHICLE_TYPE(vehicle_type_id)` | References VEHICLE_TYPE via Classifies_Vehicle. |

### Table: `ROUTE`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Originates_From, Terminates_At)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `route_id` | INT | PK | No | - | Unique transport route identifier. |
| `estimated_distance_km` | DECIMAL(8,2) | - | No | - | Estimated route distance in kilometers. |
| `estimated_duration_mins` | INT | - | No | - | Estimated route transit duration in minutes. |
| `origin_warehouse_id` | INT | FK | No | `WAREHOUSE(warehouse_id)` | References origin WAREHOUSE via Originates_From. |
| `destination_address_id` | INT | FK | No | `ADDRESS(address_id)` | References destination ADDRESS via Terminates_At. |

### Table: `ROUTE_STOP`
*Mapping Rule:* Step 2: Weak Entity (Owner: ROUTE via Includes_Stop) + Step 4: 1:N Mandatory (Stop_Located_At)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `route_id` | INT | PK, FK | No | `ROUTE(route_id)` | Owner PK; part of composite PK referencing ROUTE. |
| `stop_sequence_number` | INT | PK | No | - | Partial key specifying sequential stop order along the route. |
| `address_id` | INT | FK | No | `ADDRESS(address_id)` | References waypoint ADDRESS via Stop_Located_At. |

### Table: `MAINTENANCE_TYPE`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `maint_type_id` | INT | PK | No | - | Unique maintenance classification identifier. |
| `type_name` | VARCHAR(50) | UQ | No | - | Maintenance category label (e.g., Preventive, Reactive). |

### Table: `VEHICLE_MAINTENANCE_LOG`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Has_Vehicle_Maintenance, Vehicle_Maint_Has_Type)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `vehicle_maint_id` | INT | PK | No | - | Unique fleet vehicle maintenance log identifier. |
| `service_date` | DATETIME | - | No | - | Timestamp when vehicle maintenance was performed. |
| `odometer_reading` | INT | - | No | - | Vehicle mileage reading recorded at service time. |
| `cost` | DECIMAL(10,2) | - | Yes | - | Total financial cost of the maintenance service. |
| `vehicle_id` | INT | FK | No | `VEHICLE(vehicle_id)` | References serviced VEHICLE via Has_Vehicle_Maintenance. |
| `maint_type_id` | INT | FK | No | `MAINTENANCE_TYPE(maint_type_id)` | References MAINTENANCE_TYPE via Vehicle_Maint_Has_Type. |

## Subsystem 10: Shipping & Tracking

### Table: `SHIPMENT_TYPE`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `shipment_type_id` | INT | PK | No | - | Unique shipment type identifier. |
| `type_name` | VARCHAR(50) | UQ | No | - | Shipment flow label (e.g., Inbound, Outbound, Transfer). |

### Table: `SHIPMENT_STATUS`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `status_id` | INT | PK | No | - | Unique shipment status identifier. |
| `status_name` | VARCHAR(50) | UQ | No | - | Shipment state label (e.g., Loading, In-Transit, Delivered). |

### Table: `SHIPMENT`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Follows_Route, Transported_By_Vehicle, Has_Shipment_Type, Has_Current_Status)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `shipment_id` | INT | PK | No | - | Unique shipment header identifier. |
| `scheduled_departure` | DATETIME | - | No | - | Planned dispatch date and time. |
| `actual_departure` | DATETIME | - | Yes | - | Actual departure date and time. |
| `route_id` | INT | FK | No | `ROUTE(route_id)` | References assigned ROUTE via Follows_Route. |
| `vehicle_id` | INT | FK | No | `VEHICLE(vehicle_id)` | References assigned VEHICLE via Transported_By_Vehicle. |
| `shipment_type_id` | INT | FK | No | `SHIPMENT_TYPE(shipment_type_id)` | References SHIPMENT_TYPE via Has_Shipment_Type. |
| `current_status_id` | INT | FK | No | `SHIPMENT_STATUS(status_id)` | References current SHIPMENT_STATUS via Has_Current_Status. |

### Table: `SHIPMENT_PO`
*Mapping Rule:* Step 4: Binary 1:N Optional Many-side (Delivers_PO: Purchase_Order 1:N Shipment Optional)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `shipment_id` | INT | PK, FK | No | `SHIPMENT(shipment_id)` | PK of optional N-side; references SHIPMENT. |
| `po_id` | INT | FK | No | `PURCHASE_ORDER(po_id)` | FK to 1-side; references inbound PURCHASE_ORDER. |

### Table: `HANDLING_UNIT_SHIPMENT`
*Mapping Rule:* Step 4: Binary 1:N Optional Many-side (Carries_Handling_Unit: Shipment 1:N Handling_Unit Optional; deferred from Subsystem 8)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `hu_id` | INT | PK, FK | No | `HANDLING_UNIT(hu_id)` | PK of optional N-side; references HANDLING_UNIT. |
| `shipment_id` | INT | FK | No | `SHIPMENT(shipment_id)` | FK to 1-side; references SHIPMENT. |

### Table: `SHIPMENT_PACKING_SLIP`
*Mapping Rule:* Step 3: Binary 1:1 Both Optional (Has_Packing_Slip: Shipment 0..1 to Packing_Slip 0..1; deferred from Subsystem 8)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `packing_slip_id` | INT | PK, FK | No | `PACKING_SLIP(packing_slip_id)` | Chosen PK for 1:1 optional relation; references PACKING_SLIP. |
| `shipment_id` | INT | FK, UQ | No | `SHIPMENT(shipment_id)` | Unique FK enforcing 1:1 cardinality; references SHIPMENT. |

### Table: `SHIPMENT_LINE_ITEM`
*Mapping Rule:* Step 2: Weak Entity (Owner: SHIPMENT via Contains_Shipment_Line) + Step 4: 1:N Mandatory (Ships_Product)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `shipment_id` | INT | PK, FK | No | `SHIPMENT(shipment_id)` | Owner PK; part of composite PK referencing SHIPMENT. |
| `line_item_id` | INT | PK | No | - | Partial key identifying a line item within a shipment. |
| `shipped_qty` | DECIMAL(10,2) | - | No | - | Quantity of product loaded onto the shipment. |
| `product_id` | INT | FK | No | `PRODUCT(product_id)` | References PRODUCT via Ships_Product. |

### Table: `SHIPMENT_TRACKING_EVENT`
*Mapping Rule:* Step 2: Weak Entity (Owner: SHIPMENT via Has_Tracking_Event) + Step 4: 1:N Mandatory (Event_Records_Status, Logged_By_User)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `shipment_id` | INT | PK, FK | No | `SHIPMENT(shipment_id)` | Owner PK; part of composite PK referencing SHIPMENT. |
| `tracking_id` | INT | PK | No | - | Partial key identifying a tracking event within a shipment. |
| `event_timestamp` | DATETIME | - | No | - | Exact timestamp when the tracking event occurred. |
| `location_details` | VARCHAR(255) | - | Yes | - | Optional GPS coordinates or checkpoint description. |
| `status_id` | INT | FK | No | `SHIPMENT_STATUS(status_id)` | References historical SHIPMENT_STATUS via Event_Records_Status. |
| `user_id` | INT | FK | No | `USER_ACCOUNT(user_id)` | References logging USER_ACCOUNT via Logged_By_User. |

## Subsystem 11: Alerts & Notifications

### Table: `NOTIFICATION_TYPE`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `notif_type_id` | INT | PK | No | - | Unique notification channel type identifier. |
| `type_name` | VARCHAR(50) | UQ | No | - | Delivery channel label (e.g., SMS, Email, System). |

### Table: `NOTIFICATION_TEMPLATE`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `template_id` | INT | PK | No | - | Unique notification template identifier. |
| `template_text` | VARCHAR(500) | - | No | - | Standardized alert message body template. |

### Table: `ALERT_RULE_TRIGGER`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Uses_Template)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `trigger_id` | INT | PK | No | - | Unique alert trigger rule identifier. |
| `trigger_name` | VARCHAR(100) | - | No | - | Descriptive rule name (e.g., Low Stock Alert). |
| `sql_condition` | VARCHAR(500) | - | No | - | Condition expression evaluated to fire the alert. |
| `template_id` | INT | FK | No | `NOTIFICATION_TEMPLATE(template_id)` | References NOTIFICATION_TEMPLATE via Uses_Template. |

### Table: `ALERT_LOG`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Fires_Alert)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `alert_id` | INT | PK | No | - | Unique generated alert instance identifier. |
| `generated_date` | DATETIME | - | No | - | Timestamp when the alert instance fired. |
| `is_resolved` | BOOLEAN | - | No | - | Indicates whether the alert has been acknowledged or resolved. |
| `trigger_id` | INT | FK | No | `ALERT_RULE_TRIGGER(trigger_id)` | References ALERT_RULE_TRIGGER via Fires_Alert. |

### Table: `ALERT_RECIPIENT`
*Mapping Rule:* Step 2: Weak Entity (Owner: ALERT_LOG via Dispatches_To) + Step 4: 1:N Mandatory (Receives_Alert, Delivered_Via_Channel)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `alert_id` | INT | PK, FK | No | `ALERT_LOG(alert_id)` | Owner PK; part of composite PK referencing ALERT_LOG. |
| `recipient_id` | INT | PK | No | - | Partial key identifying a recipient dispatch entry for an alert. |
| `sent_status` | VARCHAR(50) | - | No | - | Delivery status of the notification (e.g., Queued, Sent, Failed). |
| `user_id` | INT | FK | No | `USER_ACCOUNT(user_id)` | References recipient USER_ACCOUNT via Receives_Alert. |
| `notif_type_id` | INT | FK | No | `NOTIFICATION_TYPE(notif_type_id)` | References NOTIFICATION_TYPE via Delivered_Via_Channel. |

## Subsystem 12: Equipment & IoT Sensors

### Table: `EQUIPMENT_TYPE`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `equip_type_id` | INT | PK | No | - | Unique warehouse equipment type identifier. |
| `type_name` | VARCHAR(50) | UQ | No | - | Equipment class label (e.g., Forklift, RFID Scanner). |

### Table: `WAREHOUSE_EQUIPMENT`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Classifies_Equipment, Assigned_To_Warehouse)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `equipment_id` | INT | PK | No | - | Unique warehouse equipment asset identifier. |
| `serial_number` | VARCHAR(100) | UQ | No | - | Unique manufacturer hardware serial number. |
| `equip_type_id` | INT | FK | No | `EQUIPMENT_TYPE(equip_type_id)` | References EQUIPMENT_TYPE via Classifies_Equipment. |
| `warehouse_id` | INT | FK | No | `WAREHOUSE(warehouse_id)` | References assigned WAREHOUSE via Assigned_To_Warehouse. |

### Table: `EQUIPMENT_MAINTENANCE_LOG`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Has_Equipment_Maintenance, Maintained_By, Equip_Maint_Has_Type)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `equip_maint_id` | INT | PK | No | - | Unique equipment maintenance record identifier. |
| `service_date` | DATETIME | - | No | - | Timestamp when maintenance service was completed. |
| `cost` | DECIMAL(10,2) | - | No | - | Total maintenance cost. |
| `equipment_id` | INT | FK | No | `WAREHOUSE_EQUIPMENT(equipment_id)` | References serviced WAREHOUSE_EQUIPMENT via Has_Equipment_Maintenance. |
| `employee_id` | INT | FK | No | `EMPLOYEE(employee_id)` | References servicing EMPLOYEE via Maintained_By. |
| `maint_type_id` | INT | FK | No | `MAINTENANCE_TYPE(maint_type_id)` | References MAINTENANCE_TYPE via Equip_Maint_Has_Type. |

### Table: `SENSOR_TYPE`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `sensor_type_id` | INT | PK | No | - | Unique IoT sensor classification identifier. |
| `type_name` | VARCHAR(50) | UQ | No | - | Sensor type label (e.g., Thermometer, Hygrometer). |

### Table: `SENSOR_DEVICE`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Classifies_Sensor, Monitors_Zone)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `sensor_id` | INT | PK | No | - | Unique physical IoT sensor device identifier. |
| `mac_address` | VARCHAR(50) | UQ | No | - | Unique hardware network MAC address. |
| `sensor_type_id` | INT | FK | No | `SENSOR_TYPE(sensor_type_id)` | References SENSOR_TYPE via Classifies_Sensor. |
| `warehouse_id` | INT | FK | No | `WAREHOUSE_ZONE(warehouse_id)` | Part of composite FK to WAREHOUSE_ZONE via Monitors_Zone. |
| `zone_code` | VARCHAR(20) | FK | No | `WAREHOUSE_ZONE(zone_code)` | Part of composite FK to WAREHOUSE_ZONE via Monitors_Zone. |

### Table: `SENSOR_READING_LOG`
*Mapping Rule:* Step 2: Weak Entity (Owner: SENSOR_DEVICE via Records_Reading)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `sensor_id` | INT | PK, FK | No | `SENSOR_DEVICE(sensor_id)` | Owner PK; part of composite PK referencing SENSOR_DEVICE. |
| `reading_id` | INT | PK | No | - | Partial key identifying a telemetry reading for a sensor. |
| `reading_timestamp` | DATETIME | - | No | - | Exact timestamp of the telemetry reading. |
| `reading_value` | DECIMAL(8,2) | - | No | - | Measured numeric reading (e.g., temperature or humidity). |

## Subsystem 13: Analytics & Auditing

### Table: `SYSTEM_AUDIT_LOG`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `audit_id` | INT | PK | No | - | Unique system audit log entry identifier. |
| `action_performed` | VARCHAR(50) | - | No | - | Recorded operation (e.g., INSERT, UPDATE, DELETE). |
| `table_affected` | VARCHAR(100) | - | No | - | Database table affected by the action. |
| `timestamp` | DATETIME | - | No | - | Timestamp when the audited action occurred. |

### Table: `SYSTEM_AUDIT_LOG_USER`
*Mapping Rule:* Step 4: Binary 1:N Optional Many-side (Audits_User_Action: User_Account 1:N System_Audit_Log Optional)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `audit_id` | INT | PK, FK | No | `SYSTEM_AUDIT_LOG(audit_id)` | PK of optional N-side; references SYSTEM_AUDIT_LOG. |
| `user_id` | INT | FK | No | `USER_ACCOUNT(user_id)` | FK to 1-side; references acting USER_ACCOUNT. |

### Table: `REPORT_CONFIGURATION`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Configures_Report)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `report_id` | INT | PK | No | - | Unique saved report configuration identifier. |
| `report_name` | VARCHAR(150) | - | No | - | Display title of the saved report. |
| `sql_query_string` | VARCHAR(2000) | - | No | - | Stored SQL query string for executing the report. |
| `user_id` | INT | FK | No | `USER_ACCOUNT(user_id)` | References owning USER_ACCOUNT via Configures_Report. |

### Table: `KPI_METRIC_DEFINITION`
*Mapping Rule:* Step 1: Regular Entity

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `metric_id` | INT | PK | No | - | Unique KPI metric definition identifier. |
| `metric_name` | VARCHAR(100) | UQ | No | - | KPI name (e.g., Space Utilization, On-Time Delivery Rate). |

### Table: `KPI_SNAPSHOT`
*Mapping Rule:* Step 1: Regular Entity + Step 4: 1:N Mandatory (Measures_KPI)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `snapshot_id` | INT | PK | No | - | Unique KPI snapshot record identifier. |
| `snapshot_date` | DATE | - | No | - | Calendar date represented by the KPI snapshot. |
| `metric_value` | DECIMAL(10,2) | - | No | - | Calculated KPI metric value. |
| `metric_id` | INT | FK | No | `KPI_METRIC_DEFINITION(metric_id)` | References KPI_METRIC_DEFINITION via Measures_KPI. |

### Table: `KPI_SNAPSHOT_WAREHOUSE`
*Mapping Rule:* Step 4: Binary 1:N Optional Many-side (Evaluates_Warehouse: Warehouse 1:N KPI_Snapshot Optional)

| Column | Data Type | Key | Null | References | Description |
| --- | --- | --- | --- | --- | --- |
| `snapshot_id` | INT | PK, FK | No | `KPI_SNAPSHOT(snapshot_id)` | PK of optional N-side; references KPI_SNAPSHOT. |
| `warehouse_id` | INT | FK | No | `WAREHOUSE(warehouse_id)` | FK to 1-side; references evaluated WAREHOUSE. |
