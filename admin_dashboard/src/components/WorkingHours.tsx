import React, { useState, useEffect } from 'react';
import axios from 'axios';

interface WorkingHoursData {
  day_of_week: number;
  check_in_start: string;
  check_in_end: string;
  check_out_start: string;
  check_out_end: string;
}

const WorkingHours: React.FC = () => {
  const [workingHours, setWorkingHours] = useState<WorkingHoursData[]>([]);
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const fetchWorkingHours = async () => {
      try {
        // Fetch working hours for all days
        const days = [1, 2, 3, 4, 5]; // Monday to Friday
        const promises = days.map(day => axios.get(`http://localhost:3000/api/settings/working-hours/${day}`));
        const responses = await Promise.all(promises);
        const data = responses.map(response => response.data);
        setWorkingHours(data);
        setLoading(false);
      } catch (err) {
        setError('Gagal mengambil data jam absen');
        setLoading(false);
      }
    };

    fetchWorkingHours();
  }, []);

  const handleInputChange = (index: number, field: string, value: string) => {
    const updatedWorkingHours = [...workingHours];
    updatedWorkingHours[index] = {
      ...updatedWorkingHours[index],
      [field]: value,
    };
    setWorkingHours(updatedWorkingHours);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const promises = workingHours.map(wh =>
        axios.post('http://localhost:3000/api/settings/working-hours', wh)
      );
      await Promise.all(promises);
      alert('Pengaturan jam absen berhasil diperbarui');
    } catch (err) {
      setError('Gagal memperbarui pengaturan jam absen');
    }
  };

  const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat'];

  if (loading) return <div>Memuat...</div>;
  if (error) return <div className="alert alert-danger">{error}</div>;

  return (
    <div className="working-hours">
      <h2>Pengaturan Jam Absen</h2>
      <form onSubmit={handleSubmit}>
        <table className="table table-bordered">
          <thead>
            <tr>
              <th>Hari</th>
              <th>Check-in Mulai</th>
              <th>Check-in Selesai</th>
              <th>Check-out Mulai</th>
              <th>Check-out Selesai</th>
            </tr>
          </thead>
          <tbody>
            {workingHours.map((wh, index) => (
              <tr key={wh.day_of_week}>
                <td>{days[index]}</td>
                <td>
                  <input
                    type="time"
                    className="form-control"
                    value={wh.check_in_start}
                    onChange={(e) => handleInputChange(index, 'check_in_start', e.target.value)}
                    required
                  />
                </td>
                <td>
                  <input
                    type="time"
                    className="form-control"
                    value={wh.check_in_end}
                    onChange={(e) => handleInputChange(index, 'check_in_end', e.target.value)}
                    required
                  />
                </td>
                <td>
                  <input
                    type="time"
                    className="form-control"
                    value={wh.check_out_start}
                    onChange={(e) => handleInputChange(index, 'check_out_start', e.target.value)}
                    required
                  />
                </td>
                <td>
                  <input
                    type="time"
                    className="form-control"
                    value={wh.check_out_end}
                    onChange={(e) => handleInputChange(index, 'check_out_end', e.target.value)}
                    required
                  />
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        <button type="submit" className="btn btn-primary">Simpan Perubahan</button>
      </form>
    </div>
  );
};

export default WorkingHours;
