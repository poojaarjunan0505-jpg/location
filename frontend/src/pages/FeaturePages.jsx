import { useState } from 'react';
import { Bell, Download, Mail, Phone, Clock, Plus } from 'lucide-react';
import { STATUS_META, VEHICLE_TYPES, formatSince } from '../services/fleetStore';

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
    type: 'bus',
    plateNumber: '',
    modelName: '',
    imei: '',
    protocol: 'gt06',
    speedLimitKmh: 80,
    driverName: '',
    driverPhone: '',
  });

  const submit = (e) => {
    e.preventDefault();
    if (!form.plateNumber.trim() || !form.modelName.trim() || form.imei.trim().length < 8) return;
    onAdd({
      ...form,
      id: `v_${Date.now()}`,
      plateNumber: form.plateNumber.trim().toUpperCase(),
      speedLimitKmh: Number(form.speedLimitKmh) || 80,
      mileageKmpl: form.type === 'bus' ? 4.5 : form.type === 'lorry' ? 5.5 : 14,
      status: 'stopped',
      latitude: 13.0827,
      longitude: 80.2707,
      heading: 0,
      speedKmh: 0,
      todayKm: 0,
      fuelUsedLiters: 0,
      lastUpdated: Date.now(),
      statusSince: Date.now(),
      address: `Awaiting first GPS packet from IMEI ${form.imei.trim()}`,
      batteryPercent: 100,
      gsmSignal: 4,
      satellites: 11,
      ignitionOn: false,
      acOn: false,
      engineLocked: false,
      color: '#3e1255',
    });
  };

  return (
    <div className="page-pad">
      <form className="panel-card" onSubmit={submit}>
        <h2 style={{ margin: '0 0 14px', fontSize: 18 }}>Add New Vehicle</h2>
        <div className="form-field">
          <label>Vehicle Type</label>
          <select
            className="form-input"
            value={form.type}
            onChange={(e) => setForm({ ...form, type: e.target.value })}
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
            value={form.plateNumber}
            onChange={(e) => setForm({ ...form, plateNumber: e.target.value })}
          />
        </div>
        <div className="form-field">
          <label>Model / Name</label>
          <input
            className="form-input"
            required
            placeholder="Volvo B9R / Ashok Leyland / Dzire"
            value={form.modelName}
            onChange={(e) => setForm({ ...form, modelName: e.target.value })}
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
        <div className="form-field">
          <label>Overspeed Limit (km/h)</label>
          <input
            type="number"
            className="form-input"
            value={form.speedLimitKmh}
            onChange={(e) => setForm({ ...form, speedLimitKmh: e.target.value })}
          />
        </div>
        <div className="form-field">
          <label>Driver Name</label>
          <input
            className="form-input"
            value={form.driverName}
            onChange={(e) => setForm({ ...form, driverName: e.target.value })}
          />
        </div>
        <div className="form-field">
          <label>Driver Phone</label>
          <input
            className="form-input"
            value={form.driverPhone}
            onChange={(e) => setForm({ ...form, driverPhone: e.target.value })}
          />
        </div>
        <button type="submit" className="btn-primary">Save Vehicle</button>
      </form>
    </div>
  );
}

export function ReportsPage({ vehicles, onNotify }) {
  return (
    <div className="page-pad">
      {vehicles.map((v) => (
        <div key={v.id} className="panel-card row-between">
          <div>
            <strong>{v.plateNumber} &bull; {v.type.toUpperCase()}</strong>
            <div style={{ fontSize: 12.5, color: '#6b6575', marginTop: 4 }}>
              Today: {v.todayKm.toFixed(1)} km &bull; Fuel: {v.fuelUsedLiters.toFixed(2)} L &bull;
              Speed: {Math.round(v.speedKmh)}/{v.speedLimitKmh} km/h &bull; Since: {formatSince(v.statusSince)}
            </div>
          </div>
          <button
            type="button"
            className="btn-outline"
            onClick={() => onNotify(`CSV export connects to GET /api/reports/summary`)}
          >
            <Download size={16} /> Export
          </button>
        </div>
      ))}
    </div>
  );
}

export function GeofencePage({ geofences, onToggle, onAdd }) {
  const [name, setName] = useState('');
  const [radius, setRadius] = useState(1500);

  return (
    <div className="page-pad">
      <div className="panel-card">
        <h3 style={{ margin: '0 0 10px' }}>Add Geofence Zone</h3>
        <div className="btn-pair">
          <input
            className="form-input"
            placeholder="Zone name"
            value={name}
            onChange={(e) => setName(e.target.value)}
          />
          <input
            type="number"
            className="form-input"
            placeholder="Radius (m)"
            value={radius}
            onChange={(e) => setRadius(e.target.value)}
          />
        </div>
        <button
          type="button"
          className="btn-primary auto-width"
          style={{ marginTop: 10 }}
          onClick={() => {
            if (!name.trim()) return;
            onAdd({
              id: `g_${Date.now()}`,
              name: name.trim(),
              latitude: 13.0827,
              longitude: 80.2707,
              radiusMeters: Number(radius) || 1500,
              active: true,
            });
            setName('');
          }}
        >
          <Plus size={16} /> Create Zone
        </button>
      </div>

      {geofences.map((z) => (
        <label key={z.id} className="panel-card row-between" style={{ cursor: 'pointer' }}>
          <div>
            <strong>{z.name}</strong>
            <div style={{ fontSize: 12, color: '#6b6575' }}>
              Radius: {z.radiusMeters} m &bull; Enter/Exit Alerts
            </div>
          </div>
          <input
            type="checkbox"
            checked={z.active}
            onChange={() => onToggle(z.id)}
            style={{ width: 18, height: 18, accentColor: '#3e1255' }}
          />
        </label>
      ))}
    </div>
  );
}

export function FuelPricePage({ dieselPrice, petrolPrice, onSave }) {
  const [diesel, setDiesel] = useState(dieselPrice);
  const [petrol, setPetrol] = useState(petrolPrice);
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
      {alerts.map((a) => (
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
      ))}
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
            if (!subject.trim()) return;
            onCreate({
              id: `T-${1050 + tickets.length}`,
              subject: subject.trim(),
              plate: plate.trim().toUpperCase(),
              message: message.trim(),
              status: 'Open',
              reply: '',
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
            <strong style={{ color: '#3e1255' }}>{t.id}</strong>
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
            Connect your Parivahan / Vahan API key in the Node.js backend to retrieve live {isLicense ? 'license' : 'RC'} records.
          </div>
        )}
      </div>
    </div>
  );
}

export function SettingsPage({ mockMode, apiBaseUrl, onSave }) {
  const [mock, setMock] = useState(mockMode);
  const [url, setUrl] = useState(apiBaseUrl);
  return (
    <div className="page-pad">
      <div className="panel-card">
        <label className="row-between" style={{ marginBottom: 14, cursor: 'pointer' }}>
          <div>
            <strong>Use Demo / Simulated GPS Mode</strong>
            <div style={{ fontSize: 12, color: '#6b6575' }}>
              Turn off once your Node.js + MySQL + MQTT backend is running
            </div>
          </div>
          <input
            type="checkbox"
            checked={mock}
            onChange={(e) => setMock(e.target.checked)}
            style={{ width: 18, height: 18, accentColor: '#3e1255' }}
          />
        </label>
        <div className="form-field">
          <label>Backend API Base URL</label>
          <input className="form-input" value={url} onChange={(e) => setUrl(e.target.value)} />
        </div>
        <button type="button" className="btn-primary" onClick={() => onSave(mock, url.trim())}>
          Save Settings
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
