/**
 * TEMPORARY frontend-only customer preview data for GitHub Pages.
 * Keep backend integration intact in `fleetStore.js` — set
 * `TEMP_FRONTEND_ONLY = false` in `src/config/apiConfig.js` to reconnect MySQL.
 */

const ADDRESSES = [
  'Mount Road, Anna Salai, Chennai, Tamil Nadu 600002',
  'NH-48, Sriperumbudur Toll Plaza, Tamil Nadu 602105',
  'GST Road, Tambaram, Chennai, Tamil Nadu 600045',
  'Bypass Road, Maduravoyal, Chennai, Tamil Nadu 600095',
  'OMR IT Corridor, Sholinganallur, Chennai, Tamil Nadu 600119',
  'Koyambedu Bus Terminus, Chennai, Tamil Nadu 600107',
  'SIPCOT Industrial Park, Oragadam, Tamil Nadu 602105',
  'Outer Ring Road, Ambattur, Chennai, Tamil Nadu 600053',
];

function makeHistory(v) {
  const pts = [];
  const now = Date.now();
  let lat = v.latitude - 0.032;
  let lng = v.longitude - 0.028;
  for (let i = 0; i < 24; i++) {
    const t = i / 23;
    const curve = Math.sin(t * Math.PI * 2) * 0.006;
    lat += 0.032 / 23 + curve * 0.14;
    lng += 0.028 / 23 - curve * 0.11;
    const speed =
      v.status === 'stopped'
        ? i < 16
          ? 34 + ((i * 7) % 19)
          : 0
        : 28 + ((i * 11) % Math.max(20, Math.round(v.speedLimitKmh * 0.7)));
    pts.push({
      latitude: lat,
      longitude: lng,
      speedKmh: Number(speed.toFixed(1)),
      heading: (v.heading + curve * 360 + 360) % 360,
      ignition: speed > 0,
      satellites: 11,
      timestamp: new Date(now - (24 - i) * 5 * 60000).toISOString(),
    });
  }
  return pts;
}

