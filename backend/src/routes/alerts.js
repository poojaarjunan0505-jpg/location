const express = require('express');
const pool = require('../config/db');
const auth = require('../middleware/auth');

const router = express.Router();

router.get('/', auth, async (_req, res) => {
  try {
    const [rows] = await pool.query(
      `SELECT a.*, v.plate_number, v.vehicle_type
       FROM alerts a
       JOIN vehicles v ON v.id = a.vehicle_id
       ORDER BY a.created_at DESC
       LIMIT 100`
    );
    return res.json({ alerts: rows });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

module.exports = router;
