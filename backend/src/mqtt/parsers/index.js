/**
 * Pluggable GPS hardware protocol parsers.
 * Incoming MQTT payload (from hardware gateway, TCP-to-MQTT bridge, or simulator)
 * is normalized into:
 *   { imei, latitude, longitude, speedKmh, heading, ignition, acOn, batteryPercent, gsmSignal, satellites, recordedAt, address }
 *
 * Once you share your exact tracker model (GT06/Concox, Teltonika FMB/FMC, Coban TK103/303),
 * plug in its exact binary/ASCII decoder inside the corresponding parser function below.
 */

function parseJsonTelemetry(imeiFromTopic, rawString) {
  const data = JSON.parse(rawString);
  return {
    imei: String(data.imei || imeiFromTopic),
    latitude: Number(data.latitude ?? data.lat),
    longitude: Number(data.longitude ?? data.lng ?? data.lon),
    speedKmh: Number(data.speed_kmh ?? data.speed ?? 0),
    heading: Number(data.heading ?? data.course ?? 0),
    ignition: Boolean(data.ignition ?? data.acc ?? false),
    acOn: Boolean(data.ac_on ?? data.ac ?? false),
    batteryPercent: Number(data.battery_percent ?? data.battery ?? 100),
    gsmSignal: Number(data.gsm_signal ?? data.gsm ?? 3),
    satellites: Number(data.satellites ?? data.sats ?? 0),
    address: data.address || null,
    recordedAt: data.recorded_at ? new Date(data.recorded_at) : new Date(),
    raw: data,
  };
}

function parseGt06Payload(imeiFromTopic, buffer) {
  // If a TCP-to-MQTT gateway forwards JSON, handle it transparently.
  const text = buffer.toString('utf8').trim();
  if (text.startsWith('{')) return parseJsonTelemetry(imeiFromTopic, text);
  // TODO: Implement raw binary GT06/Concox 0x12 / 0x22 location packet decoding once model is confirmed.
  throw new Error('Raw binary GT06 frame received — share exact device model to enable frame decoder.');
}

function parseTeltonikaPayload(imeiFromTopic, buffer) {
  const text = buffer.toString('utf8').trim();
  if (text.startsWith('{')) return parseJsonTelemetry(imeiFromTopic, text);
  // TODO: Implement Codec 8 / Codec 8 Extended binary decoding once model is confirmed.
  throw new Error('Raw binary Teltonika frame received — share exact device model to enable frame decoder.');
}

function parseCobanPayload(imeiFromTopic, buffer) {
  const text = buffer.toString('utf8').trim();
  if (text.startsWith('{')) return parseJsonTelemetry(imeiFromTopic, text);
  // Basic Coban TK103/TK303 ASCII tracker format example:
  // imei:123456789012345,tracker,261226120000,,F,063000.000,A,1303.7200,N,08013.1400,E,0.00,0;
  const match = text.match(/imei:(\d+).*?([AV]),([\d.]+),([NS]),([\d.]+),([EW]),([\d.]+),([\d.]+)/i);
  if (!match) {
    throw new Error('Unrecognized Coban packet format');
  }
  const toDecimal = (raw, hemi) => {
    const val = Number(raw);
    const deg = Math.floor(val / 100);
    const min = val - deg * 100;
    const dec = deg + min / 60;
    return hemi === 'S' || hemi === 'W' ? -dec : dec;
  };
  return {
    imei: match[1] || imeiFromTopic,
    latitude: toDecimal(match[3], match[4]),
    longitude: toDecimal(match[5], match[6]),
    speedKmh: Number(match[7]) * 1.852, // knots -> km/h
    heading: Number(match[8]) || 0,
    ignition: Number(match[7]) > 0,
    acOn: false,
    batteryPercent: 100,
    gsmSignal: 3,
    satellites: 10,
    address: null,
    recordedAt: new Date(),
    raw: { ascii: text },
  };
}

function parseTelemetry(topic, payloadBuffer) {
  const parts = topic.split('/');
  const imeiFromTopic = parts[1] || '';
  const text = payloadBuffer.toString('utf8').trim();

  if (text.startsWith('{')) {
    return parseJsonTelemetry(imeiFromTopic, text);
  }
  if (text.toLowerCase().startsWith('imei:')) {
    return parseCobanPayload(imeiFromTopic, payloadBuffer);
  }
  if (payloadBuffer.length >= 2 && payloadBuffer[0] === 0x78 && payloadBuffer[1] === 0x78) {
    return parseGt06Payload(imeiFromTopic, payloadBuffer);
  }
  return parseTeltonikaPayload(imeiFromTopic, payloadBuffer);
}

module.exports = {
  parseTelemetry,
  parseJsonTelemetry,
  parseGt06Payload,
  parseTeltonikaPayload,
  parseCobanPayload,
};
