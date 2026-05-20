const express = require('express');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const db = require('../models/db');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

const signToken = (payload) => jwt.sign(payload, process.env.JWT_SECRET, {
  expiresIn: process.env.JWT_EXPIRES_IN || '1d'
});

router.post('/login', (req, res, next) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ message: 'Email and password are required' });
  }

  db.query('SELECT * FROM employees WHERE email = ? AND is_active = TRUE', [email], (err, results) => {
    if (err) return next(err);
    if (results.length === 0) return res.status(401).json({ message: 'Invalid credentials' });

    const user = results[0];
    bcrypt.compare(password, user.password, (bcryptErr, isMatch) => {
      if (bcryptErr) return next(bcryptErr);
      if (!isMatch) return res.status(401).json({ message: 'Invalid credentials' });

      const token = signToken({ id: user.id, email: user.email, role: user.role });
      res.json({
        token,
        user: {
          id: user.id,
          first_name: user.first_name,
          last_name: user.last_name,
          email: user.email,
          role: user.role,
          department: user.department,
          designation: user.designation
        }
      });
    });
  });
});

router.post('/admin/login', (req, res, next) => {
  const { username, password } = req.body;

  if (!username || !password) {
    return res.status(400).json({ message: 'Username and password are required' });
  }

  db.query('SELECT * FROM admin_users WHERE username = ? OR email = ?', [username, username], (err, results) => {
    if (err) return next(err);
    if (results.length === 0) return res.status(401).json({ message: 'Invalid credentials' });

    const admin = results[0];
    bcrypt.compare(password, admin.password, (bcryptErr, isMatch) => {
      if (bcryptErr) return next(bcryptErr);
      if (!isMatch) return res.status(401).json({ message: 'Invalid credentials' });

      const token = signToken({ id: admin.id, username: admin.username, role: 'admin' });
      res.json({
        token,
        user: {
          id: admin.id,
          username: admin.username,
          email: admin.email,
          role: 'admin'
        }
      });
    });
  });
});

router.get('/me', authenticateToken, (req, res, next) => {
  if (req.user.role === 'admin') {
    return db.query('SELECT id, username, email, created_at FROM admin_users WHERE id = ?', [req.user.id], (err, rows) => {
      if (err) return next(err);
      res.json({ user: { ...rows[0], role: 'admin' } });
    });
  }

  db.query(
    'SELECT id, first_name, last_name, email, role, department, designation, created_at FROM employees WHERE id = ?',
    [req.user.id],
    (err, rows) => {
      if (err) return next(err);
      res.json({ user: rows[0] });
    }
  );
});

router.post('/register', (req, res, next) => {
  const { first_name, last_name, email, password, department, designation, role = 'employee' } = req.body;

  if (!first_name || !last_name || !email || !password) {
    return res.status(400).json({ message: 'All required fields must be provided' });
  }

  bcrypt.hash(password, 10, (hashErr, hashedPassword) => {
    if (hashErr) return next(hashErr);

    db.query(
      'INSERT INTO employees (first_name, last_name, email, password, role, department, designation) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [first_name, last_name, email, hashedPassword, role, department || null, designation || null],
      (err, result) => {
        if (err && err.code === 'ER_DUP_ENTRY') {
          return res.status(400).json({ message: 'Email already exists' });
        }
        if (err) return next(err);
        res.status(201).json({ message: 'Employee registered successfully', userId: result.insertId });
      }
    );
  });
});

module.exports = router;
