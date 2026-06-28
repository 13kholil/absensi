const express = require('express');
const router = express.Router();

// Login endpoint
router.post('/login', (req, res) => {
  const { nip, password } = req.body;
  // TODO: Implement login logic
  res.json({ message: 'Login endpoint' });
});

// Reset password endpoint
router.post('/reset-password', (req, res) => {
  const { email } = req.body;
  // TODO: Implement reset password logic
  res.json({ message: 'Reset password endpoint' });
});

module.exports = router;