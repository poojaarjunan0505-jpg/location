import { useEffect, useMemo, useRef, useState } from 'react';
import L from 'leaflet';
import {
  Crosshair,
  Layers,
  Lock,
  LockOpen,
  Map as MapIcon,
  Maximize2,
  Minus,
  Navigation,
  Play,
  Plus,
  UserRound,
} from 'lucide-react';
import {
  openDirectionsInGoogleMaps,
  openInGoogleMaps,
  openStreetViewInGoogleMaps,
} from '../config/apiConfig';
import { STATUS_META } from '../services/fleetStore';

const LAYERS = {
  hybrid: {
    label: 'Hybrid',
    urls: [
      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
      'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Transportation/MapServer/tile/{z}/{y}/{x}',
      'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
    ],
  },
  satellite: {
    label: 'Satellite',
    urls: [
      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
    ],
  },
  street: {
    label: 'Street',
    urls: ['https://tile.openstreetmap.org/{z}/{x}/{y}.png'],
  },
};

function makeMarkerIcon(vehicle, isSelected) {
  const color = (STATUS_META[vehicle.status] || STATUS_META.stopped).color;
  const emoji =
    vehicle.type === 'bus'
      ? 'B'
      : vehicle.type === 'lorry'
        ? 'L'
        : vehicle.type === 'van'
          ? 'V'
          : vehicle.type === 'bike'
            ? 'M'
            : 'C';
  const size = isSelected ? 40 : 32;
  const border = isSelected ? '3px solid #fff' : '2px solid #fff';
  return L.divIcon({
    className: '',
    iconSize: [size, size],
    iconAnchor: [size / 2, size / 2],
    html: `<div style="
      width:${size}px;height:${size}px;border-radius:50%;
      background:${color};border:${border};
      color:#fff;font-weight:800;font-size:${isSelected ? 15 : 12}px;
      display:flex;align-items:center;justify-content:center;
      box-shadow:0 3px 10px rgba(0,0,0,0.45);
    ">${emoji}</div>`,
  });
}

