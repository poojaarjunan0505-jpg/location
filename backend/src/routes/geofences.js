const express = require('express');
const pool = require('../config/db');
const auth = require('../middleware/auth');

const router = express.Router();

router.get('/', auth, async (req, res) => {
  const [rows] = await pool.query(
    'SELECT * FROM geofences WHERE owner_id = ? OR ? = "admin" ORDER BY id DESC',
    [req.user.id, req.user.role]
  );
  res.json({ geofences: rows });
});

router.post('/', auth, async (req, res) => {
  const { name, latitude, longitude, radius_meters = 1500 } = req.body;
  if (!name || latitude == null || longitude == null) {
    return res.status(400).json({ message: 'name, latitude, longitude required' });
  }
  const [result] = await pool.query(
    'INSERT INTO geofences (owner_id, name, latitude, longitude, radius_meters) VALUES (?, ?, ?, ?, ?)',
    [req.user.id, name, latitude, longitude, radius_meters]
  );
  return res.status(201).json({ id: result.insertId, name });
});

router.delete('/:id', auth, async (req, res) => {
  await pool.query('DELETE FROM geofences WHERE id = ?', [req.params.id]);
  return res.json({ ok: true });
});

module.exports = router;
