const express = require('express');
const cors = require('cors');
const path = require('path');
require('dotenv').config();

const db = require('./src/models/db');
const { authenticateToken, authorizeRole } = require('./src/middleware/auth');
const errorHandler = require('./src/middleware/errorHandler');
const logger = require('./src/middleware/logger');
const authRoutes = require('./src/routes/auth');
const attendanceRoutes = require('./src/routes/attendance');
const adminRoutes = require('./src/routes/admin');

const app = express();
const PORT = process.env.PORT || 5000;

app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(logger);
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

app.use('/api/auth', authRoutes);
app.use('/api/attendance', authenticateToken, attendanceRoutes);
app.use('/api/admin', authenticateToken, authorizeRole('admin'), adminRoutes);

app.get('/health', (req, res) => {
  db.ping((err) => {
    res.status(err ? 503 : 200).json({
      status: err ? 'DB_DOWN' : 'OK',
      timestamp: new Date().toISOString()
    });
  });
});

app.use((req, res) => {
  res.status(404).json({ message: 'Route not found' });
});

app.use(errorHandler);

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});

module.exports = app;
