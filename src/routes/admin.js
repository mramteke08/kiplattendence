const express = require('express');
const bcrypt = require('bcryptjs');
const db = require('../models/db');
const { attendanceToCsv, attendanceToPdf } = require('../utils/exporters');

const router = express.Router();

const buildAttendanceQuery = (filters = {}) => {
  let query = `
    SELECT a.*, e.first_name, e.last_name, e.email, e.department, e.designation
    FROM attendance a
    JOIN employees e ON a.employee_id = e.id
    WHERE 1=1
  `;
  const params = [];

  if (filters.employee_id) {
    query += ' AND a.employee_id = ?';
    params.push(filters.employee_id);
  }
  if (filters.search) {
    query += ' AND (e.first_name LIKE ? OR e.last_name LIKE ? OR e.email LIKE ?)';
    const term = `%${filters.search}%`;
    params.push(term, term, term);
  }
  if (filters.start_date) {
    query += ' AND DATE(a.punch_in_time) >= ?';
    params.push(filters.start_date);
  }
  if (filters.end_date) {
    query += ' AND DATE(a.punch_in_time) <= ?';
    params.push(filters.end_date);
  }

  return { query, params };
};

router.get('/dashboard', (req, res, next) => {
  const query = `
    SELECT
      (SELECT COUNT(*) FROM employees WHERE is_active = TRUE) AS total_employees,
      (SELECT COUNT(*) FROM attendance WHERE DATE(punch_in_time) = CURDATE()) AS today_punches,
      (SELECT COUNT(*) FROM attendance WHERE DATE(punch_in_time) = CURDATE() AND status = 'late') AS late_today,
      (SELECT COALESCE(SUM(working_hours), 0) FROM attendance WHERE MONTH(punch_in_time) = MONTH(CURDATE()) AND YEAR(punch_in_time) = YEAR(CURDATE())) AS month_hours
  `;
  db.query(query, (err, rows) => {
    if (err) return next(err);
    res.json({ summary: rows[0] });
  });
});

router.get('/employees', (req, res, next) => {
  db.query(
    'SELECT id, first_name, last_name, email, role, department, designation, is_active, created_at FROM employees ORDER BY first_name',
    (err, rows) => {
      if (err) return next(err);
      res.json({ employees: rows });
    }
  );
});

router.post('/employees', (req, res, next) => {
  const { first_name, last_name, email, password, department, designation, role = 'employee' } = req.body;

  if (!first_name || !last_name || !email || !password) {
    return res.status(400).json({ message: 'Name, email, and password are required' });
  }

  if (!['employee', 'admin'].includes(role)) {
    return res.status(400).json({ message: 'Invalid employee role' });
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
        res.status(201).json({ message: 'Employee added successfully', userId: result.insertId });
      }
    );
  });
});

router.get('/attendance', (req, res, next) => {
  const page = Number.parseInt(req.query.page || '1', 10);
  const limit = Number.parseInt(req.query.limit || '20', 10);
  const offset = (page - 1) * limit;
  const { query, params } = buildAttendanceQuery(req.query);

  db.query(`${query} ORDER BY a.punch_in_time DESC LIMIT ? OFFSET ?`, [...params, limit, offset], (err, rows) => {
    if (err) return next(err);

    db.query(`SELECT COUNT(*) AS total FROM (${query}) AS x`, params, (countErr, countRows) => {
      if (countErr) return next(countErr);
      res.json({
        attendance: rows,
        pagination: {
          total: countRows[0].total,
          page,
          limit,
          totalPages: Math.ceil(countRows[0].total / limit)
        }
      });
    });
  });
});

router.get('/report/daily', (req, res, next) => {
  const date = req.query.date || new Date().toISOString().slice(0, 10);
  const { query, params } = buildAttendanceQuery({ start_date: date, end_date: date });
  db.query(`${query} ORDER BY a.punch_in_time`, params, (err, rows) => {
    if (err) return next(err);
    res.json({ date, attendance: rows });
  });
});

router.get('/report/weekly', (req, res, next) => {
  const { start_date, end_date } = req.query;
  if (!start_date || !end_date) return res.status(400).json({ message: 'start_date and end_date are required' });

  const { query, params } = buildAttendanceQuery({ start_date, end_date });
  db.query(`${query} ORDER BY a.punch_in_time`, params, (err, rows) => {
    if (err) return next(err);
    const totalHours = rows.reduce((sum, row) => sum + Number(row.working_hours || 0), 0);
    res.json({
      start_date,
      end_date,
      attendance: rows,
      summary: {
        total_records: rows.length,
        total_hours: Number(totalHours.toFixed(2)),
        late_count: rows.filter((row) => row.status === 'late').length,
        present_count: rows.filter((row) => row.status === 'present').length
      }
    });
  });
});

router.get('/report/monthly', (req, res, next) => {
  const month = req.query.month || String(new Date().getMonth() + 1);
  const year = req.query.year || String(new Date().getFullYear());
  const query = `
    SELECT a.*, e.first_name, e.last_name, e.email, e.department
    FROM attendance a
    JOIN employees e ON a.employee_id = e.id
    WHERE MONTH(a.punch_in_time) = ? AND YEAR(a.punch_in_time) = ?
    ORDER BY a.punch_in_time
  `;

  db.query(query, [month, year], (err, rows) => {
    if (err) return next(err);
    const employee_summary = Object.values(rows.reduce((acc, row) => {
      const current = acc[row.employee_id] || {
        employee_id: row.employee_id,
        name: `${row.first_name} ${row.last_name}`,
        email: row.email,
        total_hours: 0,
        late_days: 0,
        days_present: 0
      };
      current.total_hours += Number(row.working_hours || 0);
      current.days_present += 1;
      if (row.status === 'late') current.late_days += 1;
      acc[row.employee_id] = current;
      return acc;
    }, {})).map((row) => ({ ...row, total_hours: Number(row.total_hours.toFixed(2)) }));

    res.json({ month, year, attendance: rows, employee_summary });
  });
});

router.get('/search', (req, res, next) => {
  const { query, params } = buildAttendanceQuery(req.query);
  db.query(`${query} ORDER BY a.punch_in_time DESC`, params, (err, rows) => {
    if (err) return next(err);
    res.json({ attendance: rows });
  });
});

router.get('/export/csv', (req, res, next) => {
  const { query, params } = buildAttendanceQuery(req.query);
  db.query(`${query} ORDER BY a.punch_in_time DESC`, params, (err, rows) => {
    if (err) return next(err);
    res.setHeader('Content-Type', 'text/csv');
    res.setHeader('Content-Disposition', 'attachment; filename="attendance-report.csv"');
    res.send(attendanceToCsv(rows));
  });
});

router.get('/export/pdf', (req, res, next) => {
  const { query, params } = buildAttendanceQuery(req.query);
  db.query(`${query} ORDER BY a.punch_in_time DESC`, params, (err, rows) => {
    if (err) return next(err);
    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader('Content-Disposition', 'attachment; filename="attendance-report.pdf"');
    res.send(attendanceToPdf(rows));
  });
});

module.exports = router;
