const express = require('express');
const pool = require('../config/db');
const auth = require('../middleware/auth');

const router = express.Router();

router.get('/fuel-prices', auth, async (_req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM fuel_prices WHERE id = 1');
    const row = rows[0] || { diesel_price: 92.4, petrol_price: 100.75 };
    return res.json({
      diesel_price: Number(row.diesel_price),
      petrol_price: Number(row.petrol_price),
      updated_at: row.updated_at || null,
    });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

router.put('/fuel-prices', auth, async (req, res) => {
  try {
    const dieselPrice = Number(req.body.diesel_price);
    const petrolPrice = Number(req.body.petrol_price);
    if (Number.isNaN(dieselPrice) || Number.isNaN(petrolPrice)) {
      return res.status(400).json({ message: 'Valid diesel_price and petrol_price required' });
    }
    await pool.query(
      `INSERT INTO fuel_prices (id, diesel_price, petrol_price) VALUES (1, ?, ?)
       ON DUPLICATE KEY UPDATE diesel_price = VALUES(diesel_price), petrol_price = VALUES(petrol_price)`,
      [dieselPrice, petrolPrice]
    );
    return res.json({ ok: true, diesel_price: dieselPrice, petrol_price: petrolPrice });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

router.get('/tickets', auth, async (_req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM support_tickets ORDER BY id DESC');
    return res.json({ tickets: rows });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

router.post('/tickets', auth, async (req, res) => {
  try {
    const { subject, vehicle_plate, message } = req.body;
    if (!subject || !message) {
      return res.status(400).json({ message: 'subject and message are required' });
    }
    const [result] = await pool.query(
      'INSERT INTO support_tickets (user_id, vehicle_plate, subject, message) VALUES (?, ?, ?, ?)',
      [req.user.id, vehicle_plate || null, String(subject).trim(), String(message).trim()]
    );
    const [rows] = await pool.query('SELECT * FROM support_tickets WHERE id = ? LIMIT 1', [result.insertId]);
    return res.status(201).json({ ticket: rows[0] });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

router.put('/tickets/:id/reply', auth, async (req, res) => {
  try {
    const { reply } = req.body;
    if (!reply || !String(reply).trim()) {
      return res.status(400).json({ message: 'reply is required' });
    }
    await pool.query(
      `UPDATE support_tickets SET reply = ?, status = 'answered' WHERE id = ?`,
      [String(reply).trim(), req.params.id]
    );
    const [rows] = await pool.query('SELECT * FROM support_tickets WHERE id = ? LIMIT 1', [req.params.id]);
    if (!rows.length) return res.status(404).json({ message: 'Ticket not found' });
    return res.json({ ticket: rows[0] });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

router.get('/reports/summary', auth, async (_req, res) => {
  try {
    const [rows] = await pool.query(
      `SELECT v.id, v.plate_number, v.vehicle_type, v.model_name, v.speed_limit_kmh,
              lp.today_km, lp.fuel_used_liters, lp.speed_kmh, lp.status, lp.status_since, lp.last_updated, lp.address
       FROM vehicles v
       LEFT JOIN latest_positions lp ON lp.vehicle_id = v.id
       ORDER BY v.id`
    );
    return res.json({ summary: rows });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

module.exports = router;
