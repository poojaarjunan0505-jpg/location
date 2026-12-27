import { io } from 'socket.io-client';

export const VEHICLE_TYPES = ['bus', 'lorry', 'car', 'van', 'bike'];

export const STATUS_META = {
  all: { label: 'All', color: '#3ba8d8' },
  overspeed: { label: 'Overspeed', color: '#ef6c42' },
  running: { label: 'Running', color: '#28a745' },
  idle: { label: 'Idle', color: '#e3b834' },
  stopped: { label: 'Stop', color: '#b3322f' },
};

const TYPE_COLORS = {
  bus: '#1e88e5',
  lorry: '#e65100',
  car: '#d93832',
  van: '#6a1b9a',
  bike: '#00838f',
};

const ALERT_COLORS = {
  overspeed: '#ef6c42',
  idle: '#e3b834',
  geofence_enter: '#28a745',
  geofence_exit: '#3ba8d8',
  low_battery: '#b3322f',
  engine_lock: '#6a1b9a',
  engine_unlock: '#28a745',
};

export function normalizeBackendVehicle(j) {
  const type = j.vehicle_type || 'car';
  return {
    id: String(j.id),
    plateNumber: j.plate_number || 'UNKNOWN',
    modelName: j.model_name || '',
    type,
    imei: j.imei || '',
    protocol: j.protocol || 'gt06',
    status: j.status || 'stopped',
    latitude: Number(j.latitude ?? 13.0827),
    longitude: Number(j.longitude ?? 80.2707),
    heading: Number(j.heading ?? 0),
    speedKmh: Number(j.speed_kmh ?? 0),
    speedLimitKmh: Number(j.speed_limit_kmh ?? 80),
    todayKm: Number(j.today_km ?? 0),
    fuelUsedLiters: Number(j.fuel_used_liters ?? 0),
    mileageKmpl: Number(j.mileage_kmpl ?? 10),
    lastUpdated: j.last_updated ? new Date(j.last_updated).getTime() : Date.now(),
    statusSince: j.status_since ? new Date(j.status_since).getTime() : Date.now(),
    address: j.address || 'Awaiting first GPS packet...',
    batteryPercent: Number(j.battery_percent ?? 100),
    gsmSignal: Number(j.gsm_signal ?? 3),
    satellites: Number(j.satellites ?? 0),
    ignitionOn: Boolean(j.ignition_on),
    acOn: Boolean(j.ac_on),
    engineLocked: Boolean(j.engine_locked),
    driverName: j.driver_name || 'Unassigned',
    driverPhone: j.driver_phone || '',
    color: TYPE_COLORS[type] || '#1e88e5',
  };
}

export function normalizeGeofence(g) {
  return {
    id: String(g.id),
    name: g.name,
    latitude: Number(g.latitude),
    longitude: Number(g.longitude),
    radiusMeters: Number(g.radius_meters),
    active: Boolean(g.active),
  };
}

export function normalizeAlert(a) {
  const type = a.alert_type || 'overspeed';
  return {
    id: String(a.id ?? `a_${Date.now()}`),
    plate: a.plate_number || '',
    type: type.replace(/_/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase()),
    message: a.message || '',
    color: ALERT_COLORS[type] || '#3ba8d8',
    timestamp: a.created_at ? new Date(a.created_at).getTime() : Date.now(),
  };
}

export function normalizeTicket(t) {
  const statusRaw = String(t.status || 'open').toLowerCase();
  return {
    id: String(t.id),
    code: `T-${t.id}`,
    subject: t.subject || '',
    plate: t.vehicle_plate || '',
    message: t.message || '',
    reply: t.reply || '',
    status: statusRaw.charAt(0).toUpperCase() + statusRaw.slice(1),
  };
}

export function normalizeHistoryPoint(p) {
  return {
    latitude: Number(p.latitude),
    longitude: Number(p.longitude),
    heading: Number(p.heading ?? 0),
    speedKmh: Number(p.speed_kmh ?? 0),
    ignition: Boolean(p.ignition),
    satellites: Number(p.satellites ?? 0),
    timestamp: p.recorded_at || new Date().toISOString(),
  };
}

async function request(baseUrl, path, { method = 'GET', token, body } = {}) {
  const res = await fetch(`${baseUrl}${path}`, {
    method,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    ...(body !== undefined ? { body: JSON.stringify(body) } : {}),
  });
  let data = {};
  try {
    data = await res.json();
  } catch {
    data = {};
  }
  if (!res.ok) {
    throw new Error(data.message || `Request failed (${res.status})`);
  }
  return data;
}

export const apiLogin = (baseUrl, username, password) =>
  request(baseUrl, '/auth/login', {
    method: 'POST',
    body: { username, password },
  });

