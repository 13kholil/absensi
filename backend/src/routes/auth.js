const express = require('express');
const router = express.Router();
const jwt = require('jsonwebtoken');
const config = require('../config');
const Employee = require('../models/employee');
const nodemailer = require('nodemailer');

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
        email: employee.email,
        face_hash: employee.face_hash,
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

  try {
    // TODO: Implement logic to find employee by email
    const employee = await Employee.findByEmail(email);
    if (!employee) {
      return res.status(404).json({ error: 'Email tidak ditemukan' });
    }

    // Generate reset token
    const resetToken = jwt.sign(
      { id: employee.id, email: employee.email },
      config.jwtSecret,
      { expiresIn: '1h' }
    );

    // TODO: Save resetToken to database (optional)

    // Send email with reset link
    const resetLink = `http://localhost:3001/reset-password?token=${resetToken}`;
    await sendResetEmail(employee.email, resetLink);

    res.json({ message: 'Link reset sandi telah dikirim ke email Anda' });
  } catch (error) {
    console.error('Reset password error:', error);
    res.status(500).json({ error: 'Terjadi kesalahan pada server' });
  }
});

// Helper function to send reset email
async function sendResetEmail(email, resetLink) {
  const transporter = nodemailer.createTransport({
    service: 'gmail',
    auth: {
      user: process.env.EMAIL_USER,
      pass: process.env.EMAIL_PASSWORD,
    },
  });

  const mailOptions = {
    from: process.env.EMAIL_USER,
    to: email,
    subject: 'Reset Sandi Aplikasi Absensi Kantor',
    text: `Gunakan link berikut untuk mereset sandi Anda: ${resetLink}`,
  };

  await transporter.sendMail(mailOptions);
}

module.exports = router;