const express = require('express');
const fs = require('fs');
const path = require('path');
const db = require('../models/db');

const router = express.Router();

const calculateWorkingHours = (punchInTime, punchOutTime) => {
  if (!punchInTime || !punchOutTime) return 0;
  const diffMs = new Date(punchOutTime) - new Date(punchInTime);
  return Number((diffMs / (1000 * 60 * 60)).toFixed(2));
};

const lateStatus = (punchInTime) => {
  const date = new Date(punchInTime);
  return date.getHours() > 9 || (date.getHours() === 9 && date.getMinutes() > 0) ? 'late' : 'present';
};

router.post('/selfie', (req, res, next) => {
  try {
    const { image_base64, extension } = req.body;
    if (!image_base64) return res.status(400).json({ message: 'Selfie image is required' });

    const safeExtension = ['jpg', 'jpeg', 'png'].includes(extension) ? extension : 'jpg';
    const uploadDir = path.join(__dirname, '..', '..', 'uploads', 'selfies');
    fs.mkdirSync(uploadDir, { recursive: true });

    const fileName = `${req.user.id}-${Date.now()}.${safeExtension}`;
    const filePath = path.join(uploadDir, fileName);
    fs.writeFileSync(filePath, Buffer.from(image_base64, 'base64'));

    const url = `${req.protocol}://${req.get('host')}/uploads/selfies/${fileName}`;
    res.status(201).json({ selfie_url: url });
  } catch (error) {
    next(error);
  }
});

router.post('/punch-in', (req, res, next) => {
  const employeeId = req.user.id;
  const { location, selfie_url } = req.body;

  db.query(
    'SELECT id FROM attendance WHERE employee_id = ? AND DATE(punch_in_time) = CURDATE() AND punch_out_time IS NULL',
    [employeeId],
    (err, results) => {
      if (err) return next(err);
      if (results.length > 0) return res.status(400).json({ message: 'Already punched in today' });

      const punchInTime = new Date();
      db.query(
        'INSERT INTO attendance (employee_id, punch_in_time, location, selfie_url, status) VALUES (?, ?, ?, ?, ?)',
        [employeeId, punchInTime, location || null, selfie_url || null, lateStatus(punchInTime)],
        (insertErr, result) => {
          if (insertErr) return next(insertErr);
          res.status(201).json({
            message: 'Punched in successfully',
            attendanceId: result.insertId,
            punch_in_time: punchInTime
          });
        }
      );
    }
  );
});

router.post('/punch-out', (req, res, next) => {
  const employeeId = req.user.id;
  const { location, selfie_url } = req.body;

  db.query(
    'SELECT * FROM attendance WHERE employee_id = ? AND DATE(punch_in_time) = CURDATE() AND punch_out_time IS NULL ORDER BY punch_in_time DESC LIMIT 1',
    [employeeId],
    (err, results) => {
      if (err) return next(err);
      if (results.length === 0) return res.status(400).json({ message: 'No active punch-in found for today' });

      const record = results[0];
      const punchOutTime = new Date();
      const workingHours = calculateWorkingHours(record.punch_in_time, punchOutTime);
      const status = workingHours < 4 ? 'half_day' : record.status;

      db.query(
        'UPDATE attendance SET punch_out_time = ?, working_hours = ?, location = COALESCE(?, location), selfie_url = COALESCE(?, selfie_url), status = ? WHERE id = ?',
        [punchOutTime, workingHours, location || null, selfie_url || null, status, record.id],
        (updateErr) => {
          if (updateErr) return next(updateErr);
          res.json({ message: 'Punched out successfully', punch_out_time: punchOutTime, working_hours: workingHours, status });
        }
      );
    }
  );
});

router.get('/status', (req, res, next) => {
  db.query(
    'SELECT * FROM attendance WHERE employee_id = ? AND DATE(punch_in_time) = CURDATE() ORDER BY punch_in_time DESC LIMIT 1',
    [req.user.id],
    (err, results) => {
      if (err) return next(err);
      if (results.length === 0) return res.json({ punchedIn: false, punchedOut: false });

      const record = results[0];
      res.json({
        punchedIn: !!record.punch_in_time && !record.punch_out_time,
        punchedOut: !!record.punch_out_time,
        attendance: record
      });
    }
  );
});

router.get('/history', (req, res, next) => {
  const limit = Number.parseInt(req.query.limit || '30', 10);
  const offset = Number.parseInt(req.query.offset || '0', 10);

  db.query(
    'SELECT * FROM attendance WHERE employee_id = ? ORDER BY punch_in_time DESC LIMIT ? OFFSET ?',
    [req.user.id, limit, offset],
    (err, results) => {
      if (err) return next(err);
      res.json({ attendance: results });
    }
  );
});

router.get('/total-hours', (req, res, next) => {
  db.query(
    'SELECT COALESCE(SUM(working_hours), 0) AS total_hours FROM attendance WHERE employee_id = ? AND MONTH(punch_in_time) = MONTH(CURDATE()) AND YEAR(punch_in_time) = YEAR(CURDATE())',
    [req.user.id],
    (err, results) => {
      if (err) return next(err);
      res.json({ total_hours: Number(results[0].total_hours || 0) });
    }
  );
});

module.exports = router;
