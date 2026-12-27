import { useCallback, useEffect, useMemo, useState } from 'react';
import { Filter, Map as MapIcon, Menu, RefreshCw, Search, X } from 'lucide-react';
import { API_CONFIG, openStreetViewInGoogleMaps } from './config/apiConfig';
import {
  VEHICLE_TYPES,
  apiCreateGeofence,
  apiCreateTicket,
  apiCreateVehicle,
  apiDeleteGeofence,
  apiFetchAlerts,
  apiFetchFuelPrices,
  apiFetchGeofences,
  apiFetchTickets,
  apiFetchVehicles,
  apiMe,
  apiReplyTicket,
  apiSendCommand,
  apiToggleGeofence,
  apiUpdateFuelPrices,
  connectLiveSocket,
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

const TOKEN_KEY = 'gps_track_token';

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

function readStoredToken() {
  return localStorage.getItem(TOKEN_KEY) || sessionStorage.getItem(TOKEN_KEY);
}

function clearStoredToken() {
  localStorage.removeItem(TOKEN_KEY);
  sessionStorage.removeItem(TOKEN_KEY);
}

export default function App() {
  const [apiBaseUrl, setApiBaseUrl] = useState(() =>
    API_CONFIG.isViteDev
      ? localStorage.getItem('gps_track_api_url') || API_CONFIG.baseUrl
      : API_CONFIG.baseUrl
  );
  const [socketUrl, setSocketUrl] = useState(() =>
    API_CONFIG.isViteDev
      ? localStorage.getItem('gps_track_socket_url') || API_CONFIG.socketUrl
      : API_CONFIG.socketUrl
  );

  const [session, setSession] = useState(null);
  const [checkingSession, setCheckingSession] = useState(true);
  const [socketConnected, setSocketConnected] = useState(false);

  const [page, setPage] = useState('dashboard');
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [loadingData, setLoadingData] = useState(false);

  const [vehicles, setVehicles] = useState([]);
  const [historyMap, setHistoryMap] = useState({});
  const [geofences, setGeofences] = useState([]);
  const [alerts, setAlerts] = useState([]);
  const [tickets, setTickets] = useState([]);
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

  const notify = useCallback((msg) => {
    setToast(msg);
    setTimeout(() => setToast(''), 3000);
  }, []);

  // Restore saved JWT session on page load
  useEffect(() => {
    const savedToken = readStoredToken();
    if (!savedToken) {
      setCheckingSession(false);
      return;
    }
    apiMe(apiBaseUrl, savedToken)
      .then((res) => {
        setSession({
          username: res.user.username,
          fullName: res.user.full_name,
          role: res.user.role,
          token: savedToken,
        });
      })
      .catch(() => {
        clearStoredToken();
      })
      .finally(() => setCheckingSession(false));
  }, [apiBaseUrl]);

  const loadAllData = useCallback(async () => {
    if (!session?.token) return;
    setLoadingData(true);
    try {
      const [vList, gList, aList, tList, fuel] = await Promise.all([
        apiFetchVehicles(apiBaseUrl, session.token),
        apiFetchGeofences(apiBaseUrl, session.token),
        apiFetchAlerts(apiBaseUrl, session.token),
        apiFetchTickets(apiBaseUrl, session.token),
        apiFetchFuelPrices(apiBaseUrl, session.token),
      ]);
      setVehicles(vList);
      setGeofences(gList);
      setAlerts(aList);
      setTickets(tList);
      setDieselPrice(Number(fuel.diesel_price ?? 92.4));
      setPetrolPrice(Number(fuel.petrol_price ?? 100.75));
    } catch (err) {
      notify(`Failed to load backend data: ${err.message}`);
    } finally {
      setLoadingData(false);
    }
  }, [apiBaseUrl, session?.token, notify]);

  // Load initial data + connect real-time Socket.IO stream
  useEffect(() => {
    if (!session?.token) return;
    loadAllData();

    const socket = connectLiveSocket(socketUrl, session.token, {
      onStatus: setSocketConnected,
      onVehicleUpdate: (updated) => {
        setVehicles((prev) => {
          const idx = prev.findIndex((v) => v.id === updated.id);
          if (idx >= 0) {
            const copy = [...prev];
            copy[idx] = updated;
            return copy;
          }
          return [updated, ...prev];
        });
        setHistoryMap((prev) => {
          const list = [
            ...(prev[updated.id] || []),
            {
              latitude: updated.latitude,
              longitude: updated.longitude,
              speedKmh: updated.speedKmh,
              heading: updated.heading,
              ignition: updated.ignitionOn,
              timestamp: new Date(updated.lastUpdated).toISOString(),
            },
          ];
          if (list.length > 80) list.shift();
          return { ...prev, [updated.id]: list };
        });
      },
      onAlert: (alert) => {
        setAlerts((prev) => [alert, ...prev].slice(0, 100));
        notify(`${alert.type}: ${alert.plate}`);
      },
    });

    return () => {
      socket.disconnect();
      setSocketConnected(false);
    };
  }, [session?.token, socketUrl, loadAllData, notify]);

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

  const toggleEngineLock = async (vehicleId) => {
    const target = vehicles.find((v) => v.id === vehicleId);
    if (!target) return;
    const command = target.engineLocked ? 'unlock' : 'lock';
    try {
      const res = await apiSendCommand(apiBaseUrl, session.token, vehicleId, command);
      if (res.vehicle) {
        setVehicles((prev) => prev.map((v) => (v.id === vehicleId ? res.vehicle : v)));
      }
      notify(`${target.plateNumber}: Engine ${command} command ${res.status}.`);
    } catch (err) {
      notify(err.message);
    }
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

  const handleLogin = (s) => {
    clearStoredToken();
    if (s.remember) {
      localStorage.setItem(TOKEN_KEY, s.token);
    } else {
      sessionStorage.setItem(TOKEN_KEY, s.token);
    }
    setSession(s);
  };

  const handleLogout = () => {
    clearStoredToken();
    setSession(null);
    setVehicles([]);
    setGeofences([]);
    setAlerts([]);
    setTickets([]);
    setPage('dashboard');
  };

  if (checkingSession) {
    return (
      <div className="login-page" style={{ alignItems: 'center', justifyContent: 'center' }}>
        <div style={{ color: '#3e1255', fontWeight: 700 }}>Connecting to GPS Track backend...</div>
      </div>
    );
  }

  if (!session) {
    return <LoginPage apiBaseUrl={apiBaseUrl} onLogin={handleLogin} />;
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
        socketConnected={socketConnected}
        onLogout={handleLogout}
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
                title="Refresh from backend"
                aria-label="Refresh vehicles"
                onClick={loadAllData}
              >
                <RefreshCw size={18} />
              </button>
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

              {loadingData && vehicles.length === 0 ? (
                <div className="page-pad" style={{ textAlign: 'center', color: '#6b6575' }}>
                  Loading vehicles from MySQL...
                </div>
              ) : filteredVehicles.length === 0 ? (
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
              history={historyMap}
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
              apiBaseUrl={apiBaseUrl}
              token={session.token}
            />
          )}

          {page === 'analytics' && (
            <AnalyticsPage vehicles={vehicles} dieselPrice={dieselPrice} />
          )}

          {page === 'new_vehicle' && (
            <NewVehiclePage
              onAdd={async (payload) => {
                try {
                  const created = await apiCreateVehicle(apiBaseUrl, session.token, payload);
                  setVehicles((prev) => [created, ...prev.filter((x) => x.id !== created.id)]);
                  notify(`Added ${created.plateNumber} to MySQL.`);
                  setPage('dashboard');
                } catch (err) {
                  notify(err.message);
                }
              }}
            />
          )}

          {page === 'reports' && (
            <ReportsPage apiBaseUrl={apiBaseUrl} token={session.token} onNotify={notify} />
          )}

          {page === 'geofence' && (
            <GeofencePage
              geofences={geofences}
              onToggle={async (id, active) => {
                try {
                  const updated = await apiToggleGeofence(apiBaseUrl, session.token, id, active);
                  setGeofences((prev) => prev.map((z) => (z.id === id ? updated : z)));
                } catch (err) {
                  notify(err.message);
                }
              }}
              onAdd={async (payload) => {
                try {
                  const created = await apiCreateGeofence(apiBaseUrl, session.token, payload);
                  setGeofences((prev) => [created, ...prev]);
                  notify(`Created geofence "${created.name}".`);
                } catch (err) {
                  notify(err.message);
                }
              }}
              onDelete={async (id) => {
                try {
                  await apiDeleteGeofence(apiBaseUrl, session.token, id);
                  setGeofences((prev) => prev.filter((z) => z.id !== id));
                  notify('Geofence deleted.');
                } catch (err) {
                  notify(err.message);
                }
              }}
            />
          )}

          {page === 'fuel_price' && (
            <FuelPricePage
              dieselPrice={dieselPrice}
              petrolPrice={petrolPrice}
              onSave={async (d, p) => {
                try {
                  await apiUpdateFuelPrices(apiBaseUrl, session.token, d, p);
                  setDieselPrice(d);
                  setPetrolPrice(p);
                  notify('Fuel prices saved to MySQL.');
                } catch (err) {
                  notify(err.message);
                }
              }}
            />
          )}

          {page === 'alerts' && <AlertsPage alerts={alerts} />}

          {(page === 'raise_ticket' || page === 'answer_ticket') && (
            <TicketsPage
              tickets={tickets}
              mode={page === 'answer_ticket' ? 'answer' : 'raise'}
              onCreate={async (payload) => {
                try {
                  const created = await apiCreateTicket(apiBaseUrl, session.token, payload);
                  setTickets((prev) => [created, ...prev]);
                  notify(`Ticket ${created.code} submitted.`);
                } catch (err) {
                  notify(err.message);
                }
              }}
              onReply={async (id, reply) => {
                try {
                  const updated = await apiReplyTicket(apiBaseUrl, session.token, id, reply);
                  setTickets((prev) => prev.map((t) => (t.id === id ? updated : t)));
                  notify(`Reply saved for ${updated.code}.`);
                } catch (err) {
                  notify(err.message);
                }
              }}
            />
          )}

          {(page === 'check_license' || page === 'check_rc') && (
            <CheckDocPage isLicense={page === 'check_license'} />
          )}

          {page === 'settings' && (
            <SettingsPage
              apiBaseUrl={apiBaseUrl}
              socketUrl={socketUrl}
              socketConnected={socketConnected}
              onSave={(api, ws) => {
                setApiBaseUrl(api);
                setSocketUrl(ws);
                localStorage.setItem('gps_track_api_url', api);
                localStorage.setItem('gps_track_socket_url', ws);
                notify('Server settings saved.');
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