export default function LiveMapPage({
  vehicles,
  history,
  geofences,
  initialVehicleId,
  showGeofences,
  onToggleLock,
  onOpenHistory,
}) {
  const mapEl = useRef(null);
  const mapRef = useRef(null);
  const tilesRef = useRef([]);
  const markersRef = useRef({});
  const geofenceGroupRef = useRef(null);
  const trailRef = useRef(null);

  const [selectedId, setSelectedId] = useState(
    initialVehicleId || vehicles[0]?.id || null
  );
  const [layerMode, setLayerMode] = useState('hybrid');
  const [follow, setFollow] = useState(false);

  const selected = useMemo(
    () => vehicles.find((v) => v.id === selectedId) || vehicles[0] || null,
    [vehicles, selectedId]
  );

  // Initialize Leaflet map once
  useEffect(() => {
    if (!mapEl.current || mapRef.current) return;
    const center = selected
      ? [selected.latitude, selected.longitude]
      : [13.062, 80.219];
    const map = L.map(mapEl.current, {
      center,
      zoom: initialVehicleId ? 15 : 11,
      zoomControl: false,
    });
    mapRef.current = map;
    geofenceGroupRef.current = L.layerGroup().addTo(map);
    return () => {
      map.remove();
      mapRef.current = null;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // Switch tile layers (Hybrid / Satellite / Street)
  useEffect(() => {
    const map = mapRef.current;
    if (!map) return;
    tilesRef.current.forEach((l) => map.removeLayer(l));
    tilesRef.current = LAYERS[layerMode].urls.map((url) =>
      L.tileLayer(url, {
        maxZoom: 19,
        attribution:
          layerMode === 'street' ? '&copy; OpenStreetMap' : '&copy; Esri World Imagery',
      }).addTo(map)
    );
  }, [layerMode]);

  // Render geofences
  useEffect(() => {
    const group = geofenceGroupRef.current;
    if (!group) return;
    group.clearLayers();
    if (!showGeofences) return;
    geofences
      .filter((g) => g.active)
      .forEach((z) => {
        L.circle([z.latitude, z.longitude], {
          radius: z.radiusMeters,
          color: '#ffd740',
          weight: 2,
          fillColor: '#3e1255',
          fillOpacity: 0.16,
        })
          .bindTooltip(z.name)
          .addTo(group);
      });
  }, [geofences, showGeofences]);

  // Render live vehicle markers + route trail
  useEffect(() => {
    const map = mapRef.current;
    if (!map) return;

    vehicles.forEach((v) => {
      const isSelected = v.id === selected?.id;
      const icon = makeMarkerIcon(v, isSelected);
      if (markersRef.current[v.id]) {
        markersRef.current[v.id].setLatLng([v.latitude, v.longitude]);
        markersRef.current[v.id].setIcon(icon);
      } else {
        const marker = L.marker([v.latitude, v.longitude], { icon })
          .addTo(map)
          .on('click', () => setSelectedId(v.id));
        markersRef.current[v.id] = marker;
      }
    });

    if (trailRef.current) {
      map.removeLayer(trailRef.current);
      trailRef.current = null;
    }
    if (selected) {
      const pts = (history[selected.id] || []).map((p) => [p.latitude, p.longitude]);
      if (pts.length > 1) {
        trailRef.current = L.polyline(pts, {
          color: '#00e5ff',
          weight: 4,
          opacity: 0.92,
        }).addTo(map);
      }
      if (follow) {
        map.panTo([selected.latitude, selected.longitude], { animate: true });
      }
    }
  }, [vehicles, history, selected, follow]);

  const cycleLayer = () => {
    setLayerMode((prev) =>
      prev === 'hybrid' ? 'satellite' : prev === 'satellite' ? 'street' : 'hybrid'
    );
  };

  const fitAll = () => {
    const map = mapRef.current;
    if (!map || !vehicles.length) return;
    const bounds = L.latLngBounds(vehicles.map((v) => [v.latitude, v.longitude]));
    map.fitBounds(bounds, { padding: [50, 90] });
  };

  return (
    <div className="map-page">
      <div ref={mapEl} className="map-container" />

      <button type="button" className="map-layer-pill" onClick={cycleLayer}>
        <Layers size={16} color="#3e1255" />
        <span>{LAYERS[layerMode].label}</span>
      </button>

      <div className="map-controls">
        <button
          type="button"
          className={`map-ctrl-btn ${follow ? 'active' : ''}`}
          title={follow ? 'Stop following' : 'Follow selected vehicle'}
          aria-label="Follow vehicle"
          onClick={() => {
            setFollow((f) => !f);
            if (!follow && selected && mapRef.current) {
              mapRef.current.setView([selected.latitude, selected.longitude], 15);
            }
          }}
        >
          <Crosshair size={18} />
        </button>
        <button
          type="button"
          className="map-ctrl-btn"
          title="Fit all vehicles"
          aria-label="Fit all vehicles"
          onClick={fitAll}
        >
          <Maximize2 size={17} />
        </button>
        <button
          type="button"
          className="map-ctrl-btn"
          title="Zoom in"
          aria-label="Zoom in"
          onClick={() => mapRef.current?.zoomIn()}
        >
          <Plus size={18} />
        </button>
        <button
          type="button"
          className="map-ctrl-btn"
          title="Zoom out"
          aria-label="Zoom out"
          onClick={() => mapRef.current?.zoomOut()}
        >
          <Minus size={18} />
        </button>
      </div>

      {selected && (
        <div className="map-vehicle-card">
          <div className="row-between">
            <div>
              <div style={{ fontWeight: 800, fontSize: 15 }}>
                {selected.plateNumber} · {selected.modelName}
              </div>
              <div style={{ fontSize: 12, color: '#6b6575' }}>
                Driver: {selected.driverName} ({selected.driverPhone})
              </div>
            </div>
            <span
              style={{
                background: (STATUS_META[selected.status] || STATUS_META.stopped).color,
                color: '#fff',
                fontWeight: 700,
                fontSize: 11.5,
                padding: '4px 10px',
                borderRadius: 12,
              }}
            >
              {Math.round(selected.speedKmh)} km/h
            </span>
          </div>

          <div style={{ fontSize: 11.5, color: '#6b6575', marginTop: 6 }}>
            {selected.latitude.toFixed(5)}, {selected.longitude.toFixed(5)} &bull; {selected.address}
          </div>

          <div className="quick-launch-row">
            <button
              type="button"
              className="launch-btn"
              style={{ background: '#e8f0fe', color: '#1a73e8', borderColor: '#c6dafc' }}
              onClick={() => openInGoogleMaps(selected.latitude, selected.longitude)}
            >
              <MapIcon size={14} /> Google Maps
            </button>
            <button
              type="button"
              className="launch-btn"
              style={{ background: '#e6f4ea', color: '#1e8e3e', borderColor: '#ceead6' }}
              onClick={() => openDirectionsInGoogleMaps(selected.latitude, selected.longitude)}
            >
              <Navigation size={14} /> Navigate
            </button>
            <button
              type="button"
              className="launch-btn"
              style={{ background: '#fef0e6', color: '#e65100', borderColor: '#fbd4b7' }}
              onClick={() => openStreetViewInGoogleMaps(selected.latitude, selected.longitude)}
            >
              <UserRound size={14} /> Street View
            </button>
          </div>

          <div className="btn-pair">
            <button
              type="button"
              className="btn-outline"
              onClick={() => onOpenHistory(selected)}
            >
              <Play size={16} /> History
            </button>
            <button
              type="button"
              className="btn-primary"
              style={{
                background: selected.engineLocked ? '#28a745' : undefined,
                display: 'inline-flex',
                alignItems: 'center',
                justifyContent: 'center',
                gap: 6,
                padding: '10px 14px',
              }}
              onClick={() => onToggleLock(selected.id)}
            >
              {selected.engineLocked ? <LockOpen size={16} /> : <Lock size={16} />}
              {selected.engineLocked ? 'Unlock' : 'Lock Engine'}
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
