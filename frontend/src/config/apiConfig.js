export const API_CONFIG = {
  appName: 'GPS Track',
  appMonogram: 'GT',
  appVersion: '1.0.0',
  baseUrl: import.meta.env.VITE_API_URL || 'http://localhost:5000/api',
  socketUrl: import.meta.env.VITE_SOCKET_URL || 'http://localhost:5000',
  defaultMockMode: (import.meta.env.VITE_USE_MOCK ?? 'true') !== 'false',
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
