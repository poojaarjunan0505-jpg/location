import { useEffect, useMemo, useRef, useState } from 'react';
import L from 'leaflet';
import { ExternalLink, Layers, Pause, Play } from 'lucide-react';
import { openInGoogleMaps } from '../config/apiConfig';
import { apiFetchHistory } from '../services/fleetStore';

export default function HistoryPlaybackPage({
  vehicle,
  apiBaseUrl,
  token,
  localPoints,
}) {
  const mapEl = useRef(null);
  const mapRef = useRef(null);
  const tileRef = useRef(null);
  const fullLineRef = useRef(null);
  const traveledRef = useRef(null);
  const markerRef = useRef(null);

  const [points, setPoints] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [index, setIndex] = useState(0);
  const [playing, setPlaying] = useState(false);
  const [speedMult, setSpeedMult] = useState(1);
  const [satellite, setSatellite] = useState(true);

  useEffect(() => {
    if (localPoints) {
      setPoints(localPoints);
      setIndex(Math.max(0, localPoints.length - 1));
      setLoading(false);
      setError('');
      setPlaying(false);
      return;
    }
    let cancelled = false;
    setLoading(true);
    setError('');
    setPlaying(false);
    apiFetchHistory(apiBaseUrl, token, vehicle.id)
      .then((pts) => {
        if (cancelled) return;
        setPoints(pts);
        setIndex(Math.max(0, pts.length - 1));
      })
      .catch((err) => {
        if (!cancelled) setError(err.message || 'Failed to load history.');
      })
      .finally(() => {
        if (!cancelled) setLoading(false);
      });
    return () => {
      cancelled = true;
    };
  }, [apiBaseUrl, token, vehicle.id, localPoints]);

  const point = points[index] || null;
  const maxSpeed = useMemo(
    () => (points.length ? Math.max(...points.map((p) => p.speedKmh)) : 0),
    [points]
  );
  const avgSpeed = useMemo(
    () =>
      points.length
        ? points.reduce((s, p) => s + p.speedKmh, 0) / points.length
        : 0,
    [points]
  );

  useEffect(() => {
    if (!mapEl.current || mapRef.current) return;
    mapRef.current = L.map(mapEl.current, {
      center: [vehicle.latitude, vehicle.longitude],
      zoom: 13,
    });
    return () => {
      mapRef.current?.remove();
      mapRef.current = null;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  useEffect(() => {
    const map = mapRef.current;
    if (!map) return;
    if (tileRef.current) map.removeLayer(tileRef.current);
    const url = satellite
      ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
      : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
    tileRef.current = L.tileLayer(url, { maxZoom: 19 }).addTo(map);
  }, [satellite]);

  useEffect(() => {
    const map = mapRef.current;
    if (!map) return;

    if (fullLineRef.current) {
      map.removeLayer(fullLineRef.current);
      fullLineRef.current = null;
    }
    if (traveledRef.current) {
      map.removeLayer(traveledRef.current);
      traveledRef.current = null;
    }

    if (!points.length) {
      map.setView([vehicle.latitude, vehicle.longitude], 13);
      return;
    }

    const allLatLng = points.map((p) => [p.latitude, p.longitude]);
    const traveled = allLatLng.slice(0, index + 1);

    fullLineRef.current = L.polyline(allLatLng, {
      color: 'rgba(255,255,255,0.7)',
      weight: 4,
    }).addTo(map);
    traveledRef.current = L.polyline(traveled, {
      color: '#00e5ff',
      weight: 5,
    }).addTo(map);

    const curr = allLatLng[Math.min(index, allLatLng.length - 1)];
    if (markerRef.current) {
      markerRef.current.setLatLng(curr);
    } else {
      markerRef.current = L.circleMarker(curr, {
        radius: 9,
        color: '#fff',
        weight: 3,
        fillColor: '#ef6c42',
        fillOpacity: 1,
      }).addTo(map);
    }
    map.panTo(curr, { animate: true });
  }, [points, index, vehicle.latitude, vehicle.longitude]);

  useEffect(() => {
    if (!playing) return;
    const id = setInterval(() => {
      setIndex((curr) => {
        if (curr >= points.length - 1) {
          setPlaying(false);
          return curr;
        }
        return curr + 1;
      });
    }, Math.round(600 / speedMult));
    return () => clearInterval(id);
  }, [playing, speedMult, points.length]);

  const togglePlay = () => {
    if (!points.length) return;
    if (!playing && index >= points.length - 1) setIndex(0);
    setPlaying((p) => !p);
  };

  return (
    <div className="history-layout">
      <div className="history-map">
        <div ref={mapEl} className="map-container" />
        <button
          type="button"
          className="map-layer-pill"
          onClick={() => setSatellite((s) => !s)}
        >
          <Layers size={16} color="#3e1255" />
          <span>{satellite ? 'Satellite' : 'Street'}</span>
        </button>
        {point && (
          <div className="map-controls">
            <button
              type="button"
              className="map-ctrl-btn"
              title="Open point in Google Maps"
              onClick={() => openInGoogleMaps(point.latitude, point.longitude)}
            >
              <ExternalLink size={17} />
            </button>
          </div>
        )}
      </div>

      {error && (
        <div className="error-banner" style={{ margin: '10px 12px 0' }}>
          {error}
        </div>
      )}

      <div className="history-stats">
        <div className="stat-card">
          <div className="stat-value">{vehicle.todayKm.toFixed(1)} km</div>
          <div className="stat-label">Distance</div>
        </div>
        <div className="stat-card">
          <div className="stat-value">{Math.round(maxSpeed)} km/h</div>
          <div className="stat-label">Max Speed</div>
        </div>
        <div className="stat-card">
          <div className="stat-value">{Math.round(avgSpeed)} km/h</div>
          <div className="stat-label">Avg Speed</div>
        </div>
      </div>

      <div className="playback-card">
        {loading ? (
          <div style={{ textAlign: 'center', color: '#6b6575', fontSize: 13 }}>
            Loading GPS history from MySQL...
          </div>
        ) : points.length === 0 ? (
          <div style={{ textAlign: 'center', color: '#6b6575', fontSize: 13 }}>
            No GPS history points recorded yet for {vehicle.plateNumber}.
          </div>
        ) : (
          <>
            {point && (
              <div className="row-between" style={{ fontSize: 13, marginBottom: 6 }}>
                <strong>{new Date(point.timestamp).toLocaleTimeString()}</strong>
                <span style={{ color: '#3e1255', fontWeight: 700 }}>
                  {Math.round(point.speedKmh)} km/h &bull; {point.ignition ? 'IGN ON' : 'IGN OFF'}
                </span>
              </div>
            )}
            <input
              type="range"
              min={0}
              max={Math.max(0, points.length - 1)}
              value={index}
              onChange={(e) => setIndex(Number(e.target.value))}
              style={{ width: '100%', accentColor: '#3e1255' }}
              aria-label="Route playback position"
            />
            <div style={{ display: 'flex', justifyContent: 'center', gap: 12, marginTop: 8 }}>
              <button
                type="button"
                className="btn-primary auto-width"
                onClick={togglePlay}
              >
                {playing ? <Pause size={16} /> : <Play size={16} />}
                {playing ? 'Pause' : 'Play'}
              </button>
              <button
                type="button"
                className="btn-outline"
                onClick={() => setSpeedMult((m) => (m === 1 ? 2 : m === 2 ? 4 : 1))}
              >
                {speedMult}x Speed
              </button>
            </div>
          </>
        )}
      </div>
    </div>
  );
}
