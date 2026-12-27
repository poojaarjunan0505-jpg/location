import { useEffect, useMemo, useState } from 'react';
import {
  Filter,
  Map as MapIcon,
  Menu,
  Search,
  X,
} from 'lucide-react';
import { API_CONFIG, openStreetViewInGoogleMaps } from './config/apiConfig';
import {
  VEHICLE_TYPES,
  apiFetchVehicles,
  connectLiveSocket,
  createInitialFleet,
  stepSimulation,
} from './services/fleetStore';
import SidebarDrawer from './components/SidebarDrawer';
import StatusSummaryBar from './components/StatusSummaryBar';
import VehicleCard from './components/VehicleCard';
import QuickActionSheet from './components/QuickActionSheet';
import LoginPage from './pages/LoginPage';
import LiveMapPage from './pages/LiveMapPage';
import HistoryPlaybackPage from './pages/HistoryPlaybackPage';
import {
  AlertsPage,
  AnalyticsPage,
  CheckDocPage,
  ContactPage,
  FuelPricePage,
  GeofencePage,
  NewVehiclePage,
  ReportsPage,
  SettingsPage,
  TicketsPage,
} from './pages/FeaturePages';

const TITLES = {
  dashboard: 'Dashboard',
  live_map: 'Live Satellite Map',
  history: 'History Playback',
  analytics: 'Analytics Dashboard',
  new_vehicle: 'New Vehicle',
  reports: 'Reports',
  geofence: 'Geofence',
  fuel_price: 'Fuel Price',
  alerts: 'Notifications & Alerts',
  raise_ticket: 'Raise Ticket',
  answer_ticket: 'Answer Ticket',
  check_license: 'Check License',
  check_rc: 'Check RC',
  settings: 'Settings',
  contact_us: 'Contact Us',
};

