const express = require('express');
const router = express.Router();
const WorkingHours = require('../models/working_hours');

// Get working hours for a specific day
router.get('/working-hours/:dayOfWeek', async (req, res) => {
  try {
    const { dayOfWeek } = req.params;
    const workingHours = await WorkingHours.getByDayOfWeek(dayOfWeek);
    res.json(workingHours);
  } catch (error) {
    console.error('Error fetching working hours:', error);
    res.status(500).json({ error: 'Terjadi kesalahan pada server' });
  }
});

// Update or create working hours
router.post('/working-hours', async (req, res) => {
  try {
    const { day_of_week, check_in_start, check_in_end, check_out_start, check_out_end } = req.body;
    const workingHours = await WorkingHours.updateOrCreate(
      day_of_week, check_in_start, check_in_end, check_out_start, check_out_end
    );
    res.json(workingHours);
  } catch (error) {
    console.error('Error updating working hours:', error);
    res.status(500).json({ error: 'Terjadi kesalahan pada server' });
  }
});

module.exports = router;
