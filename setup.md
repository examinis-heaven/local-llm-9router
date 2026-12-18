# Panduan Instalasi & Pemakaian 100% Offline (Tanpa Download)

Panduan ini menjelaskan cara memindahkan dan menjalankan project **local-llm-9router** di PC Windows lain secara **100% offline** (via flashdisk, HDD eksternal, atau jaringan lokal LAN) tanpa mengunduh file apa pun.

---

## 1. Menyiapkan Paket Offline di PC Sumber
1. Buka folder `release/`.
2. Jalankan **`build-release.bat`** (atau `.\build-release.ps1`).
3. Skrip akan menyalin seluruh komponen yang dibutuhkan ke folder **`release/ai-local-portable/`**:
   - `bin/` (`llama-server.exe` + DLL Vulkan)
   - `models/` (semua file `.gguf` yang sudah terverifikasi)
   - `magnitude/` (`magnitude.exe` + runtime `.magnitude/`)
   - `models.ini`, `start-api.bat`, `start-api.ps1`, `start-magnitude.bat`, `start-magnitude.ps1`, `magnitude-cli.bat`, `setup.md`, `README.md`, `LICENSE`
4. Salin folder **`release/ai-local-portable/`** ke flashdisk / PC tujuan (misalnya letakkan di `D:\ai-local` atau `C:\project\ai-local`).

> **Catatan:** Anda juga bisa langsung menyalin seluruh folder `ai-local` saat ini secara langsung tanpa lewat `build-release.bat` — hasilnya sama.

---

## 2. Persyaratan di PC Tujuan
- **OS**: Windows 10 / 11 (64-bit)
- **RAM**: minimal 8 GB (disarankan 16 GB+)
- **GPU**: NVIDIA / AMD / Intel dengan driver Vulkan terbaru (opsional, tapi sangat disarankan untuk kecepatan tinggi; tanpa GPU tetap bisa jalan di CPU)
- **PowerShell**: bawaan Windows (tidak perlu install Python, Node.js, atau internet)

---

## 3. Menjalankan di PC Tujuan (100% Offline)

Anda punya **2 pilihan server** (jalankan salah satu sesuai kebutuhan):

### Opsi A — Menggunakan Magnitude Portable *(Direkomendasikan untuk Context Besar / 256K)*
1. Klik dua kali **`start-magnitude.bat`**.
2. Skrip otomatis mengatur folder portable (`USERPROFILE` & `HOME` lokal), izin folder privat `.magnitude`, dan path folder `models\`.
3. Server siap jika muncul status ready:
   - **Web UI**: `http://127.0.0.1:10100`
   - **OpenAI-Compatible API**: `http://127.0.0.1:10100/inference/v1`
   - **API Key**: tidak perlu (isi bebas seperti `local-key` jika client meminta)
4. Daftar perintah CLI portable bisa dijalankan lewat **`magnitude-cli.bat`**, misalnya:
   ```bat
   magnitude-cli.bat status
   magnitude-cli.bat models list
   ```

> **Catatan PC Berbeda GPU:** Jika GPU di PC tujuan berbeda dengan PC asal, saat pertama kali me-load model, Magnitude akan otomatis mengompilasi ulang kernel GPU secara **lokal & offline** (butuh beberapa menit sekali saja, lalu disimpan di cache).

### Opsi B — Menggunakan `llama-server` (`llama.cpp` Vulkan)
1. Klik dua kali **`start-api.bat`**.
2. Server langsung aktif menggunakan preset **`models.ini`** (auto-swap 1 model di VRAM, context 32K–128K per model):
   - **OpenAI-Compatible API**: `http://127.0.0.1:8080/v1`
   - **API Key**: tidak perlu (isi bebas seperti `local-key` jika client meminta)
3. Cek daftar model aktif di browser/curl: `http://127.0.0.1:8080/v1/models`.

---

## 4. Menghubungkan ke 9Router / Hermes (Offline)
Di **9Router** (`http://localhost:20128`) → **Providers → Custom Providers → Add Custom Provider**:
- **Type**: `openai-compatible`
- **API Type**: `chat` *(wajib `chat`, jangan `responses`)*
- **Prefix**: `local`
- **Base URL**:
  - Untuk Magnitude: `http://127.0.0.1:10100/inference/v1`
  - Untuk `llama-server`: `http://127.0.0.1:8080/v1`
- **API Key**: `local-key`

Di **Hermes**, arahkan ke 9Router (`http://localhost:20128/v1`) atau langsung ke server lokal di atas.
