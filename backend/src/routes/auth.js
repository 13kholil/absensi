const express = require('express');
const router = express.Router();
const jwt = require('jsonwebtoken');
const config = require('../config');
const Employee = require('../models/employee');

// Login endpoint
router.post('/login', async (req, res) => {
  const { nip, password } = req.body;

  try {
    const employee = await Employee.findByNip(nip);
    if (!employee) {
      return res.status(401).json({ error: 'NIP atau sandi salah' });
    }

    const isPasswordValid = await Employee.verifyPassword(nip, password);
    if (!isPasswordValid) {
      return res.status(401).json({ error: 'NIP atau sandi salah' });
    }

    // Generate JWT token
    const token = jwt.sign(
      { id: employee.id, nip: employee.nip, is_admin: employee.is_admin },
      config.jwtSecret,
      { expiresIn: '1d' }
    );

    res.json({
      message: 'Login berhasil',
      token,
      employee: {
        id: employee.id,
        nip: employee.nip,
        name: employee.name,
        is_admin: employee.is_admin,
      },
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ error: 'Terjadi kesalahan pada server' });
  }
});

// Reset password endpoint
router.post('/reset-password', async (req, res) => {
  const { email } = req.body;
  // TODO: Implement reset password logic
  res.json({ message: 'Reset password endpoint' });
});

module.exports = router;