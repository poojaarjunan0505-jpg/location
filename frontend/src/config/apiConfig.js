const isViteDev =
  typeof window !== 'undefined' && window.location.port === '5173';
const origin =
  typeof window !== 'undefined' ? window.location.origin : 'http://localhost:5000';

const defaultBaseUrl = isViteDev ? 'http://localhost:5000/api' : `${origin}/api`;
const defaultSocketUrl = isViteDev ? 'http://localhost:5000' : origin;

/**
 * TEMPORARY CUSTOMER PREVIEW MODE (for GitHub Pages link):
 * - true  -> All login (admin / admin123) and fleet data run in frontend only (no backend needed).
 * - false -> Switch back to live Node.js + Express + MySQL + Socket.IO backend.
 */
export const TEMP_FRONTEND_ONLY = true;

export const API_CONFIG = {
  appName: 'GPS Track',
  appMonogram: 'GT',
  appVersion: '1.0.0',
  isViteDev,
  baseUrl: import.meta.env.VITE_API_URL || defaultBaseUrl,
  socketUrl: import.meta.env.VITE_SOCKET_URL || defaultSocketUrl,
};

export function openInGoogleMaps(lat, lng) {
  window.open(
    `https://www.google.com/maps/search/?api=1&query=${lat},${lng}`,
    '_blank',
    'noopener,noreferrer'
  );
}

export function openDirectionsInGoogleMaps(lat, lng) {
  window.open(
    `https://www.google.com/maps/dir/?api=1&destination=${lat},${lng}&travelmode=driving`,
    '_blank',
    'noopener,noreferrer'
  );
}

export function openStreetViewInGoogleMaps(lat, lng) {
  window.open(
    `https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=${lat},${lng}`,
    '_blank',
    'noopener,noreferrer'
  );
}
