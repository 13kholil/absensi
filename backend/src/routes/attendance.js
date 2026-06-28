const express = require('express');
const router = express.Router();
const Attendance = require('../models/attendance');

// Sync attendance record
router.post('/', async (req, res) => {
  try {
    const attendanceRecord = await Attendance.create(req.body);
    res.json(attendanceRecord);
  } catch (error) {
    console.error('Error syncing attendance record:', error);
    res.status(500).json({ error: 'Terjadi kesalahan pada server' });
  }
});

module.exports = router;
