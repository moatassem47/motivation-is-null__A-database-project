import { useEffect, useState } from 'react';
import {
  Activity, AlertTriangle, ArrowDownRight, ArrowUpRight, Boxes, ChevronDown,
  CircleHelp, Clock3, Command, Layers3, LayoutDashboard, MapPinned, Package,
  RefreshCw, Search, Settings2, Truck, Warehouse, X
} from 'lucide-react';

const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:4000';
const navigation = [
  { id: 'overview', label: 'Overview', icon: LayoutDashboard },
  { id: 'inventory', label: 'Inventory', icon: Boxes },
  { id: 'orders', label: 'Purchase orders', icon: Package },
  { id: 'shipments', label: 'Shipments', icon: Truck },
  { id: 'alerts', label: 'Alerts', icon: AlertTriangle }
];

const numberFormat = new Intl.NumberFormat('en-US');
const dateFormat = new Intl.DateTimeFormat('en-US', { month: 'short', day: 'numeric', year: 'numeric' });

async function request(path) {
  const response = await fetch(`${API_URL}${path}`);
  const payload = await response.json();
  if (!response.ok) throw new Error(payload.message || 'The API could not complete this request.');
  return payload;
}

function formatDate(value) {
  return value ? dateFormat.format(new Date(value)) : '—';
}