export default function App() {
  const initial = useMemo(() => createInitialFleet(), []);

  const [session, setSession] = useState(null);
  const [mockMode, setMockMode] = useState(API_CONFIG.defaultMockMode);
  const [apiBaseUrl, setApiBaseUrl] = useState(API_CONFIG.baseUrl);
  const [page, setPage] = useState('dashboard');
  const [drawerOpen, setDrawerOpen] = useState(false);

  const [fleet, setFleet] = useState(() => ({
    vehicles: initial.vehicles,
    history: initial.history,
  }));
  const vehicles = fleet.vehicles;
  const history = fleet.history;
  const setVehicles = (updater) =>
    setFleet((prev) => ({
      ...prev,
      vehicles: typeof updater === 'function' ? updater(prev.vehicles) : updater,
    }));
  const [geofences, setGeofences] = useState(initial.geofences);
  const [alerts, setAlerts] = useState(initial.alerts);
  const [tickets, setTickets] = useState(initial.tickets);
  const [dieselPrice, setDieselPrice] = useState(92.4);
  const [petrolPrice, setPetrolPrice] = useState(100.75);

  const [statusFilter, setStatusFilter] = useState('all');
  const [typeFilter, setTypeFilter] = useState('all');
  const [showSearch, setShowSearch] = useState(false);
  const [showTypeBar, setShowTypeBar] = useState(false);
  const [searchQuery, setSearchQuery] = useState('');
  const [sheetVehicle, setSheetVehicle] = useState(null);
  const [mapFocusId, setMapFocusId] = useState(null);
  const [historyVehicle, setHistoryVehicle] = useState(null);
  const [showGeofences, setShowGeofences] = useState(true);
  const [toast, setToast] = useState('');

  const notify = (msg) => {
    setToast(msg);
    setTimeout(() => setToast(''), 2800);
  };

  // Live simulation loop (demo mode) or real Socket.IO + REST (live mode)
  useEffect(() => {
    if (!session) return;
    if (mockMode) {
      const id = setInterval(() => {
        setFleet((prev) => stepSimulation(prev.vehicles, prev.history));
      }, 3000);
      return () => clearInterval(id);
    }

    let active = true;
    apiFetchVehicles(apiBaseUrl, session.token)
      .then((list) => {
        if (active) setVehicles(list);
      })
      .catch((err) => notify(`Backend error: ${err.message}`));

    const socket = connectLiveSocket(session.token, (updated) => {
      setVehicles((prev) => {
        const idx = prev.findIndex((v) => v.id === updated.id);
        if (idx >= 0) {
          const copy = [...prev];
          copy[idx] = updated;
          return copy;
        }
        return [updated, ...prev];
      });
    });

    return () => {
      active = false;
      socket.disconnect();
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, mockMode, apiBaseUrl]);

  const filteredVehicles = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    return vehicles.filter((v) => {
      if (statusFilter !== 'all' && v.status !== statusFilter) return false;
      if (typeFilter !== 'all' && v.type !== typeFilter) return false;
      if (q) {
        const hit =
          v.plateNumber.toLowerCase().includes(q) ||
          v.modelName.toLowerCase().includes(q) ||
          v.type.toLowerCase().includes(q) ||
          v.address.toLowerCase().includes(q);
        if (!hit) return false;
      }
      return true;
    });
  }, [vehicles, statusFilter, typeFilter, searchQuery]);

  const toggleEngineLock = (vehicleId) => {
    setVehicles((prev) =>
      prev.map((v) => {
        if (v.id !== vehicleId) return v;
        const locking = !v.engineLocked;
        setAlerts((a) => [
          {
            id: `a_${Date.now()}`,
            plate: v.plateNumber,
            type: locking ? 'Engine Locked' : 'Engine Unlocked',
            message: locking
              ? 'Remote immobilizer command queued via MQTT.'
              : 'Remote unlock command queued via MQTT.',
            color: locking ? '#6a1b9a' : '#28a745',
            timestamp: Date.now(),
          },
          ...a,
        ]);
        notify(`${v.plateNumber}: Engine ${locking ? 'locked' : 'unlocked'}`);
        return {
          ...v,
          engineLocked: locking,
          ignitionOn: locking ? false : v.ignitionOn,
          speedKmh: locking ? 0 : v.speedKmh,
          status: locking ? 'stopped' : v.status,
          lastUpdated: Date.now(),
        };
      })
    );
  };

  const handleQuickAction = (action, v) => {
    switch (action) {
      case 'live_map':
      case 'parking':
      case 'nearby':
        setMapFocusId(v.id);
        setPage('live_map');
        break;
      case 'history':
        setHistoryVehicle(v);
        setPage('history');
        break;
      case 'reports':
        setPage('reports');
        break;
      case 'analytics':
        setPage('analytics');
        break;
      case 'notification':
        setPage('alerts');
        break;
      case 'street_view':
        openStreetViewInGoogleMaps(v.latitude, v.longitude);
        break;
      case 'share':
        navigator.clipboard?.writeText(
          `https://www.google.com/maps/search/?api=1&query=${v.latitude.toFixed(5)},${v.longitude.toFixed(5)}`
        );
        notify('Google Maps live location link copied!');
        break;
      case 'lock':
        toggleEngineLock(v.id);
        break;
      default:
        break;
    }
  };

  if (!session) {
    return (
      <LoginPage
        mockMode={mockMode}
        apiBaseUrl={apiBaseUrl}
        onLogin={(s) => setSession(s)}
      />
    );
  }

  return (
    <div className="app-shell">
      <SidebarDrawer
        open={drawerOpen}
        onClose={() => setDrawerOpen(false)}
        activePage={page}
        onNavigate={(next) => {
          if (next === 'live_map') setMapFocusId(null);
          setPage(next);
        }}
        username={session.username}
        mockMode={mockMode}
        onLogout={() => setSession(null)}
      />

      <div className="main-area">
        <header className="topbar">
          <button
            type="button"
            className="icon-btn mobile-only"
            aria-label="Open menu"
            onClick={() => setDrawerOpen(true)}
          >
            <Menu size={22} />
          </button>

          {page === 'dashboard' && showSearch ? (
            <input
              type="search"
              className="topbar-search"
              autoFocus
              placeholder="Search plate, bus, lorry, address..."
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
            />
          ) : (
            <h1 className="topbar-title">
              {page === 'history' && historyVehicle
                ? `History · ${historyVehicle.plateNumber}`
                : TITLES[page] || 'Dashboard'}
            </h1>
          )}

          {page === 'dashboard' && (
            <>
              <button
                type="button"
                className="icon-btn"
                aria-label="Search vehicles"
                onClick={() => {
                  setShowSearch((s) => !s);
                  if (showSearch) setSearchQuery('');
                }}
              >
                {showSearch ? <X size={20} /> : <Search size={20} />}
              </button>
              <button
                type="button"
                className="icon-btn"
                aria-label="Filter by vehicle type"
                onClick={() => setShowTypeBar((s) => !s)}
              >
                <Filter size={20} />
              </button>
            </>
          )}

          {page === 'live_map' && (
            <button
              type="button"
              className="icon-btn"
              title="Toggle geofences"
              aria-label="Toggle geofences"
              onClick={() => setShowGeofences((g) => !g)}
            >
              <MapIcon size={20} />
            </button>
          )}
        </header>

        <main className="content-wrap">
          {page === 'dashboard' && (
            <>
              <StatusSummaryBar
                vehicles={vehicles}
                selected={statusFilter}
                onSelect={setStatusFilter}
              />

              {showTypeBar && (
                <div className="filter-chips">
                  <button
                    type="button"
                    className={`chip ${typeFilter === 'all' ? 'active' : ''}`}
                    onClick={() => setTypeFilter('all')}
                  >
                    All Types
                  </button>
                  {VEHICLE_TYPES.map((t) => (
                    <button
                      key={t}
                      type="button"
                      className={`chip ${typeFilter === t ? 'active' : ''}`}
                      onClick={() => setTypeFilter(t)}
                      style={{ textTransform: 'capitalize' }}
                    >
                      {t}
                    </button>
                  ))}
                </div>
              )}

              {filteredVehicles.length === 0 ? (
                <div className="page-pad" style={{ textAlign: 'center', color: '#6b6575' }}>
                  No vehicles match the selected filter.
                </div>
              ) : (
                <div className="vehicle-grid">
                  {filteredVehicles.map((v) => (
                    <VehicleCard key={v.id} vehicle={v} onClick={setSheetVehicle} />
                  ))}
                </div>
              )}

              <button
                type="button"
                className="fab-map"
                onClick={() => {
                  setMapFocusId(null);
                  setPage('live_map');
                }}
              >
                <MapIcon size={18} /> Live Map
              </button>
            </>
          )}

          {page === 'live_map' && (
            <LiveMapPage
              vehicles={vehicles}
              history={history}
              geofences={geofences}
              initialVehicleId={mapFocusId}
              showGeofences={showGeofences}
              onToggleLock={toggleEngineLock}
              onOpenHistory={(v) => {
                setHistoryVehicle(v);
                setPage('history');
              }}
            />
          )}

          {page === 'history' && historyVehicle && (
            <HistoryPlaybackPage
              vehicle={historyVehicle}
              points={history[historyVehicle.id] || []}
            />
          )}

          {page === 'analytics' && (
            <AnalyticsPage vehicles={vehicles} dieselPrice={dieselPrice} />
          )}

          {page === 'new_vehicle' && (
            <NewVehiclePage
              onAdd={(v) => {
                setVehicles((prev) => [v, ...prev]);
                notify(`Added ${v.plateNumber}`);
                setPage('dashboard');
              }}
            />
          )}

          {page === 'reports' && (
            <ReportsPage vehicles={vehicles} onNotify={notify} />
          )}

          {page === 'geofence' && (
            <GeofencePage
              geofences={geofences}
              onToggle={(id) =>
                setGeofences((prev) =>
                  prev.map((z) => (z.id === id ? { ...z, active: !z.active } : z))
                )
              }
              onAdd={(z) => {
                setGeofences((prev) => [z, ...prev]);
                notify(`Created geofence "${z.name}"`);
              }}
            />
          )}

          {page === 'fuel_price' && (
            <FuelPricePage
              dieselPrice={dieselPrice}
              petrolPrice={petrolPrice}
              onSave={(d, p) => {
                setDieselPrice(d);
                setPetrolPrice(p);
                notify('Fuel prices updated');
              }}
            />
          )}

          {page === 'alerts' && <AlertsPage alerts={alerts} />}

          {(page === 'raise_ticket' || page === 'answer_ticket') && (
            <TicketsPage
              tickets={tickets}
              mode={page === 'answer_ticket' ? 'answer' : 'raise'}
              onCreate={(t) => {
                setTickets((prev) => [t, ...prev]);
                notify(`Ticket ${t.id} submitted`);
              }}
              onReply={(id, reply) => {
                setTickets((prev) =>
                  prev.map((t) => (t.id === id ? { ...t, reply, status: 'Answered' } : t))
                );
                notify(`Reply saved for ${id}`);
              }}
            />
          )}

          {(page === 'check_license' || page === 'check_rc') && (
            <CheckDocPage isLicense={page === 'check_license'} />
          )}

          {page === 'settings' && (
            <SettingsPage
              mockMode={mockMode}
              apiBaseUrl={apiBaseUrl}
              onSave={(m, u) => {
                setMockMode(m);
                setApiBaseUrl(u);
                notify('Settings saved');
              }}
            />
          )}

          {page === 'contact_us' && <ContactPage />}
        </main>
      </div>

      <QuickActionSheet
        vehicle={sheetVehicle}
        onClose={() => setSheetVehicle(null)}
        onAction={handleQuickAction}
      />

      {toast && (
        <div className="toast" role="status">
          {toast}
        </div>
      )}
    </div>
  );
}
