const { Pool } = require('pg');
const config = require('../config');

const pool = new Pool(config.db);

class WorkingHours {
  static async getByDayOfWeek(dayOfWeek) {
    const query = 'SELECT * FROM working_hours WHERE day_of_week = $1';
    const values = [dayOfWeek];
    const { rows } = await pool.query(query, values);
    return rows[0];
  }

  static async updateOrCreate(dayOfWeek, checkInStart, checkInEnd, checkOutStart, checkOutEnd) {
    const query = `
      INSERT INTO working_hours (day_of_week, check_in_start, check_in_end, check_out_start, check_out_end)
      VALUES ($1, $2, $3, $4, $5)
      ON CONFLICT (day_of_week)
      DO UPDATE SET
        check_in_start = EXCLUDED.check_in_start,
        check_in_end = EXCLUDED.check_in_end,
        check_out_start = EXCLUDED.check_out_start,
        check_out_end = EXCLUDED.check_out_end,
        updated_at = CURRENT_TIMESTAMP
      RETURNING *;
    `;
    const values = [dayOfWeek, checkInStart, checkInEnd, checkOutStart, checkOutEnd];
    const { rows } = await pool.query(query, values);
    return rows[0];
  }
}

module.exports = WorkingHours;
