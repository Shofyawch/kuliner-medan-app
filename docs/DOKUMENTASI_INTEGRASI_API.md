# 📖 Dokumentasi Integrasi REST API — Kuliner Khas Medan (Kelompok Kuliner)

Dokumentasi ini ditujukan untuk **Kelompok Penginapan (Singgah Medan)** agar dapat mengintegrasikan data restoran kuliner khas Medan, mencari kuliner/tempat makan terdekat dari lokasi hotel, serta menampilkan detail restoran dan daftar menu langsung di aplikasi web penginapan Anda.

---

## 🔑 Kredensial & Konfigurasi API

REST API kami dibangun menggunakan **CodeIgniter 4 (PHP)** dengan database **PostgreSQL** dan telah mendukung geolokasi GPS serta autentikasi API Key.

* **Base URL API:** `https://<URL_HOST_ANDA>/api/v1`  
  *(Ganti `<URL_HOST_ANDA>` dengan URL tunnel Ngrok atau Pinggy yang sedang aktif dari server Kuliner)*
* **Format Response:** JSON (Standard RESTful)
* **Header Wajib:**
  ```http
  X-API-KEY: ISI_API_KEY_DARI_TIM_KAMI
  Accept: application/json
  ```
* **CORS:** Diaktifkan (`Access-Control-Allow-Origin: *`), dapat dipanggil langsung dari JavaScript browser (Fetch / Axios) maupun backend server PHP (cURL / file_get_contents).
* **Kunci Penghubung Antar Kelompok:**
  1. **Koordinat GPS** (`lat` dan `lng` / `latitude` dan `longitude`): Untuk mencari restoran kuliner terdekat dari hotel Anda secara presisi (otomatis dihitung jarak garis lurus `jarak_km`).
  2. **`kecamatan`** (contoh: `"Medan Barat"`, `"Medan Petisah"`, `"Medan Kota"`, dll.): Untuk sinkronisasi dan filter wilayah.

---

## 🍽️ 1. Mencari Kuliner Terdekat dari Hotel (FITUR UTAMA)

Endpoint ini dirancang khusus agar web penginapan Anda dapat menampilkan rekomendasi **"Tempat Makan / Kuliner Terdekat di Sekitar Hotel Ini"** cukup dengan mengirimkan titik koordinat GPS (`latitude` & `longitude`) dari hotel Anda.

* **Method:** `GET`
* **URL:** `https://<URL_HOST_ANDA>/api/v1/restoran/terdekat`
* **Query Parameters:**
  * `lat` *(wajib)*: Latitude GPS hotel (angka antara -90 s/d 90, contoh: `3.592594`)
  * `lng` *(wajib)*: Longitude GPS hotel (angka antara -180 s/d 180, contoh: `98.676002`)
  * `radius` *(opsional)*: Jarak radius maksimal dalam kilometer (default: `2`, maks: `20`, disarankan: `3`)
  * `limit` *(opsional)*: Jumlah maksimal tempat kuliner yang ingin ditampilkan (default: `10`, disarankan: `3` sampai `5`)

### Contoh URL Panggilan:
```http
GET https://<URL_HOST_ANDA>/api/v1/restoran/terdekat?lat=3.592594&lng=98.676002&radius=3&limit=5
```

### Contoh Response JSON:
```json
{
  "status": "success",
  "data": [
    {
      "id": 1,
      "nama": "Soto Kesawan Enak",
      "slug": "soto-kesawan-enak",
      "alamat": "Jl. Ahmad Yani No. 116, Kesawan",
      "kecamatan": "Medan Barat",
      "lokasi": {
        "lat": 3.593120,
        "lng": 98.675430
      },
      "kategori": "Soto",
      "jenis_masakan": "Tradisional Medan",
      "harga": {
        "min": 25000,
        "max": 40000,
        "catatan": "estimasi"
      },
      "rating": 4.8,
      "jumlah_ulasan": 342,
      "rating_web": 4.9,
      "jumlah_ulasan_web": 12,
      "versi": 1,
      "jarak_km": 0.18,
      "info_halal": "Halal",
      "foto": "https://<URL_HOST_ANDA>/img/restoran/soto-kesawan.jpg"
    }
  ],
  "meta": {
    "pusat": {
      "lat": 3.592594,
      "lng": 98.676002
    },
    "radius_km": 3,
    "jumlah": 1,
    "catatan": "Jarak garis lurus, bukan jarak tempuh."
  }
}
```
> **Catatan rating:** `rating` & `jumlah_ulasan` adalah data statis rating Google, sedangkan **`rating_web` & `jumlah_ulasan_web`** dihitung real-time dari ulasan pengguna di web/aplikasi.

