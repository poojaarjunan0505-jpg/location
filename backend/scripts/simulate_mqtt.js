require('dotenv').config();
const mqtt = require('mqtt');

const brokerUrl = process.env.MQTT_BROKER_URL || 'mqtt://127.0.0.1:1883';
const client = mqtt.connect(brokerUrl);

const vehicles = [
  { imei: '864201050011221', lat: 13.062, lng: 80.219, speed: 54, heading: 65, ac: true },
  { imei: '864201050011222', lat: 12.978, lng: 79.961, speed: 86, heading: 250, ac: false },
  { imei: '864201050011224', lat: 12.9249, lng: 80.100, speed: 0, heading: 180, ac: true },
];

client.on('connect', () => {
  console.log(`[SIM] Publishing GPS packets to ${brokerUrl} every 2s...`);
  setInterval(() => {
    for (const v of vehicles) {
      if (v.speed > 0) {
        const rad = (v.heading * Math.PI) / 180;
        v.lat += Math.cos(rad) * 0.0008;
        v.lng += Math.sin(rad) * 0.0008;
        v.speed = Math.max(20, Math.min(95, v.speed + (Math.random() - 0.5) * 6));
      }
      const payload = {
        imei: v.imei,
        latitude: Number(v.lat.toFixed(6)),
        longitude: Number(v.lng.toFixed(6)),
        speed_kmh: Number(v.speed.toFixed(1)),
        heading: v.heading,
        ignition: true,
        ac_on: v.ac,
        battery_percent: 88,
        gsm_signal: 4,
        satellites: 12,
        recorded_at: new Date().toISOString(),
      };
      client.publish(`gps/${v.imei}/telemetry`, JSON.stringify(payload));
      console.log(`[SIM] -> gps/${v.imei}/telemetry speed=${payload.speed_kmh} km/h`);
    }
  }, 2000);
});
