import {
  BarChart3,
  Bell,
  FileText,
  Lock,
  LockOpen,
  MapPin,
  ParkingCircle,
  Play,
  Radar,
  Share2,
  UserRound,
} from 'lucide-react';
import { STATUS_META } from '../services/fleetStore';

export default function QuickActionSheet({ vehicle, onClose, onAction }) {
  if (!vehicle) return null;
  const meta = STATUS_META[vehicle.status] || STATUS_META.stopped;

  const actions = [
    { id: 'live_map', label: 'Live Map', icon: MapPin, color: '#7b1fa2' },
    { id: 'history', label: 'History', icon: Play, color: '#e57373' },
    { id: 'reports', label: 'Reports', icon: FileText, color: '#26a69a' },
    { id: 'share', label: 'Share', icon: Share2, color: '#29b6f6' },
    { id: 'notification', label: 'Alerts', icon: Bell, color: '#fbc02d' },
    { id: 'parking', label: 'Parking', icon: ParkingCircle, color: '#ad1457' },
    { id: 'nearby', label: 'Nearby', icon: Radar, color: '#ef6c00' },
    { id: 'analytics', label: 'Analytics', icon: BarChart3, color: '#1e88e5' },
    { id: 'street_view', label: 'Street View', icon: UserRound, color: '#f9a825' },
    {
      id: 'lock',
      label: vehicle.engineLocked ? 'Unlock' : 'Lock',
      icon: vehicle.engineLocked ? LockOpen : Lock,
      color: '#7e57c2',
    },
  ];

  return (
    <div
      className="sheet-backdrop"
      role="dialog"
      aria-modal="true"
      aria-label={`Actions for ${vehicle.plateNumber}`}
      onClick={onClose}
    >
      <div className="sheet-panel" onClick={(e) => e.stopPropagation()}>
        <div className="sheet-handle" />
        <div className="sheet-head">
          <div style={{ flex: 1 }}>
            <div style={{ fontWeight: 800, fontSize: 15 }}>
              {vehicle.plateNumber} · {vehicle.modelName}
            </div>
            <div style={{ fontSize: 12, color: '#6b6575' }}>
              Driver: {vehicle.driverName} · {Math.round(vehicle.speedKmh)} km/h
            </div>
          </div>
          <span
            style={{
              background: `${meta.color}22`,
              color: meta.color,
              fontWeight: 700,
              fontSize: 11,
              padding: '4px 9px',
              borderRadius: 10,
            }}
          >
            {meta.label}
          </span>
        </div>

        <div className="sheet-grid">
          {actions.map((item) => {
            const Icon = item.icon;
            return (
              <button
                key={item.id}
                type="button"
                className="sheet-action"
                onClick={() => {
                  onClose();
                  onAction(item.id, vehicle);
                }}
              >
                <span
                  className="sheet-action-icon"
                  style={{ background: `${item.color}1d`, color: item.color }}
                >
                  <Icon size={22} />
                </span>
                <span className="sheet-action-label">{item.label}</span>
              </button>
            );
          })}
        </div>
      </div>
    </div>
  );
}