export const apiRegister = (baseUrl, payload) =>
  request(baseUrl, '/auth/register', { method: 'POST', body: payload });

export const apiMe = (baseUrl, token) => request(baseUrl, '/auth/me', { token });

export async function apiFetchVehicles(baseUrl, token) {
  const data = await request(baseUrl, '/vehicles', { token });
  return (data.vehicles || []).map(normalizeBackendVehicle);
}

export async function apiCreateVehicle(baseUrl, token, payload) {
  const data = await request(baseUrl, '/vehicles', {
    method: 'POST',
    token,
    body: payload,
  });
  return normalizeBackendVehicle(data.vehicle);
}

export async function apiFetchHistory(baseUrl, token, vehicleId) {
  const data = await request(baseUrl, `/vehicles/${vehicleId}/history`, { token });
  return (data.points || []).map(normalizeHistoryPoint);
}

export async function apiSendCommand(baseUrl, token, vehicleId, command) {
  const data = await request(baseUrl, `/vehicles/${vehicleId}/command`, {
    method: 'POST',
    token,
    body: { command },
  });
  return {
    ...data,
    vehicle: data.vehicle ? normalizeBackendVehicle(data.vehicle) : null,
  };
}

export async function apiFetchGeofences(baseUrl, token) {
  const data = await request(baseUrl, '/geofences', { token });
  return (data.geofences || []).map(normalizeGeofence);
}

export async function apiCreateGeofence(baseUrl, token, payload) {
  const data = await request(baseUrl, '/geofences', {
    method: 'POST',
    token,
    body: payload,
  });
  return normalizeGeofence(data.geofence);
}

export async function apiToggleGeofence(baseUrl, token, id, active) {
  const data = await request(baseUrl, `/geofences/${id}`, {
    method: 'PATCH',
    token,
    body: { active },
  });
  return normalizeGeofence(data.geofence);
}

export async function apiDeleteGeofence(baseUrl, token, id) {
  return request(baseUrl, `/geofences/${id}`, { method: 'DELETE', token });
}

export async function apiFetchAlerts(baseUrl, token) {
  const data = await request(baseUrl, '/alerts', { token });
  return (data.alerts || []).map(normalizeAlert);
}

export async function apiFetchFuelPrices(baseUrl, token) {
  return request(baseUrl, '/fuel-prices', { token });
}

export async function apiUpdateFuelPrices(baseUrl, token, diesel_price, petrol_price) {
  return request(baseUrl, '/fuel-prices', {
    method: 'PUT',
    token,
    body: { diesel_price, petrol_price },
  });
}

export async function apiFetchTickets(baseUrl, token) {
  const data = await request(baseUrl, '/tickets', { token });
  return (data.tickets || []).map(normalizeTicket);
}

export async function apiCreateTicket(baseUrl, token, payload) {
  const data = await request(baseUrl, '/tickets', {
    method: 'POST',
    token,
    body: payload,
  });
  return normalizeTicket(data.ticket);
}

export async function apiReplyTicket(baseUrl, token, id, reply) {
  const data = await request(baseUrl, `/tickets/${id}/reply`, {
    method: 'PUT',
    token,
    body: { reply },
  });
  return normalizeTicket(data.ticket);
}

export async function apiFetchReportSummary(baseUrl, token) {
  const data = await request(baseUrl, '/reports/summary', { token });
  return data.summary || [];
}

export function connectLiveSocket(socketUrl, token, { onVehicleUpdate, onAlert, onStatus }) {
  const socket = io(socketUrl, {
    transports: ['websocket', 'polling'],
    auth: { token: token || '' },
  });
  socket.on('connect', () => onStatus?.(true));
  socket.on('disconnect', () => onStatus?.(false));
  socket.on('connect_error', () => onStatus?.(false));
  socket.on('vehicle:update', (payload) => {
    onVehicleUpdate?.(normalizeBackendVehicle(payload));
  });
  socket.on('vehicle:alert', (payload) => {
    onAlert?.(normalizeAlert(payload));
  });
  return socket;
}

export function formatSince(timestamp) {
  const minsTotal = Math.max(0, Math.floor((Date.now() - timestamp) / 60000));
  const days = Math.floor(minsTotal / 1440);
  const hours = Math.floor((minsTotal % 1440) / 60);
  const mins = minsTotal % 60;
  if (days > 0) return `${days}d ${hours}h ${mins}m`;
  if (hours > 0) return `${hours}h ${mins}m`;
  return `${mins}m`;
}

export function formatDateTime(timestamp) {
  const d = new Date(timestamp);
  const p = (n) => String(n).padStart(2, '0');
  return `${p(d.getDate())}/${p(d.getMonth() + 1)}/${d.getFullYear()} ${p(d.getHours())}:${p(d.getMinutes())}:${p(d.getSeconds())}`;
}
