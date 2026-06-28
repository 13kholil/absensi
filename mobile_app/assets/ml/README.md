# Model AI untuk Aplikasi Absensi Kantor

Direktori ini berisi model AI yang digunakan untuk verifikasi wajah dan klasifikasi pakaian di aplikasi absensi kantor.

## File yang Diperlukan

1. **facenet.tflite**
   - Model FaceNet untuk pengenalan wajah.
   - Format: TensorFlow Lite (.tflite).
   - Input: Gambar wajah 160x160 piksel (RGB).
   - Output: Embedding wajah 128-dimensi.
   - Unduh model dari sumber terpercaya (misal: [FaceNet TFLite](https://github.com/sayakpaul/FaceNet_TFLite)).

2. **uniform_model.tflite**
   - Model klasifikasi pakaian untuk mendeteksi jenis seragam.
   - Format: TensorFlow Lite (.tflite).
   - Input: Gambar 224x224 piksel (RGB).
   - Output: Probabilitas untuk 5 kelas (kakhy, putih-hitam, batik, korpri, olahraga).
   - Latih model menggunakan dataset foto seragam kantor dan ekspor ke format TFLite.

## Cara Menambahkan Model

1. Tempatkan file model (.tflite) di direktori ini.
2. Pastikan nama file sesuai dengan yang digunakan di kode:
   - `facenet.tflite` untuk pengenalan wajah.
   - `uniform_model.tflite` untuk klasifikasi pakaian.
3. Perbarui `pubspec.yaml` untuk menyertakan file model:
   ```yaml
   flutter:
     assets:
       - assets/ml/facenet.tflite
       - assets/ml/uniform_model.tflite
   ```
4. Jalankan `flutter pub get` untuk memperbarui dependensi.

## Catatan

- Pastikan model yang digunakan ringan dan dioptimalkan untuk perangkat mobile.
- Uji model di perangkat nyata untuk memastikan performa dan akurasi yang memadai.
