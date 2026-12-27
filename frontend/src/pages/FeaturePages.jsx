import { useEffect, useState } from 'react';
import { Bell, Clock, Download, Mail, Phone, Plus, Trash2 } from 'lucide-react';
import {
  STATUS_META,
  VEHICLE_TYPES,
  apiFetchReportSummary,
  formatSince,
} from '../services/fleetStore';

export function AnalyticsPage({ vehicles, dieselPrice }) {
  const totalKm = vehicles.reduce((s, v) => s + v.todayKm, 0);
  const totalFuel = vehicles.reduce((s, v) => s + v.fuelUsedLiters, 0);
  const estCost = totalFuel * dieselPrice;

  return (
    <div className="page-pad">
      <div className="kpi-grid">
        <div className="panel-card" style={{ marginBottom: 0 }}>
          <div style={{ fontSize: 22, fontWeight: 800, color: '#3ba8d8' }}>{vehicles.length}</div>
          <div style={{ fontSize: 12, color: '#6b6575' }}>Total Vehicles</div>
        </div>
        <div className="panel-card" style={{ marginBottom: 0 }}>
          <div style={{ fontSize: 22, fontWeight: 800, color: '#28a745' }}>{totalKm.toFixed(0)} km</div>
          <div style={{ fontSize: 12, color: '#6b6575' }}>Today Distance</div>
        </div>
        <div className="panel-card" style={{ marginBottom: 0 }}>
          <div style={{ fontSize: 22, fontWeight: 800, color: '#e3b834' }}>{totalFuel.toFixed(1)} L</div>
          <div style={{ fontSize: 12, color: '#6b6575' }}>Fuel Used</div>
        </div>
        <div className="panel-card" style={{ marginBottom: 0 }}>
          <div style={{ fontSize: 22, fontWeight: 800, color: '#ef6c42' }}>₹{estCost.toFixed(0)}</div>
          <div style={{ fontSize: 12, color: '#6b6575' }}>Est. Fuel Cost</div>
        </div>
      </div>

      <div className="panel-card">
        <h2 style={{ margin: '0 0 12px', fontSize: 16 }}>Fleet Status Breakdown</h2>
        {['running', 'overspeed', 'idle', 'stopped'].map((status) => {
          const count = vehicles.filter((v) => v.status === status).length;
          const pct = vehicles.length ? Math.round((count / vehicles.length) * 100) : 0;
          return (
            <div key={status} style={{ marginBottom: 12 }}>
              <div className="row-between" style={{ fontSize: 13 }}>
                <strong>{STATUS_META[status].label}</strong>
                <span>{count} vehicles ({pct}%)</span>
              </div>
              <div className="progress-track">
                <div
                  className="progress-fill"
                  style={{ width: `${pct}%`, background: STATUS_META[status].color }}
                />
              </div>
            </div>
          );
        })}
      </div>

      <div className="panel-card">
        <h2 style={{ margin: '0 0 10px', fontSize: 16 }}>Vehicles by Category</h2>
        {VEHICLE_TYPES.map((t) => (
          <div key={t} className="row-between" style={{ padding: '7px 0', borderBottom: '1px solid #f0ecf4' }}>
            <span style={{ textTransform: 'capitalize' }}>{t}</span>
            <strong>{vehicles.filter((v) => v.type === t).length}</strong>
          </div>
        ))}
      </div>
    </div>
  );
}

