## Requirement #1 (R#1): Requirements & Stakeholders Specification

### 1. System Overview

The **Warehouse & Logistics Management System (WLMS)** is an enterprise relational database platform implemented on **Microsoft SQL Server (T-SQL)** to unify multi-warehouse operations, supply chain execution, and operational monitoring. Organized across **13 integrated subsystems** (mapped to 85 normalized relational tables), the system manages user access and workforce scheduling, hierarchical warehouse storage layouts, product catalogs, bin-level inventory balances, inbound procurement and goods receiving, outbound order-to-cash fulfillment, customer returns, physical packaging, carrier fleets and routing, shipment tracking, automated alerts, equipment maintenance and IoT environmental telemetry, and system-wide auditing and KPI reporting.

---

### 2. Stakeholders and Their Requirements

* **Warehouse Manager**
* **Role:** Directs facility operations, storage utilization, staffing, and supply chain performance across warehouses.
* **Requirements:** Needs visibility into warehouse and zone capacity, low-stock reorder warnings, inbound and outbound fulfillment progress, maintenance spending, and historical KPI trends to guide operational decisions.


* **Inventory & Receiving Clerk**
* **Role:** Performs daily stock placement, cycle counts, bin adjustments, and incoming delivery verification at the receiving dock.
* **Requirements:** Needs fast product-to-bin location lookups, enforcement of bin weight and volume limits, reason-coded stock adjustment logging, and structured goods receipt verification against open purchase orders to flag rejected or damaged deliveries.


* **Procurement Officer**
* **Role:** Manages vendor relationships, supplier contracts, pricing history, and stock replenishment orders.
* **Requirements:** Needs access to approved supplier catalogs, vendor lead times, active contract terms, low-stock triggers, and end-to-end purchase order lifecycle tracking from approval through fulfillment.


* **Order Fulfillment & Packing Operator**
* **Role:** Picks outbound customer orders, packs items into shipping containers, and prepares dispatch paperwork.
* **Requirements:** Needs clear picking locations, standardized packaging classifications, traceable container records linking packed goods to specific sales order lines, and accurate packing slips for outbound shipments.


* **QA & Returns Inspector**
* **Role:** Manages reverse logistics, inspects returned merchandise, and determines final item disposition.
* **Requirements:** Needs structured return authorization records tied to original customer orders, standardized return reason and disposition codes, and item-level inspection logs recording pass/fail decisions and inspector notes.


* **Logistics, Dispatch & Fleet Coordinator**
* **Role:** Plans inbound and outbound transportation, carrier assignments, multi-stop routes, and asset servicing.
* **Requirements:** Needs verified vehicle payload limits, ordered route waypoints with distance and duration estimates, live shipment tracking updates to spot transit delays, and unified preventive and reactive maintenance histories for fleet vehicles and warehouse equipment.


* **Finance & Billing Officer**
* **Role:** Oversees customer invoicing, payment reconciliation, and supplier payment term compliance.
* **Requirements:** Needs immutable point-of-sale pricing on customer orders, one-to-one invoice tracking with due dates and billing statuses, and reconciled payment records across multiple payment methods with unique transaction references.


* **System Administrator & Analyst**
* **Role:** Maintains database security, alert rules, IoT sensor infrastructure, compliance auditing, and operational analytics.
* **Requirements:** Needs fine-grained role-based access control, configurable automated alerting across notification channels, continuous environmental telemetry logs for sensitive zones, immutable audit trails, and reusable saved reports alongside periodic KPI snapshots.


* **External Partners (Suppliers, Customers, and Third-Party Carriers)**
* **Role:** External supply chain participants supplying replenishment stock, purchasing products, and transporting cargo.
* **Requirements:** Suppliers require clear purchase order specifications, contract terms, and receipt feedback; customers require accurate multi-channel communication, order status updates, billing clarity, and structured returns processing; carriers require clear route destinations, container weights, and checkpoint status logging.



---

### 3. Business Requirements

* **BR-01 (Multi-Warehouse Spatial Governance):** Standardize physical storage across all warehouses down to zones, aisles, and bins while enforcing capacity, volume, and weight limits.
* **BR-02 (Inventory Accuracy & Replenishment Readiness):** Maintain accurate bin-level stock balances with auditable cycle counts and adjustments, alerting staff whenever aggregate stock falls to or below reorder thresholds.
* **BR-03 (Inbound Procurement Control):** Govern supplier replenishment through formal contracts, standardized payment terms, lifecycle-tracked purchase orders, and verified goods receipt inspections to prevent short-shipment losses.
* **BR-04 (Order-to-Cash Fulfillment & Billing):** Execute outbound sales orders accurately with locked point-of-sale pricing, one-to-one customer invoicing, and complete payment reconciliation across partial and full settlements.
* **BR-05 (Reverse Logistics & Quality Assurance):** Control customer returns through standardized authorization workflows, mandatory physical quality inspections, and auditable restock, repair, or scrap dispositions.
* **BR-06 (Packaging, Routing & Transit Visibility):** Provide unit-level container traceability, multi-stop route planning, and chronological shipment tracking across inbound and outbound movements to minimize delivery delays.
* **BR-07 (Asset Uptime & Environmental Compliance):** Protect operational continuity and temperature-sensitive inventory through unified vehicle and equipment maintenance logging alongside continuous zone-level IoT environmental monitoring.
* **BR-08 (Governance, Proactive Alerting & KPI Optimization):** Enforce least-privilege security, automate rule-based operational alerts, preserve audit trails, and track periodic KPI snapshots to drive continuous supply chain improvement.