export function createTempPreviewData() {
  const now = Date.now();
  const vehicles = [
    {
      id: '1',
      plateNumber: 'TN01AB-4410',
      modelName: 'Volvo B9R AC',
      type: 'bus',
      imei: '864201050011221',
      protocol: 'gt06',
      status: 'running',
      latitude: 13.062,
      longitude: 80.219,
      heading: 62,
      speedKmh: 58,
      speedLimitKmh: 80,
      todayKm: 142.6,
      fuelUsedLiters: 31.69,
      mileageKmpl: 4.5,
      lastUpdated: now,
      statusSince: now - 134 * 60000,
      address: ADDRESSES[5],
      batteryPercent: 92,
      gsmSignal: 4,
      satellites: 13,
      ignitionOn: true,
      acOn: true,
      engineLocked: false,
      driverName: 'Karthik M',
      driverPhone: '+91 98401 11220',
      color: '#1e88e5',
    },
    {
      id: '2',
      plateNumber: 'TN09CL-7821',
      modelName: 'Ashok Leyland 16T',
      type: 'lorry',
      imei: '864201050011222',
      protocol: 'teltonika',
      status: 'overspeed',
      latitude: 12.978,
      longitude: 79.961,
      heading: 255,
      speedKmh: 88,
      speedLimitKmh: 75,
      todayKm: 218.4,
      fuelUsedLiters: 39.71,
      mileageKmpl: 5.5,
      lastUpdated: now,
      statusSince: now - 18 * 60000,
      address: ADDRESSES[1],
      batteryPercent: 78,
      gsmSignal: 3,
      satellites: 12,
      ignitionOn: true,
      acOn: false,
      engineLocked: false,
      driverName: 'Suresh R',
      driverPhone: '+91 98402 44551',
      color: '#e65100',
    },
    {
      id: '3',
      plateNumber: 'TN10DX-2953',
      modelName: 'Swift Dzire',
      type: 'car',
      imei: '864201050011223',
      protocol: 'gt06',
      status: 'stopped',
      latitude: 13.058,
      longitude: 80.264,
      heading: 0,
      speedKmh: 0,
      speedLimitKmh: 90,
      todayKm: 0,
      fuelUsedLiters: 0,
      mileageKmpl: 16.0,
      lastUpdated: now - 2 * 60000,
      statusSince: now - 1709 * 60000,
      address: ADDRESSES[0],
      batteryPercent: 86,
      gsmSignal: 4,
      satellites: 10,
      ignitionOn: false,
      acOn: false,
      engineLocked: true,
      driverName: 'Prakash V',
      driverPhone: '+91 98403 33119',
      color: '#d93832',
    },
    {
      id: '4',
      plateNumber: 'TN22BV-7366',
      modelName: 'Force Traveller',
      type: 'van',
      imei: '864201050011224',
      protocol: 'coban',
      status: 'idle',
      latitude: 12.9249,
      longitude: 80.1,
      heading: 180,
      speedKmh: 0,
      speedLimitKmh: 80,
      todayKm: 46.2,
      fuelUsedLiters: 3.85,
      mileageKmpl: 12.0,
      lastUpdated: now,
      statusSince: now - 24 * 60000,
      address: ADDRESSES[2],
      batteryPercent: 64,
      gsmSignal: 3,
      satellites: 14,
      ignitionOn: true,
      acOn: true,
      engineLocked: false,
      driverName: 'Manikandan S',
      driverPhone: '+91 98404 77882',
      color: '#6a1b9a',
    },
    {
      id: '5',
      plateNumber: 'TN07EH-5190',
      modelName: 'BharatBenz Cargo',
      type: 'lorry',
      imei: '864201050011225',
      protocol: 'teltonika',
      status: 'running',
      latitude: 12.838,
      longitude: 79.969,
      heading: 310,
      speedKmh: 52,
      speedLimitKmh: 75,
      todayKm: 164.8,
      fuelUsedLiters: 29.96,
      mileageKmpl: 5.5,
      lastUpdated: now,
      statusSince: now - 185 * 60000,
      address: ADDRESSES[6],
      batteryPercent: 81,
      gsmSignal: 4,
      satellites: 11,
      ignitionOn: true,
      acOn: false,
      engineLocked: false,
      driverName: 'Selvam K',
      driverPhone: '+91 98405 66001',
      color: '#e65100',
    },
    {
      id: '6',
      plateNumber: 'TN02AZ-1104',
      modelName: 'Tata Starbus',
      type: 'bus',
      imei: '864201050011226',
      protocol: 'gt06',
      status: 'stopped',
      latitude: 13.1143,
      longitude: 80.1548,
      heading: 90,
      speedKmh: 0,
      speedLimitKmh: 70,
      todayKm: 78.5,
      fuelUsedLiters: 17.44,
      mileageKmpl: 4.5,
      lastUpdated: now - 4 * 60000,
      statusSince: now - 312 * 60000,
      address: ADDRESSES[7],
      batteryPercent: 52,
      gsmSignal: 2,
      satellites: 9,
      ignitionOn: false,
      acOn: false,
      engineLocked: false,
      driverName: 'Arun P',
      driverPhone: '+91 98406 88221',
      color: '#1e88e5',
    },
    {
      id: '7',
      plateNumber: 'TN14MK-9012',
      modelName: 'Toyota Innova Crysta',
      type: 'car',
      imei: '864201050011227',
      protocol: 'gt06',
      status: 'running',
      latitude: 12.901,
      longitude: 80.2279,
      heading: 15,
      speedKmh: 44,
      speedLimitKmh: 90,
      todayKm: 92.3,
      fuelUsedLiters: 6.59,
      mileageKmpl: 14.0,
      lastUpdated: now,
      statusSince: now - 68 * 60000,
      address: ADDRESSES[4],
      batteryPercent: 95,
      gsmSignal: 4,
      satellites: 15,
      ignitionOn: true,
      acOn: true,
      engineLocked: false,
      driverName: 'Dinesh B',
      driverPhone: '+91 98407 55330',
      color: '#d93832',
    },
    {
      id: '8',
      plateNumber: 'TN04QB-3328',
      modelName: 'Honda Activa 6G',
      type: 'bike',
      imei: '864201050011228',
      protocol: 'gt06',
      status: 'idle',
      latitude: 13.068,
      longitude: 80.171,
      heading: 120,
      speedKmh: 0,
      speedLimitKmh: 60,
      todayKm: 23.1,
      fuelUsedLiters: 0.48,
      mileageKmpl: 48.0,
      lastUpdated: now,
      statusSince: now - 9 * 60000,
      address: ADDRESSES[3],
      batteryPercent: 44,
      gsmSignal: 3,
      satellites: 10,
      ignitionOn: true,
      acOn: false,
      engineLocked: false,
      driverName: 'Vignesh N',
      driverPhone: '+91 98408 22014',
      color: '#00838f',
    },
  ];

  const historyMap = {};
  for (const v of vehicles) historyMap[v.id] = makeHistory(v);

  return {
    vehicles,
    historyMap,
    geofences: [
      { id: '1', name: 'Chennai Central Depot', latitude: 13.062, longitude: 80.219, radiusMeters: 1500, active: true },
      { id: '2', name: 'Oragadam Industrial Hub', latitude: 12.838, longitude: 79.969, radiusMeters: 2500, active: true },
      { id: '3', name: 'Sriperumbudur Highway Check', latitude: 12.978, longitude: 79.961, radiusMeters: 1800, active: true },
    ],
    alerts: [
      {
        id: '1',
        plate: 'TN09CL-7821',
        type: 'Overspeed',
        message: 'Exceeded 75 km/h limit (recorded 88 km/h near NH-48 Toll).',
        color: '#ef6c42',
        timestamp: now - 6 * 60000,
      },
      {
        id: '2',
        plate: 'TN22BV-7366',
        type: 'Idle Alert',
        message: 'Engine running while stationary for 24 minutes.',
        color: '#e3b834',
        timestamp: now - 24 * 60000,
      },
      {
        id: '3',
        plate: 'TN02AZ-1104',
        type: 'Geofence Exit',
        message: 'Exited Chennai Central Depot boundary.',
        color: '#3ba8d8',
        timestamp: now - 72 * 60000,
      },
    ],
    tickets: [
      {
        id: '1',
        code: 'T-1042',
        subject: 'GPS antenna check on Bus TN01AB-4410',
        plate: 'TN01AB-4410',
        message: 'Confirm antenna placement on bus roof.',
        status: 'Answered',
        reply: 'Verified signal strength at 13 satellites.',
      },
      {
        id: '2',
        code: 'T-1049',
        subject: 'Fuel sensor calibration request',
        plate: 'TN09CL-7821',
        message: 'Need calibration chart added for 250L diesel tank.',
        status: 'Open',
        reply: '',
      },
    ],
  };
}

