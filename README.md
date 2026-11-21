Berikut versi raw `README.md` yang sudah menggabungkan konfigurasi project `backend-gas` dengan alur CLI `Asal-GAS` menggunakan pembungkus 4-backtick agar tidak terpotong oleh parser Markdown:

```markdown
# Backend GAS — Asal.My.ID Portfolio

Backend REST API berbasis **Google Apps Script (GAS)** menggunakan **Asal-GAS Headless MVC Framework** dengan Google Sheets sebagai *relational-style datastore* dan Google Docs/Drive untuk otomatisasi pembuatan CV PDF.

> **Catatan Pengguna Windows:** Jalankan perintah CLI menggunakan `gas` (via `gas.cmd` di CMD/PowerShell) atau jalankan `npm link` satu kali agar perintah `gas` tersedia secara global.

---

## Prerequisites

- **Node.js** `v18.0.0` atau lebih baru
- **Akun Google** yang memiliki akses ke Google Drive & project Google Apps Script tujuan
- **Google Apps Script API** aktif di [script.google.com/home/usersettings](https://script.google.com/home/usersettings)

---

## 1. Clone Repository & Install Dependencies

Clone khusus branch `backend-gas` dan install dependency lokal:

```bash
git clone -b backend-gas --single-branch [https://github.com/aqshalzuhdi/portofolio-asalmyid.git](https://github.com/aqshalzuhdi/portofolio-asalmyid.git) backend-gas
cd backend-gas
npm install
```

Untuk menarik pembaruan terbaru dari branch `backend-gas`:

```bash
git switch backend-gas
git pull origin backend-gas
```

---

## 2. Local Development (Zero-Quota Emulator)

Sebelum melakukan deployment ke Google Apps Script, seluruh migrasi, seeder, dan endpoint dapat diuji secara lokal menggunakan emulator Node.js (`local/storage/db.json`) tanpa memakan kuota eksekusi GAS:

1. **Inisialisasi database lokal & jalankan seeder:**
   ```bash
   gas migrate:fresh --seed
   ```

2. **Periksa daftar route yang terdaftar:**
   ```bash
   gas route:list
   ```

3. **Jalankan server pengembangan lokal:**
   ```bash
   npm run dev
   ```

4. **Uji endpoint lokal** (menggunakan parameter `?route=`):
   ```bash
   curl "http://localhost:3000"
   curl "http://localhost:3000?route=users&session=YOUR_LOCAL_SESSION"
   ```

---

## 3. Authenticate & Connect Existing GAS Project

1. **Login ke akun Google melalui `gas` CLI:**
   ```bash
   gas login
   ```

2. **Hubungkan repository lokal ke project Google Apps Script yang sudah ada:**
   ```bash
   gas init --id YOUR_EXISTING_SCRIPT_ID
   ```
   *(Atau salin `.clasp.json.example` menjadi `.clasp.json`, lalu isi `scriptId` dan `deploymentId` project lama.)*

   Pastikan struktur `.clasp.json` menggunakan `"rootDir": "src"` dan memuat urutan `filePushOrder` dengan benar (file `config`, `core`, `middleware`, `Helpers`, dan `Services` wajib berada sebelum `Controllers`, `routes/api.js`, dan `main.js`):

   ```json
   {
     "scriptId": "YOUR_EXISTING_SCRIPT_ID",
     "deploymentId": "YOUR_EXISTING_DEPLOYMENT_ID",
     "rootDir": "src",
     "filePushOrder": [
       "src/config/config.js",
       "src/core/foglobal.js",
       "src/core/hash.js",
       "src/core/database.js",
       "src/core/crud.js",
       "src/core/Database_Migration.js",
       "src/core/Database_Seeder.js",
       "src/core/Controller_Base.js",
       "src/core/Core_Router.js",
       "src/middleware/middleware.js",
       "src/app/Services/CvGeneratorService.js",
       "src/app/Controllers/AuthController.js",
       "src/app/Controllers/UserController.js",
       "src/app/Controllers/JobApplicationController.js",
       "src/routes/api.js",
       "src/main.js"
     ]
   }
   ```

   > **Penting:** Jangan menjalankan `gas init` tanpa flag `--id` atau `clasp create` agar tidak membuat project GAS baru.

---

## 4. Configure Script Properties

Buka Google Apps Script Web Editor:

```bash
gas open
```

Atau buka manual di [script.google.com](https://script.google.com/), pilih project tujuan, lalu masuk ke **Project Settings → Script Properties** dan pastikan seluruh properti berikut sudah terisi:

| Property | Value |
| :--- | :--- |
| `SHEET_ID` | ID Google Spreadsheet database utama |
| `DOC_CV_ID` | ID Google Docs template CV (`{{URL_PORTO}}`) |
| `DRIVE_FOLDER_ID` | ID folder Google Drive tujuan penyimpanan CV PDF |
| `BASE_URL` | URL Web App / Portofolio utama (`https://...`) |

Konfigurasi ini dibaca secara lazy oleh `src/config/config.js` melalui `PropertiesService.getScriptProperties()`.

> **Catatan Setup Baru:** Jika mendeploy ke Spreadsheet baru yang masih kosong, jalankan fungsi `setupWorkspace` satu kali dari toolbar GAS Web Editor (pilih `setupWorkspace` → **Run**) untuk membuat struktur sheet otomatis. Jika menggunakan `SHEET_ID` production yang sudah berisi data, **jangan** menjalankan `setupWorkspace` agar tidak membuat spreadsheet baru.

---

## 5. Push & Deploy to Google Apps Script

1. **Periksa status sinkronisasi file antara `src/` lokal dan remote GAS:**
   ```bash
   gas status
   ```

2. **Sinkronisasi source code ke Google Apps Script:**
   ```bash
   gas push -f
   ```
   *(Gunakan flag `-f` saat sinkronisasi awal untuk membersihkan file lama yang sudah tidak ada di folder `src/`.)*

3. **Publish / Update Web App Deployment:**
   ```bash
   gas deploy "Deploy backend-gas updates"
   ```
   Perintah `gas deploy` otomatis melakukan `push`, membuat versi baru, dan memperbarui deployment berdasarkan `deploymentId` di `.clasp.json` sehingga **URL Web App `/exec` production tetap sama** tanpa perlu edit manual di Web Editor.

---

## 6. Project Structure & Routing

```text
├── gas                         # Unified CLI executable (Unix/macOS/Git Bash)
├── gas.cmd                     # Unified CLI wrapper (Windows CMD/PowerShell)
├── .clasp.json.example         # Template konfigurasi clasp & filePushOrder
├── .claspignore                # Daftar file yang dikecualikan saat push ke GAS
├── package.json                # Dependencies & npm scripts
├── local/
│   ├── runtime/                # Emulator runtime Node.js (GasLoader & GasMocks)
│   └── storage/                # Penyimpanan database lokal (db.json)
└── src/
    ├── appsscript.json         # Manifest GAS V8 & konfigurasi Web App
    ├── main.js                 # HTTP entry points (doGet & doPost)
    ├── app/
    │   ├── Controllers/        # Resource (Proxy) & custom controllers
    │   ├── Helpers/            # Helper pagination, filter & date formatting
    │   └── Services/           # Business services (CvGeneratorService.js)
    ├── config/
    │   └── config.js           # Lazy ScriptProperties getter & WorkspaceSetup
    ├── core/                   # Engine framework (Router, BaseController, CRUD, Migration)
    ├── database/
    │   ├── migrations/         # Definisi skema tabel Google Sheets
    │   └── seeders/            # Data awal (seeder)
    ├── middleware/
    │   └── middleware.js       # Guard autentikasi & validasi session
    ├── routes/
    │   └── api.js              # Definisi seluruh endpoint REST API
    └── tools/                  # Diagnostic & generator helpers
```

### Konvensi Akses Endpoint
Router mendukung dua mode akses secara otomatis:
- **Production (`pathInfo`):** `https://script.google.com/macros/s/<DEPLOYMENT_ID>/exec/<endpoint>?session={{session}}`
- **Local Dev (`query`):** `http://localhost:3000?route=<endpoint>&session={{session}}`

---

## 7. Verification & Important Notes

Pastikan setelah deployment selesai:
- Seluruh file di editor GAS hanya berasal dari folder `src/`.
- Seluruh `Script Properties` (`SHEET_ID`, `DOC_CV_ID`, `DRIVE_FOLDER_ID`, `BASE_URL`) terisi dengan benar.
- Endpoint health check (`GET /exec`), autentikasi (`POST /exec/auth/login`), CRUD resource, serta generate PDF CV berjalan normal.

### Hal Penting
- Branch aktif untuk backend adalah `backend-gas`.
- `gas push` hanya mengunggah kode di dalam `src/`, tidak menimpa `Script Properties`.
- Jangan pernah meng-commit `.clasp.json`, `.clasprc.json`, `creds.json`, atau `local/storage/*.json` ke GitHub.

Pastikan `.gitignore` di root repository memuat aturan berikut:

```gitignore
node_modules/
.clasp.json
.clasprc.json
creds.json
local/storage/*.json
_legacy/
```

---

## References

- [Asal-GAS Framework Repository](https://github.com/aqshalzuhdi/asal-gas)
- [Google Apps Script `clasp` Guide](https://developers.google.com/apps-script/guides/clasp)
- [Google Apps Script Properties Service](https://developers.google.com/apps-script/guides/properties)
- [Google Apps Script Web Apps](https://developers.google.com/apps-script/guides/web)

```