---

## 📋 2. Mengambil Daftar Semua Restoran & Filter (READ)

### A. Ambil Semua Restoran (dengan Pagination & Pencarian)
* **Method:** `GET`
* **URL:** `https://<URL_HOST_ANDA>/api/v1/restoran`
* **Query Parameter Opsional:**
  * `page` (default: 1)
  * `per_page` (default: 20, maks: 50)
  * `q` (kata kunci pencarian nama restoran, misal: `soto`)
  * `kategori` (filter nama kategori, misal: `Bihun Bebek`, `Lontong Medan`, `Durian`, dll.)

### B. Ambil Daftar Kategori Kuliner Khas
* **Method:** `GET`
* **URL:** `https://<URL_HOST_ANDA>/api/v1/kategori`
* **Contoh Response JSON:**
```json
{
  "status": "success",
  "data": [
    { "nama": "Soto Medan", "jumlah": 18 },
    { "nama": "Bihun Bebek", "jumlah": 14 },
    { "nama": "Lontong Medan", "jumlah": 12 },
    { "nama": "Durian & Olahan", "jumlah": 9 }
  ]
}
```

### C. Ambil Detail Restoran Tertentu & Daftar Menu Lengkap
* **Method:** `GET`
* **URL:** `https://<URL_HOST_ANDA>/api/v1/restoran/{slug}` *(gunakan `slug` dari hasil `/restoran` atau `/restoran/terdekat`)*
* **Contoh:**
  `https://<URL_HOST_ANDA>/api/v1/restoran/soto-kesawan-enak`
* **Response JSON:** Berisi informasi alamat lengkap, nomor telepon, link Google Maps, deskripsi, `rating_web`, `jumlah_ulasan_web`, serta seluruh daftar menu makanan dan minuman beserta harganya.

---

## 💬 3. Membaca Ulasan Pengunjung Restoran

Untuk menampilkan ulasan pengunjung pada restoran kuliner tertentu di situs web penginapan Anda (data selalu real-time dari database, tidak di-cache di sisi API):

* **Method:** `GET`
* **URL:** `https://<URL_HOST_ANDA>/api/v1/restoran/{id}/ulasan`
* **Query Parameter Opsional:** `page` (default: `1`), `per_page` (default: `20`, maks: `50`)
* **Contoh Response JSON:**
```json
{
  "status": "success",
  "data": [
    {
      "id": 10,
      "restoran_id": 1,
      "restoran": "Soto Kesawan Enak",
      "pengguna": "Rizky Pratama",
      "rating": 5,
      "komentar": "Rasanya otentik khas Medan dan sangat dekat dengan hotel tempat menginap!",
      "versi": 1,
      "dibuat": "2026-11-24 14:10:00",
      "diubah": "2026-11-24 14:10:00"
    }
  ],
  "meta": {
    "page": 1,
    "per_page": 20,
    "total": 1,
    "total_pages": 1,
    "rata_rata_rating": 5
  }
}
```
> **Penting untuk sinkronisasi:** Gunakan key **`pengguna`** dan **`dibuat`** (bukan `penulis` / `created_at`), dan pastikan aplikasi penginapan memanggil ulang endpoint ini saat halaman dibuka/di-refresh agar ulasan baru langsung tampil.