function App() {
  const [activePage, setActivePage] = useState('overview');
  const [dataset, setDataset] = useState({});
  const [connection, setConnection] = useState('checking');
  const [loading, setLoading] = useState(true);
  const [notice, setNotice] = useState('');
  const [search, setSearch] = useState('');
  const [lastUpdated, setLastUpdated] = useState(null);

  async function refresh() {
    setLoading(true);
    try {
      const health = await request('/api/health');
      setConnection(health.database);
      const [dashboard, inventory, orders, shipments, alerts] = await Promise.all([
        request('/api/dashboard'), request('/api/inventory'), request('/api/purchase-orders'),
        request('/api/shipments'), request('/api/alerts')
      ]);
      setDataset({ dashboard, inventory, orders, shipments, alerts });
      setNotice('');
      setLastUpdated(new Date());
    } catch (error) {
      setConnection('disconnected');
      setNotice(error.message);
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => { refresh(); }, []);

  async function searchInventory(value) {
    setSearch(value);
    try {
      const rows = await request(`/api/inventory?search=${encodeURIComponent(value)}`);
      setDataset((current) => ({ ...current, inventory: rows }));
    } catch (error) {
      setNotice(error.message);
    }
  }

  const active = navigation.find((item) => item.id === activePage);
  const metrics = dataset.dashboard?.metrics;

  return (
    <div className="app-shell">
      <aside className="sidebar">
        <a className="brand" href="#overview" onClick={() => setActivePage('overview')}>
          <span className="brand-mark"><Warehouse size={19} strokeWidth={2.2} /></span>
          <span className="brand-copy"><strong>FIELDWORK</strong><small>WAREHOUSE SYSTEMS</small></span>
        </a>
        <div className="workspace-switcher">
          <span className="workspace-dot" />
          <span><strong>North Hub</strong><small>Warehouse 01</small></span>
          <ChevronDown size={15} />
        </div>
        <div className="nav-caption">WORKSPACE</div>
        <nav className="primary-nav" aria-label="Main navigation">
          {navigation.map(({ id, label, icon: Icon }) => (
            <button key={id} className={`nav-item ${activePage === id ? 'selected' : ''}`} onClick={() => setActivePage(id)}>
              <Icon size={17} strokeWidth={1.8} />
              <span>{label}</span>
              {id === 'alerts' && Number(metrics?.openAlerts) > 0 && <span className="nav-count">{metrics.openAlerts}</span>}
            </button>
          ))}
        </nav>
        <div className="sidebar-bottom">
          <div className="sidebar-status"><span className={`status-light ${connection}`} />
            <span><strong>{connection === 'connected' ? 'System online' : connection === 'checking' ? 'Connecting' : 'Database offline'}</strong><small>SQL Server · WarehouseLogisticsDB</small></span>
          </div>
          <button className="nav-item muted-nav"><Settings2 size={17} /><span>Settings</span></button>
          <div className="profile-row"><div className="avatar">OP</div><span><strong>Operations</strong><small>Administrator</small></span><ChevronDown size={15} /></div>
        </div>
      </aside>

      <main className="main-area">
        <header className="topbar">
          <div className="breadcrumbs"><span>Workspace</span><span className="crumb-slash">/</span><strong>{active?.label}</strong></div>
          <div className="topbar-actions">
            <div className="search-box"><Search size={16} /><input aria-label="Search inventory" placeholder="Search inventory" value={search} onChange={(event) => searchInventory(event.target.value)} /><kbd><Command size={11} /> K</kbd></div>
            <button className="icon-button" title="Refresh data" aria-label="Refresh data" onClick={refresh} disabled={loading}><RefreshCw size={16} className={loading ? 'spinning' : ''} /></button>
            <button className="help-button" title="Help" aria-label="Help"><CircleHelp size={17} /></button>
          </div>
        </header>

        <div className="content-wrap">
          {notice && <div className="connection-notice"><span><AlertTriangle size={16} />{notice}</span><button aria-label="Dismiss message" onClick={() => setNotice('')}><X size={15} /></button></div>}
          <div className="page-heading">
            <div><div className="eyebrow">OPERATIONS / {activePage.toUpperCase()}</div><h1>{activePage === 'overview' ? 'Good morning, team.' : active?.label}</h1><p>{activePage === 'overview' ? 'Here’s what’s moving across your warehouse today.' : pageDescription(activePage)}</p></div>
            <div className="heading-meta"><span className={`connection-pill ${connection}`}><i />{connection === 'connected' ? 'Live data' : connection === 'checking' ? 'Connecting' : 'Offline'}</span><span className="updated-label">{lastUpdated ? `Updated ${lastUpdated.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}` : 'Awaiting connection'}</span></div>
          </div>

          {activePage === 'overview' && <Overview metrics={metrics} dashboard={dataset.dashboard} orders={dataset.orders} loading={loading} setActivePage={setActivePage} />}
          {activePage === 'inventory' && <Inventory rows={dataset.inventory || []} loading={loading} />}
          {activePage === 'orders' && <PurchaseOrders rows={dataset.orders || []} loading={loading} />}
          {activePage === 'shipments' && <Shipments rows={dataset.shipments || []} loading={loading} />}
          {activePage === 'alerts' && <Alerts rows={dataset.alerts || []} loading={loading} />}
          <footer className="page-footer"><span><span className="footer-pulse" /> All systems operational</span><span>FIELDWORK LOGISTICS <b>·</b> {new Date().getFullYear()}</span></footer>
        </div>
      </main>
    </div>
  );
}

function pageDescription(page) {
  return ({ inventory: 'Stock levels, locations, and replenishment thresholds.', orders: 'Inbound purchasing across suppliers and receiving locations.', shipments: 'Outbound and inbound freight currently on the move.', alerts: 'Exceptions and rule triggers that need attention.' })[page] || '';
}

function Overview({ metrics, dashboard, orders, loading, setActivePage }) {
  const cards = [
    { title: 'Units on hand', value: metrics?.unitsOnHand, icon: Boxes, note: 'Across all recorded stock', tone: 'green' },
    { title: 'Active SKUs', value: metrics?.skuCount, icon: Layers3, note: 'Catalogued products', tone: 'blue' },
    { title: 'Open purchase orders', value: metrics?.openPurchaseOrders, icon: Package, note: 'Awaiting completion', tone: 'orange' },
    { title: 'Shipments in motion', value: metrics?.activeShipments, icon: Truck, note: 'Not yet delivered', tone: 'plum' }
  ];
  const categories = dashboard?.stockByCategory || [];
  const maxUnits = Math.max(...categories.map((item) => Number(item.units)), 1);

  return <>
    <section className="metrics-grid">
      {cards.map(({ title, value, icon: Icon, note, tone }, index) => <article key={title} className={`metric-card delay-${index}`}>
        <div className="metric-top"><span>{title}</span><span className={`metric-icon ${tone}`}><Icon size={17} /></span></div>
        <div className="metric-value">{loading && value == null ? <span className="skeleton value-skeleton" /> : numberFormat.format(Number(value || 0))}</div>
        <div className="metric-note">{note}</div>
      </article>)}
    </section>
    <div className="overview-grid">
      <section className="panel stock-panel">
        <div className="panel-heading"><div><span className="section-index">01 / STOCK PROFILE</span><h2>Inventory by category</h2></div><button className="text-action" onClick={() => setActivePage('inventory')}>View inventory <ArrowUpRight size={14} /></button></div>
        {categories.length ? <div className="category-chart">{categories.map((item, index) => <div className="bar-row" key={item.category}><span className="bar-name">{item.category}</span><div className="bar-track"><div className={`bar-fill bar-${index % 5}`} style={{ width: `${Math.max(3, (Number(item.units) / maxUnits) * 100)}%` }} /></div><strong>{numberFormat.format(Number(item.units))}</strong></div>)}</div> : <EmptyState loading={loading} icon={Boxes} title="No stock to chart" text="Category totals will appear when inventory records are added." />}
        <div className="chart-footnote"><span><i className="legend-dot" /> Units currently on hand</span><span>LIVE FROM DATABASE</span></div>
      </section>
      <section className="panel attention-panel">
        <div className="panel-heading"><div><span className="section-index">02 / ATTENTION</span><h2>Needs a look</h2></div><span className="attention-number">{numberFormat.format(Number(metrics?.openAlerts || 0))}</span></div>
        <div className="attention-row"><div className="attention-icon alert-tone"><AlertTriangle size={17} /></div><div><strong>Open alerts</strong><small>Unresolved system exceptions</small></div><span className="attention-value">{numberFormat.format(Number(metrics?.openAlerts || 0))}</span></div>
        <div className="attention-row"><div className="attention-icon order-tone"><Clock3 size={17} /></div><div><strong>Inbound orders</strong><small>Purchase orders in progress</small></div><span className="attention-value">{numberFormat.format(Number(metrics?.openPurchaseOrders || 0))}</span></div>
        <button className="attention-link" onClick={() => setActivePage('alerts')}>Open alert center <ArrowUpRight size={14} /></button>
      </section>
      <section className="panel activity-panel">
        <div className="panel-heading"><div><span className="section-index">03 / RECENT EVENTS</span><h2>Latest activity</h2></div><Activity size={17} className="heading-icon" /></div>
        {dashboard?.activity?.length ? <div className="activity-list">{dashboard.activity.map((item) => <div className="activity-row" key={item.id}><span className="activity-marker" /><div className="activity-copy"><strong>{item.status}</strong><small>{item.location || 'Location not recorded'}{item.employee ? ` · ${item.employee}` : ''}</small></div><time>{formatDate(item.eventTime)}</time></div>)}</div> : <EmptyState loading={loading} icon={Activity} title="Nothing logged yet" text="Shipment tracking events will show up here." />}
      </section>
      <section className="panel orders-panel">
        <div className="panel-heading"><div><span className="section-index">04 / INBOUND</span><h2>Recent purchase orders</h2></div><button className="text-action" onClick={() => setActivePage('orders')}>All orders <ArrowUpRight size={14} /></button></div>
        {(orders || []).length ? <div className="mini-order-list">{orders.slice(0, 4).map((order) => <div className="mini-order-row" key={order.id}><div className="po-tag">PO-{order.id}</div><div className="mini-order-copy"><strong>{order.supplier}</strong><small>{order.warehouse} · {formatDate(order.expectedDate)}</small></div><StatusPill value={order.status} /></div>)}</div> : <EmptyState loading={loading} icon={Package} title="No purchase orders" text="New supplier orders will appear here." />}
      </section>
    </div>
  </>;
}

function Inventory({ rows, loading }) {
  return <section className="panel table-panel"><div className="panel-heading"><div><span className="section-index">PRODUCT CATALOG</span><h2>Stock overview</h2></div><div className="table-tools"><span>{numberFormat.format(rows.length)} products</span><button className="filter-button"><Settings2 size={15} />Filters</button></div></div>
    {rows.length ? <div className="table-scroll"><table><thead><tr><th>SKU / PRODUCT</th><th>CATEGORY</th><th>ON HAND</th><th>REORDER AT</th><th>LOCATION</th><th>STOCK STATE</th></tr></thead><tbody>{rows.map((row) => { const low = row.reorderPoint != null && Number(row.quantity) <= Number(row.reorderPoint); return <tr key={row.id}><td><strong className="primary-cell">{row.product}</strong><small className="sub-cell mono">{row.sku}</small></td><td>{row.category}</td><td><strong>{numberFormat.format(Number(row.quantity))}</strong> <span className="unit-label">{row.unit || 'units'}</span></td><td>{row.reorderPoint ?? '—'}</td><td className="location-cell">{row.locations || 'Unassigned'}</td><td><StatusPill value={low ? 'Low stock' : 'In stock'} /></td></tr>; })}</tbody></table></div> : <EmptyState loading={loading} icon={Boxes} title={loading ? 'Loading inventory' : 'No products found'} text={loading ? 'Connecting to the product catalog.' : 'Try a different search or add products to the SQL catalog.'} />}
  </section>;
}

function PurchaseOrders({ rows, loading }) {
  return <section className="panel table-panel"><div className="panel-heading"><div><span className="section-index">PROCUREMENT</span><h2>Inbound purchase orders</h2></div><div className="table-tools"><span>{numberFormat.format(rows.length)} orders</span><span className="neutral-chip"><ArrowDownRight size={13} /> Supplier deliveries</span></div></div>
    {rows.length ? <div className="table-scroll"><table><thead><tr><th>ORDER</th><th>SUPPLIER</th><th>DESTINATION</th><th>ORDERED</th><th>EXPECTED</th><th>LINES</th><th>STATUS</th></tr></thead><tbody>{rows.map((row) => <tr key={row.id}><td><strong className="mono">PO-{row.id}</strong></td><td><strong className="primary-cell">{row.supplier}</strong></td><td>{row.warehouse}</td><td>{formatDate(row.orderDate)}</td><td>{formatDate(row.expectedDate)}</td><td>{row.lineCount}</td><td><StatusPill value={row.status} /></td></tr>)}</tbody></table></div> : <EmptyState loading={loading} icon={Package} title="No purchase orders" text="Purchase orders will appear when they are recorded in the database." />}
  </section>;
}

function Shipments({ rows, loading }) {
  return <section className="panel table-panel"><div className="panel-heading"><div><span className="section-index">FREIGHT MOVEMENT</span><h2>Shipment board</h2></div><div className="table-tools"><span>{numberFormat.format(rows.length)} shipments</span><span className="neutral-chip"><MapPinned size={13} /> Route visibility</span></div></div>
    {rows.length ? <div className="table-scroll"><table><thead><tr><th>SHIPMENT</th><th>TYPE</th><th>CARRIER / VEHICLE</th><th>DISTANCE</th><th>DEPARTURE</th><th>STATUS</th></tr></thead><tbody>{rows.map((row) => <tr key={row.id}><td><strong className="mono">SHP-{row.id}</strong></td><td>{row.type}</td><td><strong className="primary-cell">{row.carrier}</strong><small className="sub-cell mono">{row.vehicle}</small></td><td>{row.distanceKm == null ? '—' : `${numberFormat.format(Number(row.distanceKm))} km`}</td><td>{formatDate(row.actualDeparture || row.scheduledDeparture)}</td><td><StatusPill value={row.status} /></td></tr>)}</tbody></table></div> : <EmptyState loading={loading} icon={Truck} title="No shipments recorded" text="Scheduled freight and live shipments will appear here." />}
  </section>;
}

function Alerts({ rows, loading }) {
  const unresolved = rows.filter((row) => !row.isResolved);
  return <section className="panel table-panel"><div className="panel-heading"><div><span className="section-index">EXCEPTION MANAGEMENT</span><h2>Alert center</h2></div><div className="table-tools"><span className="alert-count"><i />{numberFormat.format(unresolved.length)} unresolved</span></div></div>
    {rows.length ? <div className="table-scroll"><table><thead><tr><th>RULE / TRIGGER</th><th>GENERATED</th><th>RECIPIENTS</th><th>STATE</th></tr></thead><tbody>{rows.map((row) => <tr key={row.id}><td><strong className="primary-cell">{row.alert}</strong><small className="sub-cell mono">ALERT-{row.id}</small></td><td>{formatDate(row.generatedDate)}</td><td>{row.recipients}</td><td><StatusPill value={row.isResolved ? 'Resolved' : 'Open'} /></td></tr>)}</tbody></table></div> : <EmptyState loading={loading} icon={AlertTriangle} title="Clear skies" text="There are no alert records to review." />}
  </section>;
}

function StatusPill({ value }) {
  const label = String(value || 'Unknown');
  const normalized = label.toLowerCase();
  const tone = normalized.includes('low') || normalized.includes('open') || normalized.includes('pending') || normalized.includes('delay') ? 'warning' : normalized.includes('deliver') || normalized.includes('received') || normalized.includes('stock') || normalized.includes('resolv') || normalized.includes('closed') ? 'success' : normalized.includes('transit') || normalized.includes('progress') || normalized.includes('dispatch') ? 'info' : 'neutral';
  return <span className={`status-pill ${tone}`}><i />{label}</span>;
}

function EmptyState({ loading, icon: Icon, title, text }) {
  return <div className="empty-state"><span className="empty-icon">{loading ? <RefreshCw size={18} className="spinning" /> : <Icon size={18} />}</span><strong>{title}</strong><span>{text}</span></div>;
}

export default App;