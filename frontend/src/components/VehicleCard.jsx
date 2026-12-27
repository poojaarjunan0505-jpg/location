import { BatteryCharging, Lock, Signal, Snowflake } from 'lucide-react';
import { STATUS_META, formatDateTime, formatSince } from '../services/fleetStore';
import VehicleSvg from './VehicleSvg';

export default function VehicleCard({ vehicle, onClick }) {
  const statusMeta = STATUS_META[vehicle.status] || STATUS_META.stopped;
  const typeLabel = vehicle.type.charAt(0).toUpperCase() + vehicle.type.slice(1);

  return (
    <button type="button" className="vehicle-card" onClick={() => onClick(vehicle)}>
      <div className="vc-top">
        <div className="vc-left">
          <VehicleSvg
            type={vehicle.type}
            color={vehicle.color}
            statusColor={statusMeta.color}
          />
          <div className="vc-plate-row">
            <span className="status-dot" style={{ background: statusMeta.color }} />
            <span>{vehicle.plateNumber}</span>
          </div>
          <div className="vc-model">({vehicle.modelName})</div>
          <span className="vc-type-pill">{typeLabel}</span>
        </div>

        <div className="vc-metrics">
          <Metric label="Last Updated" color="#7b1fa2" value={formatDateTime(vehicle.lastUpdated)} />
          <Metric label="Today km" color="#e91e63" value={`${vehicle.todayKm.toFixed(1)} km`} />
          <Metric
            label="Speed"
            color="#00a896"
            value={`${Math.round(vehicle.speedKmh)} km/h`}
            valueColor={vehicle.status === 'overspeed' ? '#ef6c42' : undefined}
          />
          <Metric label="Fuel Used" color="#c0ca33" value={`${vehicle.fuelUsedLiters.toFixed(2)} L`} />
          <Metric label="Since" color="#5e35b1" value={formatSince(vehicle.statusSince)} />
        </div>

        <div className="vc-icons">
          {vehicle.acOn && <Snowflake size={15} color="#1e88e5" title="AC On" />}
          {vehicle.engineLocked && <Lock size={15} color="#3e1255" title="Engine Locked" />}
          <BatteryCharging
            size={16}
            color={vehicle.batteryPercent > 30 ? '#4caf50' : '#d32f2f'}
            title={`Battery ${vehicle.batteryPercent}%`}
          />
          <Signal size={16} color="#2e7d32" title={`GSM ${vehicle.gsmSignal}/4`} />
          <span className="sat-badge" title={`${vehicle.satellites} satellites`}>
            {vehicle.satellites}
          </span>
        </div>
      </div>

      <div className="vc-address">
        <span
          className="status-dot"
          style={{ background: '#e91e63', marginTop: 5 }}
        />
        <span>{vehicle.address}</span>
      </div>
    </button>
  );
}

function Metric({ label, color, value, valueColor }) {
  return (
    <div className="metric-row">
      <span className="metric-label">{label}</span>
      <span className="metric-dot" style={{ background: color }} />
      <span className="metric-value" style={valueColor ? { color: valueColor } : undefined}>
        {value}
      </span>
    </div>
  );
}
