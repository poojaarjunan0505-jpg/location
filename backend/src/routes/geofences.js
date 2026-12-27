const express = require('express');
const pool = require('../config/db');
const auth = require('../middleware/auth');

const router = express.Router();

router.get('/', auth, async (req, res) => {
  try {
    const [rows] = await pool.query(
      'SELECT * FROM geofences WHERE owner_id = ? OR ? = "admin" ORDER BY id DESC',
      [req.user.id, req.user.role]
    );
    return res.json({ geofences: rows });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

router.post('/', auth, async (req, res) => {
  try {
    const { name, latitude, longitude, radius_meters = 1500 } = req.body;
    if (!name || latitude == null || longitude == null) {
      return res.status(400).json({ message: 'name, latitude, longitude required' });
    }
    const [result] = await pool.query(
      'INSERT INTO geofences (owner_id, name, latitude, longitude, radius_meters) VALUES (?, ?, ?, ?, ?)',
      [req.user.id, String(name).trim(), Number(latitude), Number(longitude), Number(radius_meters) || 1500]
    );
    const [rows] = await pool.query('SELECT * FROM geofences WHERE id = ? LIMIT 1', [result.insertId]);
    return res.status(201).json({ geofence: rows[0] });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

router.patch('/:id', auth, async (req, res) => {
  try {
    const { active } = req.body;
    await pool.query('UPDATE geofences SET active = ? WHERE id = ?', [active ? 1 : 0, req.params.id]);
    const [rows] = await pool.query('SELECT * FROM geofences WHERE id = ? LIMIT 1', [req.params.id]);
    if (!rows.length) return res.status(404).json({ message: 'Geofence not found' });
    return res.json({ geofence: rows[0] });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

router.delete('/:id', auth, async (req, res) => {
  try {
    await pool.query('DELETE FROM geofences WHERE id = ?', [req.params.id]);
    return res.json({ ok: true });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

module.exports = router;
