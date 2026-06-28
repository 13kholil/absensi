const { Pool } = require('pg');
const config = require('../config');

const pool = new Pool(config.db);

class Attendance {
  static async create(attendanceData) {
    const { employee_nip, timestamp, status, photo_hash, gps_lat, gps_lng, verification_status } = attendanceData;

    const query = `
      INSERT INTO attendance_records (employee_id, timestamp, status, photo_hash, gps_lat, gps_lng, verification_status)
      VALUES (
        (SELECT id FROM employees WHERE nip = $1),
        $2, $3, $4, $5, $6, $7
      )
      RETURNING *;
    `;
    const values = [employee_nip, timestamp, status, photo_hash, gps_lat, gps_lng, verification_status];
    const { rows } = await pool.query(query, values);
    return rows[0];
  }
}

module.exports = Attendance;
