
# Deploy Backend GAS from GitHub

Panduan deployment source code Google Apps Script dari GitHub branch `backend-gas` ke Google Apps Script.

## 1. Clone Repository

Clone repository GitHub:

```bash
git clone -b backend-gas --single-branch https://github.com/aqshalzuhdi/portofolio-asalmyid.git backend-gas
cd backend-gas
```

Checkout branch backend GAS:

```bash
git switch backend-gas
git pull origin backend-gas
```

## 2. Install Clasp

Pastikan Node.js sudah terinstal, kemudian jalankan:

```bash
npm install -g @google/clasp
```

Aktifkan Google Apps Script API:

https://script.google.com/home/usersettings

Login menggunakan akun Google yang memiliki akses ke project Apps Script tujuan:

```bash
clasp login
```

## 3. Configure Existing GAS Project

Hubungkan repository lokal dengan Google Apps Script yang sudah tersedia.

Pastikan file `.clasp.json` berada di root repository dan mengarah ke Script ID project GAS tujuan.

```json
{
  "scriptId": "YOUR_EXISTING_SCRIPT_ID",
  "rootDir": "",
  "scriptExtensions": [
    ".js",
    ".gs"
  ],
  "htmlExtensions": [
    ".html"
  ],
  "jsonExtensions": [
    ".json"
  ],
  "filePushOrder": [],
  "skipSubdirectories": false
}
```

Jika file tersebut belum tersedia, buat berdasarkan Script ID project GAS yang sudah ada.

**Jangan menjalankan `clasp create` atau membuat project GAS baru.**

## 4. Deploy Source Code to GAS

Periksa file yang akan di-upload:

```bash
clasp show-file-status
```

Upload source code dari branch `backend-gas`:

```bash
clasp push
```

Perintah ini akan mengirim file project lokal ke Google Apps Script yang ditentukan oleh `.clasp.json`.

Pastikan Script ID sudah benar sebelum menjalankan perintah karena source code remote dapat tertimpa.

## 5. Configure Script Properties

Buka Google Apps Script Editor:

https://script.google.com/

Pilih project tujuan, kemudian:

1. Buka Project Settings.
2. Cari bagian Script Properties.
3. Tambahkan konfigurasi berikut:

| Property | Value |
|---|---|
| `SHEET_ID` | Google Spreadsheet ID |
| `DOC_CV_ID` | Google Docs Template ID |
| `DRIVE_FOLDER_ID` | Google Drive Folder ID |
| `BASE_URL` | Google Apps Script Web App URL |

Pastikan seluruh property sudah memiliki value yang sesuai.

Konfigurasi ini digunakan oleh `config.gs` melalui `PropertiesService`.

## 6. Update Web App Deployment

Setelah source code berhasil di-upload:

1. Buka Apps Script Editor.
2. Klik Deploy.
3. Pilih Manage deployments.
4. Pilih deployment Web App yang sudah tersedia.
5. Klik Edit.
6. Pilih New version.
7. Klik Deploy.

Gunakan deployment yang sudah ada agar URL Web App tetap sama.

Jika `BASE_URL` berubah, sesuaikan kembali Script Property tersebut.

## 7. Verification

Pastikan:

- Source code berhasil di-upload ke project GAS yang benar.
- Seluruh Script Properties sudah dikonfigurasi.
- Tidak terdapat error konfigurasi.
- Web App dapat diakses melalui URL deployment.
- Fungsi backend berjalan sesuai kebutuhan.

## Important Notes

- Branch yang digunakan adalah `backend-gas`.
- `.clasp.json` harus menunjuk ke Script ID project GAS yang sudah ada.
- `clasp push` mengunggah source code, bukan Script Properties.
- `clasp push` tidak otomatis memperbarui deployment Web App.
- Jangan commit `.clasprc.json` karena berisi autentikasi Google.
- Pastikan `.clasp.json` dan `.clasprc.json` ditambahkan ke `.gitignore` agar tidak ikut terunggah ke GitHub.
- Buat `.clasp.json` secara lokal setelah clone repository menggunakan Script ID project GAS tujuan.
- Jika `.gitignore` belum tersedia, buat file tersebut di root repository.

Isi `.gitignore`:

```gitignore
.clasp.json
.clasprc.json
```

## References

- https://developers.google.com/apps-script/guides/clasp
- https://developers.google.com/apps-script/guides/properties
- https://developers.google.com/apps-script/guides/web