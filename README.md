# Basic E-Commerce API - Backend Golang

API Backend sederhana untuk aplikasi e-commerce yang mendukung autentikasi JWT, manajemen produk, dan integrasi pembayaran Midtrans.

## Fitur Utama

1. **Autentikasi**: Register & Login dengan enkripsi bcrypt dan validasi password kuat (Minimal 6 karakter, mengandung Huruf Besar, Angka, dan Simbol).
2. **Dynamic Catalog**: Menampilkan produk berdasarkan kategori yang diambil langsung dari database melalui REST API.
3. **Smart Shopping Cart**:

- Menambah/mengurangi kuantitas produk.
- Fitur Checkbox untuk memilih produk tertentu yang ingin di-checkout.
- Perhitungan total harga otomatis secara real-time.

4. **Midtrans Payment Integration**:

- Checkout menggunakan sSnap Service.
- Mendukung berbagai metode pembayaran (VA, E-Wallet, Kartu Kredit).

5. **Order History & Detail**:

- Menampilkan riwayat transaksi user.
- Fitur "Bayar Lagi" untuk transaksi yang masih berstatus _pending_.
- Detail produk yang dibeli di setiap transaksi menggunakan Modal Bottom Sheet.

6. **Real-time Status Update**: Menggunakan Webhook/Notification handler untuk memperbarui status pembayaran di database secara otomatis setelah user membayar.

## Prasyarat

- Go 1.20+
- PostgreSQL/MySQL
- Akun Midtrans Sandbox
- Ngrok (untuk testing webhook secara lokal)

## 🛠️ Arsitektur Teknologi

### Frontend (Flutter)

- **State Management**: `Provider` untuk manajemen global state (Auth, Cart, Product).
- **Navigation**: Navigator 1.0 & Named Routes.
- **API Client**: `http` package untuk komunikasi asinkron dengan backend.
- **Storage**: `shared_preferences` untuk persistensi session token.

### Backend (Golang)

- **Framework**: `Gin Gonic` (High performance HTTP web framework).
- **ORM**: `GORM` dengan fitur _Preloading_ untuk relasi tabel yang kompleks.
- **Payment SDK**: `Midtrans Go SDK`.
- **Tunneling**: `Ngrok` untuk pengujian integrasi webhook secara lokal.

## Cara Instalasi GOLANG

1. Clone repository ini.
2.  Masuk ke direktori backend:
    ```bash
    cd [direktory]
    ```
3.  Install semua dependensi Go:
    ```bash
    go mod tidy
    ```
4. Buat file `.env` di root folder dan sesuaikan isinya:
   ```env
   DB_HOST=localhost
   DB_USER=postgres
   DB_PASSWORD=yourpassword
   DB_NAME=basic_api
   DB_PORT=5432
   JWT_SECRET=RahasiaBanget123!
   MIDTRANS_SERVER_KEY=Mid-server-xxxx
   MIDTRANS_CLIENT_KEY=Mid-client-xxxx
   ```
5.  Jalankan aplikasi:
    ```bash
    go run cmd/main.go
    ```
    *Server akan berjalan di `http://localhost:8080`*

5.  **Penting (Webhook):** Jalankan Ngrok agar Midtrans bisa mengirim notifikasi ke laptop Anda:
    ```bash
    ngrok http 8080
    ```
    Salin URL `https` yang diberikan oleh Ngrok (misal: `https://abcd-123.ngrok-free.dev`) ke Dashboard Midtrans Anda.

---

## Cara Instalasi FE
1.  Masuk ke direktori frontend:
    ```bash
    cd [direktory]
    ```
2.  Install dependensi Flutter:
    ```bash
    flutter pub get
    ```
3.  Jalankan aplikasi:
    ```bash
    # Jika menggunakan Emulator Android/iOS
    flutter run
    ```

---

### 4. Cara Pengujian Pembayaran (Sandbox)
1.  Buka aplikasi dan lakukan **Checkout**.
2.  Setelah muncul halaman Midtrans, pilih **Bank Transfer** > **BNI** (atau bank lain).
3.  Salin **Nomor VA** (Virtual Account).
4.  Buka [Midtrans Simulator](https://simulator.sandbox.midtrans.com/va/index).
5.  Masukkan Nomor VA dan klik **Bayar**.
6.  Cek halaman **Riwayat Pesanan** di aplikasi, status akan otomatis berubah menjadi **SUCCESS/SETTLEMENT**.

