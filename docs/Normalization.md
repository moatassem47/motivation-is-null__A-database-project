## Requirement #4 (R#4): Database Normalization

### 1. Normalization Proof (1NF, 2NF, 3NF by Structural Pattern)

The frozen 85-table Warehouse & Logistics Management System (WLMS) schema across 13 subsystems satisfies 1NF, 2NF, and 3NF through consistent structural patterns derived from our 7-step ER-to-Relational Mapping:

* **First Normal Form (1NF — Atomicity & Repeating Groups):** Every column holds atomic values; composite attributes are flattened (e.g., `Full_Name` into `first_name` and `last_name` in `EMPLOYEE`; `Street_Address` into `street_1` and `street_2` in `ADDRESS`), repeating groups are extracted into child tables (e.g., `CUSTOMER_CONTACT`, `SALES_ORDER_LINE_ITEM`, `SHIPMENT_LINE_ITEM`), and derived attributes (`shift_duration`, `rejected_qty`, `total_amount`) are omitted from base tables.
* **Second Normal Form (2NF — No Partial Dependencies):** Every non-key attribute depends functionally on the entire Primary Key across all three structural categories:
* **65 single-column PK tables** (e.g., `WAREHOUSE`, `PRODUCT`, `SHIPMENT`) have indivisible keys and satisfy 2NF automatically.
* **16 composite-PK weak entities and attributed M:N junctions** (e.g., `WAREHOUSE_ZONE`, `PO_LINE_ITEM`, `PRODUCT_SUPPLIER`) store only non-key attributes dependent on the full composite key.
* **4 all-key tables** (e.g., `USER_ROLE`, `EMPLOYEE_SHIFT`, `AISLE`) contain no non-key attributes and therefore cannot have partial dependencies.


* **Third Normal Form (3NF — No Transitive Dependencies):** Every non-key attribute depends solely on the Primary Key because descriptive classifications are isolated in dedicated lookup tables (e.g., `ZONE_TYPE`, `ORDER_STATUS`, `MAINTENANCE_TYPE`) and parent attributes reside strictly in their owning entities (e.g., `ADDRESS`, `CUSTOMER_PROFILE`, `CARRIER`).

---

### 2. Prevention of Data Anomalies

* **Insertion Anomaly:** Separating `PRODUCT` and `SUPPLIER` from `PRODUCT_SUPPLIER` allows onboarding a new vendor or registering a product independently without requiring both keys simultaneously.
* **Update Anomaly:** Isolating classifications and parent attributes in single-source tables (e.g., `ZONE_TYPE`, `CUSTOMER_PROFILE`) ensures that renaming a zone type or customer updates one row rather than risking conflicting duplicates.
* **Deletion Anomaly:** Keeping master catalog fields in `PRODUCT` separate from `SALES_ORDER_LINE_ITEM` guarantees that cancelling or deleting an order line never erases product records.

---

### 3. Design Notes on Frozen-Schema Edge Cases

* **`ADDRESS` (`postal_code` with `city`, `state`, `country`):** These columns remain together as a standard 3NF boundary because international postal codes are not universally deterministic of a single city or state.
* **`BIN` (4-part PK with unique `bin_barcode`):** `BIN` preserves its hierarchical weak-entity primary key `(warehouse_id, zone_code, aisle_number, bin_barcode)` per Elmasri Step 2 while enforcing a `UNIQUE` constraint on `bin_barcode` for unambiguous barcode scanning.
* **`INVOICE` & `RETURN_REQUEST` (`order_id` + `customer_id`):** Retaining `customer_id` alongside `order_id` models real-world B2B rules where a corporate parent account is billed directly or an authorized branch initiates an RMA.
* **`GRN_LINE_ITEM` (`po_id`, `po_line_id` + `product_id`):** Retaining `product_id` captures the exact physical SKU verified at the receiving dock, including vendor-approved substitutes or mis-shipped items.

---

Across all 13 operational subsystems, all 85 mapped relational tables in the frozen R#3 schema comply with 1NF, 2NF, and 3NF. Together, these structural patterns enforce referential integrity, prevent update anomalies, and provide a clean foundation for Microsoft SQL Server implementation and reporting.