export function NewVehiclePage({ onAdd }) {
  const [form, setForm] = useState({
    vehicle_type: 'bus',
    plate_number: '',
    model_name: '',
    imei: '',
    protocol: 'gt06',
    speed_limit_kmh: 80,
    mileage_kmpl: 10,
    driver_name: '',
    driver_phone: '',
  });
  const [saving, setSaving] = useState(false);

  const submit = async (e) => {
    e.preventDefault();
    if (!form.plate_number.trim() || !form.model_name.trim() || form.imei.trim().length < 8) return;
    setSaving(true);
    try {
      await onAdd({
        ...form,
        plate_number: form.plate_number.trim().toUpperCase(),
        model_name: form.model_name.trim(),
        imei: form.imei.trim(),
        speed_limit_kmh: Number(form.speed_limit_kmh) || 80,
        mileage_kmpl: Number(form.mileage_kmpl) || 10,
      });
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="page-pad">
      <form className="panel-card" onSubmit={submit}>
        <h2 style={{ margin: '0 0 14px', fontSize: 18 }}>Add New Vehicle</h2>
        <div className="form-field">
          <label>Vehicle Type</label>
          <select
            className="form-input"
            value={form.vehicle_type}
            onChange={(e) => setForm({ ...form, vehicle_type: e.target.value })}
          >
            {VEHICLE_TYPES.map((t) => (
              <option key={t} value={t}>{t.toUpperCase()}</option>
            ))}
          </select>
        </div>
        <div className="form-field">
          <label>Registration Number</label>
          <input
            className="form-input"
            required
            placeholder="TN01AB-1234"
            value={form.plate_number}
            onChange={(e) => setForm({ ...form, plate_number: e.target.value })}
          />
        </div>
        <div className="form-field">
          <label>Model / Name</label>
          <input
            className="form-input"
            required
            placeholder="Volvo B9R / Ashok Leyland / Dzire"
            value={form.model_name}
            onChange={(e) => setForm({ ...form, model_name: e.target.value })}
          />
        </div>
        <div className="form-field">
          <label>GPS Device IMEI</label>
          <input
            className="form-input"
            required
            minLength={8}
            placeholder="864201050011299"
            value={form.imei}
            onChange={(e) => setForm({ ...form, imei: e.target.value })}
          />
        </div>
        <div className="form-field">
          <label>GPS Hardware Protocol</label>
          <select
            className="form-input"
            value={form.protocol}
            onChange={(e) => setForm({ ...form, protocol: e.target.value })}
          >
            <option value="gt06">GT06 / Concox</option>
            <option value="teltonika">Teltonika</option>
            <option value="coban">Coban</option>
            <option value="json">Custom JSON over MQTT</option>
          </select>
        </div>
        <div className="btn-pair">
          <div className="form-field">
            <label>Overspeed Limit (km/h)</label>
            <input
              type="number"
              className="form-input"
              value={form.speed_limit_kmh}
              onChange={(e) => setForm({ ...form, speed_limit_kmh: e.target.value })}
            />
          </div>
          <div className="form-field">
            <label>Mileage (km / L)</label>
            <input
              type="number"
              step="0.5"
              className="form-input"
              value={form.mileage_kmpl}
              onChange={(e) => setForm({ ...form, mileage_kmpl: e.target.value })}
            />
          </div>
        </div>
        <div className="form-field">
          <label>Driver Name</label>
          <input
            className="form-input"
            value={form.driver_name}
            onChange={(e) => setForm({ ...form, driver_name: e.target.value })}
          />
        </div>
        <div className="form-field">
          <label>Driver Phone</label>
          <input
            className="form-input"
            value={form.driver_phone}
            onChange={(e) => setForm({ ...form, driver_phone: e.target.value })}
          />
        </div>
        <button type="submit" className="btn-primary" disabled={saving}>
          {saving ? 'Saving to MySQL...' : 'Save Vehicle'}
        </button>
      </form>
    </div>
  );
}

export function ReportsPage({ apiBaseUrl, token, localVehicles, onNotify }) {
  const [rows, setRows] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (localVehicles) {
      setRows(
        localVehicles.map((v) => ({
          id: v.id,
          plate_number: v.plateNumber,
          vehicle_type: v.type,
          model_name: v.modelName,
          today_km: v.todayKm,
          fuel_used_liters: v.fuelUsedLiters,
          speed_kmh: v.speedKmh,
          speed_limit_kmh: v.speedLimitKmh,
          status: v.status,
          status_since: new Date(v.statusSince).toISOString(),
        }))
      );
      setLoading(false);
      return;
    }
    apiFetchReportSummary(apiBaseUrl, token)
      .then(setRows)
      .catch((err) => onNotify(err.message))
      .finally(() => setLoading(false));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [apiBaseUrl, token, localVehicles]);

  const exportCsv = () => {
    const header = ['Plate', 'Type', 'Model', 'Today km', 'Fuel L', 'Speed km/h', 'Limit km/h', 'Status'];
    const lines = [
      header.join(','),
      ...rows.map((r) =>
        [
          r.plate_number,
          r.vehicle_type,
          `"${(r.model_name || '').replace(/"/g, '""')}"`,
          Number(r.today_km || 0).toFixed(1),
          Number(r.fuel_used_liters || 0).toFixed(2),
          Math.round(Number(r.speed_kmh || 0)),
          Math.round(Number(r.speed_limit_kmh || 80)),
          r.status || 'stopped',
        ].join(',')
      ),
    ];
    const blob = new Blob([lines.join('\n')], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `gps-track-report-${new Date().toISOString().slice(0, 10)}.csv`;
    a.click();
    URL.revokeObjectURL(url);
    onNotify('CSV report downloaded.');
  };

  return (
    <div className="page-pad">
      <div className="row-between" style={{ marginBottom: 12 }}>
        <strong style={{ fontSize: 15 }}>Fleet Summary Report</strong>
        <button type="button" className="btn-outline" disabled={!rows.length} onClick={exportCsv}>
          <Download size={16} /> Export CSV
        </button>
      </div>
      {loading ? (
        <div className="panel-card">Loading report from MySQL...</div>
      ) : rows.length === 0 ? (
        <div className="panel-card">No vehicles found.</div>
      ) : (
        rows.map((r) => (
          <div key={r.id} className="panel-card">
            <strong>{r.plate_number} &bull; {String(r.vehicle_type || '').toUpperCase()}</strong>
            <div style={{ fontSize: 12.5, color: '#6b6575', marginTop: 4 }}>
              Today: {Number(r.today_km || 0).toFixed(1)} km &bull; Fuel:{' '}
              {Number(r.fuel_used_liters || 0).toFixed(2)} L &bull; Speed:{' '}
              {Math.round(Number(r.speed_kmh || 0))}/{Math.round(Number(r.speed_limit_kmh || 80))} km/h
              {r.status_since ? ` • Since: ${formatSince(new Date(r.status_since).getTime())}` : ''}
            </div>
          </div>
        ))
      )}
    </div>
  );
}

export function GeofencePage({ geofences, onToggle, onAdd, onDelete }) {
  const [name, setName] = useState('');
  const [latitude, setLatitude] = useState('13.0827');
  const [longitude, setLongitude] = useState('80.2707');
  const [radius, setRadius] = useState(1500);

  return (
    <div className="page-pad">
      <div className="panel-card">
        <h3 style={{ margin: '0 0 10px' }}>Add Geofence Zone</h3>
        <div className="form-field">
          <input
            className="form-input"
            placeholder="Zone name"
            value={name}
            onChange={(e) => setName(e.target.value)}
          />
        </div>
        <div className="btn-pair" style={{ marginBottom: 8 }}>
          <input
            type="number"
            step="0.0001"
            className="form-input"
            placeholder="Latitude"
            value={latitude}
            onChange={(e) => setLatitude(e.target.value)}
          />
          <input
            type="number"
            step="0.0001"
            className="form-input"
            placeholder="Longitude"
            value={longitude}
            onChange={(e) => setLongitude(e.target.value)}
          />
        </div>
        <div className="btn-pair">
          <input
            type="number"
            className="form-input"
            placeholder="Radius (m)"
            value={radius}
            onChange={(e) => setRadius(e.target.value)}
          />
          <button
            type="button"
            className="btn-primary auto-width"
            style={{ justifyContent: 'center' }}
            onClick={() => {
              if (!name.trim()) return;
              onAdd({
                name: name.trim(),
                latitude: Number(latitude) || 13.0827,
                longitude: Number(longitude) || 80.2707,
                radius_meters: Number(radius) || 1500,
              });
              setName('');
            }}
          >
            <Plus size={16} /> Create Zone
          </button>
        </div>
      </div>

      {geofences.length === 0 ? (
        <div className="panel-card">No geofence zones yet.</div>
      ) : (
        geofences.map((z) => (
          <div key={z.id} className="panel-card row-between">
            <div>
              <strong>{z.name}</strong>
              <div style={{ fontSize: 12, color: '#6b6575' }}>
                {z.latitude.toFixed(4)}, {z.longitude.toFixed(4)} &bull; Radius: {z.radiusMeters} m
              </div>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
              <input
                type="checkbox"
                checked={z.active}
                onChange={() => onToggle(z.id, !z.active)}
                style={{ width: 18, height: 18, accentColor: '#3e1255' }}
                aria-label={`Toggle ${z.name}`}
              />
              <button
                type="button"
                className="btn-outline"
                style={{ padding: 8 }}
                aria-label={`Delete ${z.name}`}
                onClick={() => onDelete(z.id)}
              >
                <Trash2 size={15} color="#b3322f" />
              </button>
            </div>
          </div>
        ))
      )}
    </div>
  );
}

export function FuelPricePage({ dieselPrice, petrolPrice, onSave }) {
  const [diesel, setDiesel] = useState(dieselPrice);
  const [petrol, setPetrol] = useState(petrolPrice);

  useEffect(() => {
    setDiesel(dieselPrice);
    setPetrol(petrolPrice);
  }, [dieselPrice, petrolPrice]);

  return (
    <div className="page-pad">
      <div className="panel-card">
        <div className="form-field">
          <label>Diesel Price (₹ / Liter)</label>
          <input type="number" step="0.01" className="form-input" value={diesel} onChange={(e) => setDiesel(e.target.value)} />
        </div>
        <div className="form-field">
          <label>Petrol Price (₹ / Liter)</label>
          <input type="number" step="0.01" className="form-input" value={petrol} onChange={(e) => setPetrol(e.target.value)} />
        </div>
        <button type="button" className="btn-primary" onClick={() => onSave(Number(diesel), Number(petrol))}>
          Update Fuel Prices
        </button>
      </div>
    </div>
  );
}

export function AlertsPage({ alerts }) {
  return (
    <div className="page-pad">
      {alerts.length === 0 ? (
        <div className="panel-card">No alerts recorded.</div>
      ) : (
        alerts.map((a) => (
          <div key={a.id} className="panel-card" style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
            <span
              style={{
                width: 38,
                height: 38,
                borderRadius: '50%',
                background: `${a.color}22`,
                color: a.color,
                display: 'grid',
                placeItems: 'center',
                flexShrink: 0,
              }}
            >
              <Bell size={18} />
            </span>
            <div>
              <strong>{a.type} &bull; {a.plate}</strong>
              <div style={{ fontSize: 12.5, color: '#6b6575' }}>{a.message}</div>
            </div>
          </div>
        ))
      )}
    </div>
  );
}

export function TicketsPage({ tickets, mode, onCreate, onReply }) {
  const [subject, setSubject] = useState('');
  const [plate, setPlate] = useState('');
  const [message, setMessage] = useState('');
  const [replyDrafts, setReplyDrafts] = useState({});

  return (
    <div className="page-pad">
      <div className="panel-card">
        <h3 style={{ margin: '0 0 10px' }}>{mode === 'answer' ? 'Support Tickets' : 'Raise Support Ticket'}</h3>
        <div className="form-field">
          <input className="form-input" placeholder="Subject" value={subject} onChange={(e) => setSubject(e.target.value)} />
        </div>
        <div className="form-field">
          <input className="form-input" placeholder="Vehicle Plate" value={plate} onChange={(e) => setPlate(e.target.value)} />
        </div>
        <div className="form-field">
          <textarea className="form-input" rows={2} placeholder="Describe the issue..." value={message} onChange={(e) => setMessage(e.target.value)} />
        </div>
        <button
          type="button"
          className="btn-primary auto-width"
          onClick={() => {
            if (!subject.trim() || !message.trim()) return;
            onCreate({
              subject: subject.trim(),
              vehicle_plate: plate.trim().toUpperCase(),
              message: message.trim(),
            });
            setSubject('');
            setPlate('');
            setMessage('');
          }}
        >
          Submit Ticket
        </button>
      </div>

      {tickets.map((t) => (
        <div key={t.id} className="panel-card">
          <div className="row-between">
            <strong style={{ color: '#3e1255' }}>{t.code}</strong>
            <span className="chip">{t.status}</span>
          </div>
          <div style={{ fontWeight: 700, marginTop: 4 }}>{t.subject}</div>
          <div style={{ fontSize: 12.5, color: '#6b6575', marginTop: 3 }}>{t.message}</div>
          {t.reply && (
            <div style={{ fontSize: 12.5, color: '#2e7d32', marginTop: 6 }}>
              Reply: {t.reply}
            </div>
          )}
          <div style={{ display: 'flex', gap: 8, marginTop: 10 }}>
            <input
              className="form-input"
              placeholder="Write reply..."
              value={replyDrafts[t.id] || ''}
              onChange={(e) => setReplyDrafts({ ...replyDrafts, [t.id]: e.target.value })}
            />
            <button
              type="button"
              className="btn-outline"
              onClick={() => {
                if (!replyDrafts[t.id]?.trim()) return;
                onReply(t.id, replyDrafts[t.id].trim());
                setReplyDrafts({ ...replyDrafts, [t.id]: '' });
              }}
            >
              Reply
            </button>
          </div>
        </div>
      ))}
    </div>
  );
}

export function CheckDocPage({ isLicense }) {
  const [value, setValue] = useState('');
  const [checked, setChecked] = useState(false);
  return (
    <div className="page-pad">
      <div className="panel-card">
        <div className="form-field">
          <label>{isLicense ? 'Driving License Number' : 'Vehicle Registration Number'}</label>
          <input className="form-input" value={value} onChange={(e) => setValue(e.target.value)} />
        </div>
        <button type="button" className="btn-primary" onClick={() => setChecked(true)}>
          Verify
        </button>
        {checked && (
          <div className="demo-pill">
            Connect your Parivahan / Vahan verification API key in the Node.js backend to retrieve live {isLicense ? 'license' : 'RC'} records.
          </div>
        )}
      </div>
    </div>
  );
}

export function SettingsPage({ apiBaseUrl, socketUrl, socketConnected, onSave }) {
  const [url, setUrl] = useState(apiBaseUrl);
  const [wsUrl, setWsUrl] = useState(socketUrl);
  return (
    <div className="page-pad">
      <div className="panel-card">
        <div className="row-between" style={{ marginBottom: 14 }}>
          <strong>Realtime Socket.IO Status</strong>
          <span
            className="chip"
            style={{
              background: socketConnected ? '#e6f4ea' : '#fdecea',
              color: socketConnected ? '#1e8e3e' : '#b3322f',
              borderColor: 'transparent',
            }}
          >
            {socketConnected ? 'Connected' : 'Disconnected'}
          </span>
        </div>
        <div className="form-field">
          <label>Backend API Base URL</label>
          <input className="form-input" value={url} onChange={(e) => setUrl(e.target.value)} />
        </div>
        <div className="form-field">
          <label>Socket.IO Server URL</label>
          <input className="form-input" value={wsUrl} onChange={(e) => setWsUrl(e.target.value)} />
        </div>
        <button type="button" className="btn-primary" onClick={() => onSave(url.trim(), wsUrl.trim())}>
          Save Server Settings
        </button>
      </div>
    </div>
  );
}

export function ContactPage() {
  return (
    <div className="page-pad">
      <div className="panel-card">
        <div style={{ display: 'flex', gap: 12, alignItems: 'center', padding: '10px 0', borderBottom: '1px solid #f0ecf4' }}>
          <Phone color="#3e1255" />
          <div><strong>Support Helpline</strong><div style={{ fontSize: 13, color: '#6b6575' }}>+91 90000 00000</div></div>
        </div>
        <div style={{ display: 'flex', gap: 12, alignItems: 'center', padding: '10px 0', borderBottom: '1px solid #f0ecf4' }}>
          <Mail color="#3e1255" />
          <div><strong>Email</strong><div style={{ fontSize: 13, color: '#6b6575' }}>support@yourcompany.com</div></div>
        </div>
        <div style={{ display: 'flex', gap: 12, alignItems: 'center', padding: '10px 0' }}>
          <Clock color="#3e1255" />
          <div><strong>Hours</strong><div style={{ fontSize: 13, color: '#6b6575' }}>24x7 GPS Monitoring Support</div></div>
        </div>
      </div>
    </div>
  );
}