export function stepTempFleet(vehicles, historyMap) {
  const now = Date.now();
  const nextHistory = { ...historyMap };
  const nextVehicles = vehicles.map((v) => {
    if (v.engineLocked || v.status === 'stopped') return v;
    if (v.status === 'idle') {
      return { ...v, lastUpdated: now, fuelUsedLiters: v.fuelUsedLiters + 0.002 };
    }
    const delta = (Math.random() - 0.45) * 6;
    const newSpeed = Math.max(18, Math.min(v.speedLimitKmh + 14, v.speedKmh + delta));
    const rad = (v.heading * Math.PI) / 180;
    const step = (newSpeed / 3600) * 0.024;
    const newLat = Math.max(12.8, Math.min(13.18, v.latitude + Math.cos(rad) * step));
    const newLng = Math.max(79.92, Math.min(80.32, v.longitude + Math.sin(rad) * step));
    const newHeading = (v.heading + (Math.random() - 0.5) * 14 + 360) % 360;
    const addedKm = newSpeed * (3 / 3600);
    const arr = [
      ...(nextHistory[v.id] || []),
      {
        latitude: newLat,
        longitude: newLng,
        speedKmh: Number(newSpeed.toFixed(1)),
        heading: newHeading,
        ignition: true,
        timestamp: new Date(now).toISOString(),
      },
    ];
    if (arr.length > 80) arr.shift();
    nextHistory[v.id] = arr;
    return {
      ...v,
      latitude: newLat,
      longitude: newLng,
      heading: newHeading,
      speedKmh: newSpeed,
      todayKm: v.todayKm + addedKm,
      fuelUsedLiters: v.fuelUsedLiters + addedKm / v.mileageKmpl,
      lastUpdated: now,
      status: newSpeed > v.speedLimitKmh ? 'overspeed' : 'running',
    };
  });
  return { vehicles: nextVehicles, historyMap: nextHistory };
}