---

### 4. System Functional Requirements

* **FR-01 (Subsystem 1 — Security, Users & HR):** Maintain centralized physical addresses, employee records, one-to-one system user accounts, role-based access control permissions, and staff shift schedules.
* **FR-02 (Subsystem 2 — Warehouse Infrastructure):** Model multiple warehouses and their nested storage hierarchy—classified zones, aisles, and barcoded bins with weight and volume limits—along with optional staff-to-warehouse assignments.
* **FR-03 (Subsystem 3 — Product Master Data):** Manage hierarchical product categories, standardized units of measure, unique product catalog entries with reorder thresholds, historical unit pricing, and multi-supplier sourcing with vendor codes and lead times.
* **FR-04 (Subsystem 4 — Inventory Operations):** Track real-time product quantities per bin with cycle-count timestamps and record every positive or negative stock modification using standardized adjustment reasons and user attribution.
* **FR-05 (Subsystem 5 — Procurement & Purchasing):** Store supplier SLA contracts and payment terms, manage purchase orders and their line items across lifecycle statuses, and reconcile incoming deliveries through goods receipt notes tracking received, accepted, and rejected quantities.
* **FR-06 (Subsystem 6 — Order Management & Fulfillment):** Maintain customer profiles with typed multi-channel contacts, process sales orders and line items with locked sale prices, issue customer invoices, and record multi-method payment transactions.
* **FR-07 (Subsystem 7 — Returns Management / RMA):** Process customer return requests tied to original orders with standardized return reasons and dispositions, track returned line items, and record one-to-one employee quality inspection outcomes.
* **FR-08 (Subsystem 8 — Packaging & Handling):** Classify packaging formats and physical container conditions, register barcoded handling units with gross weights, link packed contents to outbound sales order lines, and generate packing slips.
* **FR-09 (Subsystem 9 — Carrier & Logistics):** Register third-party carriers, classify fleet vehicles with payload capacities, define origin-to-destination routes with ordered intermediate stops and travel estimates, and log vehicle maintenance services.
* **FR-10 (Subsystem 10 — Shipping & Tracking):** Schedule and classify inbound, outbound, and transfer shipments assigned to routes and vehicles, associate shipments with inbound purchase orders, handling units, and packing slips, and log sequential transit tracking events.
* **FR-11 (Subsystem 11 — Alerts & Notifications):** Manage delivery channels, reusable message templates, and configurable SQL-based alert rules, logging fired alerts, resolution states, and per-user notification delivery statuses.
* **FR-12 (Subsystem 12 — Equipment & IoT Sensors):** Maintain a warehouse equipment registry and technician maintenance logs sharing standardized maintenance types, alongside zone-mounted IoT sensor devices that archive continuous environmental readings.
* **FR-13 (Subsystem 13 — Analytics & Auditing):** Record automated and user-triggered database audit logs, store user-defined custom report queries, and preserve standardized KPI definitions with periodic warehouse-level and enterprise-wide performance snapshots.

---

### 5. System Non-Functional Requirements

* **NFR-01 (Data & Referential Integrity):** Enforce strict primary keys, composite foreign keys, uniqueness constraints on natural and hardware identifiers, and domain check constraints (such as non-negative capacities, quantities, prices, and valid date ranges) across all 85 tables in Microsoft SQL Server.
* **NFR-02 (RBAC Security):** Enforce least-privilege access through role-based permission assignments, secure hashed credential storage, and database-level role controls that restrict sensitive operational and financial data to authorized personnel.
* **NFR-03 (Auditability & Traceability):** Preserve tamper-evident chronological records for inventory adjustments, pricing changes, quality inspections, shipment checkpoints, and system modifications, ensuring clear accountability for both user actions and automated system tasks.
* **NFR-04 (Performance & Scalability):** Support high-frequency operational lookups and rapidly growing telemetry, tracking, and audit logs through targeted indexing on foreign keys and timestamps, with readiness for time-based table partitioning in SQL Server.
* **NFR-05 (ACID Transactional Reliability):** Execute multi-table operational workflows—including bin transfers, goods receipt posting, invoice payment settlement, and return restocking—within atomic T-SQL transactions to prevent partial updates and guarantee consistent inventory and financial state.