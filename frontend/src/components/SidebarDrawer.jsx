import { useState } from 'react';
import {
  ArrowRight,
  BadgeCheck,
  Bus,
  Car,
  ChevronDown,
  ChevronUp,
  FileText,
  Fuel,
  LayoutDashboard,
  MapPin,
  MessageSquare,
  Phone,
  PieChart,
  PlusCircle,
  Settings,
  Share2,
} from 'lucide-react';
import { API_CONFIG } from '../config/apiConfig';

export default function SidebarDrawer({
  open,
  onClose,
  activePage,
  onNavigate,
  username,
  socketConnected,
  onLogout,
}) {
  const [reportsOpen, setReportsOpen] = useState(false);

  const items = [
    { id: 'dashboard', label: 'Dashboard', icon: LayoutDashboard, color: '#3e1255' },
    { id: 'live_map', label: 'Live Map', icon: MapPin, color: '#7b1fa2' },
    { id: 'analytics', label: 'Analytics Dashboard', icon: PieChart, color: '#ef6c42' },
    { id: 'new_vehicle', label: 'New Vehicle', icon: Bus, color: '#1e88e5' },
  ];

  const afterReports = [
    { id: 'geofence', label: 'Geofence', icon: Share2, color: '#ff5722' },
    { id: 'settings', label: 'Settings', icon: Settings, color: '#29b6f6' },
    { id: 'fuel_price', label: 'Fuel Price', icon: Fuel, color: '#2e7d32' },
    { id: 'check_license', label: 'Check License', icon: BadgeCheck, color: '#37474f' },
    { id: 'check_rc', label: 'Check RC', icon: Car, color: '#37474f' },
    { id: 'raise_ticket', label: 'Raise Ticket', icon: PlusCircle, color: '#43a047' },
    { id: 'answer_ticket', label: 'Answer Ticket', icon: MessageSquare, color: '#ef5350' },
    { id: 'contact_us', label: 'Contact Us', icon: Phone, color: '#8e24aa' },
  ];

  const go = (id) => {
    onNavigate(id);
    onClose();
  };

  return (
    <>
      {open && <div className="sidebar-backdrop" onClick={onClose} aria-hidden="true" />}
      <aside className={`sidebar ${open ? 'open' : ''}`} aria-label="Main navigation">
        <div className="sidebar-header">
          <div className="brand-circle sm">{API_CONFIG.appMonogram}</div>
          <div className="sidebar-user-row">
            <div>
              <div className="sidebar-username">{username}</div>
              <div className="sidebar-brand-sub">{API_CONFIG.appName}</div>
            </div>
            <button
              type="button"
              className="icon-btn"
              title="Logout"
              aria-label="Logout"
              onClick={onLogout}
            >
              <ArrowRight size={20} />
            </button>
          </div>
        </div>

        <nav className="sidebar-nav">
          {items.map((item) => {
            const Icon = item.icon;
            return (
              <button
                key={item.id}
                type="button"
                className={`nav-item ${activePage === item.id ? 'active' : ''}`}
                onClick={() => go(item.id)}
              >
                <Icon size={20} color={item.color} />
                <span>{item.label}</span>
              </button>
            );
          })}

          <button
            type="button"
            className={`nav-item ${activePage === 'reports' ? 'active' : ''}`}
            onClick={() => setReportsOpen((s) => !s)}
            aria-expanded={reportsOpen}
          >
            <FileText size={20} color="#28a745" />
            <span style={{ flex: 1 }}>Reports</span>
            {reportsOpen ? <ChevronUp size={16} /> : <ChevronDown size={16} />}
          </button>
          {reportsOpen && (
            <>
              <button type="button" className="nav-sub-item" onClick={() => go('reports')}>
                Trip Summary
              </button>
              <button type="button" className="nav-sub-item" onClick={() => go('reports')}>
                Stoppage &amp; Idle Report
              </button>
              <button type="button" className="nav-sub-item" onClick={() => go('reports')}>
                Overspeed &amp; Fuel Report
              </button>
            </>
          )}

          {afterReports.map((item) => {
            const Icon = item.icon;
            return (
              <button
                key={item.id}
                type="button"
                className={`nav-item ${activePage === item.id ? 'active' : ''}`}
                onClick={() => go(item.id)}
              >
                <Icon size={20} color={item.color} />
                <span>{item.label}</span>
              </button>
            );
          })}
        </nav>

        <div className="sidebar-footer">
          v {API_CONFIG.appVersion} &bull;{' '}
          <span style={{ color: socketConnected ? '#28a745' : '#ef6c42', fontWeight: 700 }}>
            {socketConnected ? 'Live Connected' : 'Connecting...'}
          </span>
        </div>
      </aside>
    </>
  );
}
