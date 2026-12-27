const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const pool = require('../config/db');
const auth = require('../middleware/auth');

const router = express.Router();

router.post('/login', async (req, res) => {
  try {
    const { username, password } = req.body;
    if (!username || !password) {
      return res.status(400).json({ message: 'Username and password required' });
    }
    const [rows] = await pool.query('SELECT * FROM users WHERE username = ? LIMIT 1', [username]);
    if (!rows.length) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }
    const user = rows[0];
    const ok = await bcrypt.compare(password, user.password_hash);
    if (!ok) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }
    const token = jwt.sign(
      { id: user.id, username: user.username, role: user.role },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
    );
    return res.json({
      token,
      user: {
        id: user.id,
        username: user.username,
        full_name: user.full_name,
        role: user.role,
      },
    });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

function normalizePhone(raw) {
  const trimmed = String(raw || '').trim();
  const hasPlus = trimmed.startsWith('+');
  const digits = trimmed.replace(/\D/g, '');
  return (hasPlus ? '+' : '') + digits;
}

router.post('/register', async (req, res) => {
  try {
    const { username, password, full_name, phone } = req.body;
    const cleanUsername = String(username || '').trim();
    const cleanName = String(full_name || '').trim();
    const cleanPhone = normalizePhone(phone);
    const digitsOnly = cleanPhone.replace(/\D/g, '');

    if (!cleanUsername || !password || !cleanName || !cleanPhone) {
      return res.status(400).json({
        message: 'Username, password, full name, and phone number are required',
      });
    }
    if (digitsOnly.length < 10 || digitsOnly.length > 15) {
      return res.status(400).json({
        message: 'Enter a valid phone number (10 to 15 digits)',
      });
    }

    const [existingUsers] = await pool.query(
      'SELECT username, phone FROM users WHERE username = ? OR phone = ? LIMIT 1',
      [cleanUsername, cleanPhone]
    );
    if (existingUsers.length > 0) {
      const existing = existingUsers[0];
      if (existing.username.toLowerCase() === cleanUsername.toLowerCase()) {
        return res.status(409).json({ message: 'Username is already taken' });
      }
      return res.status(409).json({ message: 'Phone number is already registered' });
    }

    const hash = await bcrypt.hash(password, 10);
    const [result] = await pool.query(
      'INSERT INTO users (username, password_hash, full_name, phone) VALUES (?, ?, ?, ?)',
      [cleanUsername, hash, cleanName, cleanPhone]
    );
    return res.status(201).json({
      id: result.insertId,
      username: cleanUsername,
      full_name: cleanName,
      phone: cleanPhone,
    });
  } catch (err) {
    if (err.code === 'ER_DUP_ENTRY') {
      if (String(err.message).includes('phone')) {
        return res.status(409).json({ message: 'Phone number is already registered' });
      }
      return res.status(409).json({ message: 'Username is already taken' });
    }
    return res.status(500).json({ message: err.message });
  }
});

router.get('/me', auth, async (req, res) => {
  const [rows] = await pool.query(
    'SELECT id, username, full_name, role, phone FROM users WHERE id = ? LIMIT 1',
    [req.user.id]
  );
  if (!rows.length) return res.status(404).json({ message: 'User not found' });
  return res.json({ user: rows[0] });
});

module.exports = router;