### Contoh Mengambil Ulasan Restoran (PHP & JavaScript):
```php
<?php
// $restoranId diambil dari field "id" pada response /restoran atau /restoran/terdekat
$restoranId = 1;
$urlUlasan  = "https://<URL_HOST_ANDA>/api/v1/restoran/{$restoranId}/ulasan?per_page=20";

$opts = [
    'http' => [
        'method'  => 'GET',
        'header'  => "ngrok-skip-browser-warning: 1\r\nAccept: application/json\r\n",
        'timeout' => 8,
    ],
    'ssl' => ['verify_peer' => false, 'verify_peer_name' => false],
];
$res = @file_get_contents($urlUlasan, false, stream_context_create($opts));
$ulasan = $res ? (json_decode($res, true)['data'] ?? []) : [];
// Field tiap item: $u['pengguna'], $u['rating'], $u['komentar'], $u['dibuat']
```

```javascript
async function getUlasanRestoran(restoranId) {
  const res = await fetch(`${BASE_KULINER_URL}/restoran/${restoranId}/ulasan?per_page=20`, {
    headers: { 'ngrok-skip-browser-warning': '1', 'Accept': 'application/json' }
  });
  const json = await res.json();
  return json.status === 'success' ? json.data : [];
}
```

---

## 💻 Contoh Implementasi Pemanggilan Kode

### Contoh Menggunakan PHP (CodeIgniter 4 / Native cURL):
*Cocok dipasang di Controller Penginapan Anda untuk menampilkan rekomendasi kuliner di bawah detail hotel:*

```php
<?php
// Contoh memanggil kuliner terdekat dari hotel (di Controller Penginapan Anda)
$hotelLat = 3.592594;
$hotelLng = 98.676002;

$apiUrl = 'https://<URL_HOST_ANDA>/api/v1/restoran/terdekat?' . http_build_query([
    'lat'    => $hotelLat,
    'lng'    => $hotelLng,
    'radius' => 3, // radius 3 km
    'limit'  => 4, // tampilkan 4 rekomendasi
]);

$options = [
    'http' => [
        'method' => 'GET',
        'header' => "X-API-KEY: ISI_API_KEY_DARI_TIM_KAMI\r\n" .
                    "ngrok-skip-browser-warning: 1\r\n" .
                    "Accept: application/json\r\n",
        'timeout' => 8,
    ],
    'ssl' => [
        'verify_peer' => false,
        'verify_peer_name' => false,
    ],
];

$context = stream_context_create($options);
$response = @file_get_contents($apiUrl, false, $context);

if ($response !== false) {
    $result = json_decode($response, true);
    if (($result['status'] ?? '') === 'success') {
        $kulinerTerdekat = $result['data'];
        // Tampilkan daftar kuliner terdekat di view hotel Anda!
        print_r($kulinerTerdekat);
    }
}
```

### Contoh Menggunakan JavaScript (Fetch):
*Cocok jika ingin dipanggil secara langsung di frontend browser:*

```javascript
const BASE_KULINER_URL = 'https://<URL_HOST_ANDA>/api/v1';
const API_KEY = 'ISI_API_KEY_DARI_TIM_KAMI';

// Mengambil kuliner terdekat dari titik GPS hotel
async function getKulinerTerdekat(lat, lng) {
  try {
    const res = await fetch(`${BASE_KULINER_URL}/restoran/terdekat?lat=${lat}&lng=${lng}&radius=3&limit=4`, {
      method: 'GET',
      headers: {
        'X-API-KEY': API_KEY,
        'ngrok-skip-browser-warning': '1',
        'Accept': 'application/json'
      }
    });
    const result = await res.json();
    if (result.status === 'success') {
      console.log('Rekomendasi Kuliner Terdekat:', result.data);
      return result.data;
    }
  } catch (error) {
    console.error('Gagal mengambil data kuliner:', error);
  }
}
```

---

## 📞 Kontak Integrasi
Jika ada kendala koneksi API, kebutuhan format data tambahan, atau pertanyaan integrasi, silakan hubungi tim **Kuliner Khas Medan**.

