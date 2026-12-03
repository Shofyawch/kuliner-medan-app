/// Alamat API backend CodeIgniter (tanpa garis miring di akhir).
///
/// Pilih sesuai cara kamu menjalankan aplikasi:
/// - Emulator Android + `php spark serve --port 8081`:
///     http://10.0.2.2:8081/api/v1
/// - HP asli (satu Wi-Fi dengan laptop): http://IP-LAPTOP:8081/api/v1
///     (cek IP dengan `ipconfig` di PowerShell, mis. 192.168.1.5;
///     server harus dijalankan dengan `php spark serve --host 0.0.0.0 --port 8081`)
/// - Lewat ngrok: https://xxxx.ngrok-free.dev/api/v1
/// - Flutter Web / Windows desktop: http://127.0.0.1:8081/api/v1
const String apiBaseUrl = 'https://irk-charting-shrank.ngrok-free.dev/api/v1';
