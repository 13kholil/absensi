const { Pool } = require('pg');
const config = require('../config');
const bcrypt = require('bcryptjs');

const pool = new Pool(config.db);

class Employee {
  static async findByNip(nip) {
    const query = 'SELECT * FROM employees WHERE nip = $1';
    const values = [nip];
    const { rows } = await pool.query(query, values);
    return rows[0];
  }

  static async findByEmail(email) {
    const query = 'SELECT * FROM employees WHERE email = $1';
    const values = [email];
    const { rows } = await pool.query(query, values);
    return rows[0];
  }

  static async create(employeeData) {
    const { nip, name, email, password, face_hash, profile_picture_url, is_admin } = employeeData;
    const password_hash = await bcrypt.hash(password, 10);

    const query = `
      INSERT INTO employees (nip, name, email, password_hash, face_hash, profile_picture_url, is_admin)
      VALUES ($1, $2, $3, $4, $5, $6, $7)
      RETURNING *;
    `;
    const values = [nip, name, email, password_hash, face_hash, profile_picture_url, is_admin];
    const { rows } = await pool.query(query, values);
    return rows[0];
  }

  static async updateFaceHash(nip, face_hash) {
    const query = `
      UPDATE employees
      SET face_hash = $1, updated_at = CURRENT_TIMESTAMP
      WHERE nip = $2
      RETURNING *;
    `;
    const values = [face_hash, nip];
    const { rows } = await pool.query(query, values);
    return rows[0];
  }

  static async verifyPassword(nip, password) {
    const employee = await this.findByNip(nip);
    if (!employee) return false;

    return await bcrypt.compare(password, employee.password_hash);
  }
}

module.exports = Employee;
