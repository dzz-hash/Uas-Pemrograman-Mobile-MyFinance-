# My Finance - Personal Finance Management App 📱

My Finance adalah aplikasi manajemen keuangan pribadi berbasis mobile yang dibangun menggunakan **Flutter** dan **Supabase**. Aplikasi ini dirancang untuk membantu pengguna melacak pemasukan, pengeluaran, dan tabungan secara real-time dengan antarmuka yang modern dan interaktif.

## 🚀 Fitur Utama
- **Autentikasi Aman:** Registrasi dan login menggunakan Supabase Auth dengan enkripsi JWT.
- **Real-time Dashboard:** Visualisasi saldo utama dan tabungan yang terupdate otomatis menggunakan StreamBuilder.
- **Grafik Analitik:** Bar Chart interaktif untuk membandingkan arus kas masuk dan keluar menggunakan library `fl_chart`.
- **Manajemen Profil:** Unggah foto profil ke Cloud Storage dan fitur ganti kata sandi.
- **Multi-device Sync:** Data tersimpan di database Cloud (PostgreSQL), memungkinkan akses dari perangkat mana pun.
- **UI Modern:** Desain menggunakan estetika *Glassmorphism* dan *Animated Slider*.

## 🛠️ Tech Stack
- **Frontend:** [Flutter] (Dart)
- **Backend-as-a-Service:** [Supabase]
- **Database:** PostgreSQL (with Row Level Security)
- **State Management:** Reactive Streams
- **API:** RESTful API with JSON Web Token (JWT)

## 🏗️ Arsitektur Teknologi
Aplikasi ini menggunakan arsitektur **Client-Server** dengan fokus pada keamanan data:
1. **Communication:** Setiap request dari Flutter ke Supabase menggunakan HTTP request yang diamankan dengan API Key dan JWT.
2. **Security:** Menerapkan **Row Level Security (RLS)** di sisi database untuk memastikan pengguna hanya dapat mengakses data miliknya sendiri.
3. **Storage:** Menggunakan Supabase Storage untuk penyimpanan aset gambar secara dinamis.

## 📸 Tampilan Aplikasi
| Login & Register |
![alt text](assets/screenshots/Login.png)
![alt text](assets/screenshots/Regist.png)


| Dashboard |
![alt text](assets/screenshots/Dashboard.png)


| Transaksi |
![alt text](assets/screenshots/Transaksi.png)

| Tambah Transaksi |
![alt text](<assets/screenshots/Tambah Transaksi.png>)

| Laporan |
![alt text](assets/screenshots/Laporan.png)

| Kategori |
![alt text](assets/screenshots/Kategori.png)

| Notifikasi |
![alt text](assets/screenshots/Notif.png)

## Video Demo
https://drive.google.com/drive/folders/1voy1kp88nlGwrP7sRahPwrrRWP8npAc1?usp=sharing
