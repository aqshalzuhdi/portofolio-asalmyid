# Deploy Aplikasi Nuxt dari GitHub ke Cloudflare Pages

Panduan ini menjelaskan proses mulai dari mendaftarkan domain **gTLD**,
menghubungkan domain ke Cloudflare, menghubungkan repository GitHub ke
Cloudflare Pages, sampai menggunakan domain sendiri pada aplikasi Nuxt
yang sudah berhasil di-deploy.

> **Contoh yang digunakan** - Domain: `namadomain.com` - Domain utama
> (apex): `namadomain.com` - Subdomain: `www.namadomain.com` - URL
> sementara Cloudflare Pages: `nama-project.pages.dev` - Branch
> production: `main`
>
> Ganti seluruh contoh di atas sesuai domain, repository, dan nama
> project milik Anda.

## 1. Persiapan

Pastikan Anda memiliki:

-   Akun GitHub dan repository berisi source code aplikasi Nuxt.
-   Akun Cloudflare.
-   Domain gTLD yang sudah terdaftar, misalnya `.com`, `.net`, atau
    `.org`.
-   Node.js dan npm untuk menjalankan serta memeriksa project secara
    lokal.
-   Akses ke panel pengelolaan domain tempat domain didaftarkan.

**Catatan:** Domain gTLD dibeli/didaftarkan melalui registrar domain.
Cloudflare digunakan untuk mengelola DNS, nameserver, dan deployment
Pages. Domain tidak otomatis menjadi gratis hanya karena DNS dan hosting
menggunakan Cloudflare.

## 2. Daftarkan domain gTLD

1.  Pilih registrar domain yang menyediakan ekstensi gTLD yang
    diinginkan, misalnya `.com`, `.net`, atau `.org`.
2.  Periksa ketersediaan nama domain.
3.  Daftarkan domain dan selesaikan pembayaran sesuai ketentuan
    registrar.
4.  Pastikan domain aktif dan Anda dapat mengakses pengaturan
    nameserver/DNS di panel registrar.
5.  Siapkan nama domain yang akan digunakan, misalnya `namadomain.com`.

Simpan akses akun registrar dengan aman. Anda akan memerlukan panel ini
untuk mengganti nameserver ke nameserver yang diberikan Cloudflare.

## 3. Tambahkan domain ke Cloudflare

1.  Login ke [Cloudflare Dashboard](https://dash.cloudflare.com/).
2.  Pilih **Add a site** atau **Onboard a domain**.
3.  Masukkan domain utama, misalnya `namadomain.com` (tanpa `https://`
    dan tanpa path).
4.  Pilih paket **Free** jika kebutuhan Anda cukup dengan fitur DNS dan
    Pages pada paket tersebut.
5.  Cloudflare akan memindai DNS record yang ditemukan. Tinjau hasilnya
    sebelum melanjutkan.
6.  Lanjutkan sampai Cloudflare menampilkan dua nameserver khusus untuk
    domain Anda.

Contoh ilustrasi (bukan nameserver yang dapat digunakan):

``` text
alice.ns.cloudflare.com
bob.ns.cloudflare.com
```

Gunakan nameserver yang benar-benar ditampilkan pada dashboard akun
Anda, bukan contoh di atas.

## 4. Ubah nameserver di registrar domain

1.  Login ke panel registrar tempat domain didaftarkan.
2.  Buka menu pengelolaan domain, lalu cari pengaturan **Nameservers**.
3.  Pilih opsi untuk menggunakan custom nameservers.
4.  Ganti nameserver lama dengan dua nameserver yang diberikan
    Cloudflare.
5.  Simpan perubahan.
6.  Kembali ke Cloudflare Dashboard dan tunggu sampai status domain
    berubah menjadi **Active**.

Propagasi perubahan nameserver/DNS dapat membutuhkan waktu. Lama proses
bergantung pada registrar dan resolver DNS yang digunakan.

### Hal yang perlu diperiksa sebelum mengganti nameserver

-   Pastikan DNS record penting yang sudah digunakan (misalnya email)
    telah tercatat dengan benar di Cloudflare.
-   Jika domain sudah memiliki layanan email, periksa record MX, SPF,
    DKIM, dan DMARC sebelum dan sesudah perpindahan DNS.
-   Jangan menghapus record yang masih dibutuhkan oleh layanan lain.
-   Mengganti nameserver tidak sama dengan memindahkan
    kepemilikan/registrasi domain.

## 5. Ambil source code Nuxt dari GitHub

Buka terminal pada komputer, lalu clone repository:

``` bash
git clone -b main --single-branch https://github.com/aqshalzuhdi/portofolio-asalmyid.git portfolio
cd portfolio
```

Install dependency sesuai lockfile yang tersedia:

``` bash
npm install
```

Jika repository menggunakan `package-lock.json` dan Anda ingin instalasi
yang konsisten dengan lockfile, gunakan:

``` bash
npm ci
```

Jalankan aplikasi secara lokal untuk memastikan project dapat
dijalankan:

``` bash
npm run dev
```

Buka alamat lokal yang ditampilkan oleh Nuxt (umumnya
`http://localhost:3000`).

Sebelum deployment, pastikan:

-   File `package.json` tersedia di root project.
-   Script `build` tersedia pada bagian `scripts`.
-   Project dapat di-build tanpa error:

``` bash
npm run build
```

Jangan mengunggah file rahasia seperti `.env` ke repository publik.
Simpan nilai environment variable produksi melalui pengaturan Cloudflare
Pages.

## 6. Hubungkan repository GitHub ke Cloudflare Pages

> **Penting:** Git integration Cloudflare Pages tidak dapat ditambahkan
> ke project Pages yang sebelumnya dibuat sebagai Direct Upload. Jika
> aplikasi Anda sudah pernah di-deploy melalui Direct Upload, buat
> project Pages baru dengan Git integration, lalu hubungkan domain ke
> project baru setelah deployment berhasil. Jika project yang sudah ada
> memang dibuat melalui Git integration, Anda dapat melanjutkan
> menggunakan project tersebut.

Langkah membuat project Pages dari GitHub:

1.  Login ke [Cloudflare Dashboard](https://dash.cloudflare.com/).
2.  Buka **Workers & Pages**.
3.  Pilih **Create application**.
4.  Pilih tab **Pages**.
5.  Pilih **Connect to Git** atau **Import an existing Git repository**.
6.  Hubungkan akun GitHub jika diminta, kemudian berikan izin akses ke
    repository yang akan digunakan.
7.  Pilih repository Nuxt Anda.
8.  Klik **Begin setup**.
9.  Isi konfigurasi build sesuai project.

### Konfigurasi build

Untuk konfigurasi Nuxt pada panduan Cloudflare Pages, gunakan pengaturan
berikut sebagai titik awal:

  Pengaturan               Nilai
  ------------------------ ----------------------
  Project name             Nama project Anda
  Production branch        `main`
  Framework preset         Nuxt (jika tersedia)
  Build command            `npm run build`
  Build output directory   `dist`

**Periksa output build project Anda.** Struktur output dapat berbeda
berdasarkan versi Nuxt, konfigurasi Nitro, dan adapter/deployment target
yang digunakan. Ikuti konfigurasi yang sesuai dengan versi dan panduan
deployment project Anda. Jangan mengganti output directory secara asal
jika build project menghasilkan folder yang berbeda.

Jika repository berada di dalam monorepo atau folder tertentu, sesuaikan
**Root directory (advanced)** ke folder yang berisi `package.json`
aplikasi Nuxt.

10. Klik **Save and Deploy**.
11. Tunggu proses instalasi dependency, build, dan deployment selesai.
12. Buka URL `*.pages.dev` yang diberikan Cloudflare untuk memastikan
    aplikasi dapat diakses.

Setelah Git integration aktif, commit yang di-push ke production branch
(`main`) akan memicu build dan deployment baru secara otomatis. Branch
lain dapat digunakan untuk preview deployment sesuai pengaturan project.

## 7. Tambahkan environment variables (jika diperlukan)

Jika aplikasi menggunakan API URL, credential layanan eksternal, atau
konfigurasi lain melalui environment variable:

1.  Buka **Workers & Pages**.
2.  Pilih project Pages.
3.  Buka **Settings** lalu bagian **Environment variables** (nama/posisi
    menu dapat berubah).
4.  Tambahkan variable yang diperlukan untuk environment Production.
5.  Simpan perubahan.
6.  Jalankan deployment ulang agar konfigurasi baru diterapkan.

Contoh nama variable:

``` env
NUXT_PUBLIC_API_BASE=https://api.example.com
```

Sesuaikan nama variable dengan yang benar-benar dibaca oleh aplikasi.
Variable dengan prefix `NUXT_PUBLIC_` dapat terekspos ke sisi browser;
jangan menyimpan password, private key, token rahasia, atau credential
sensitif di dalamnya.

## 8. Hubungkan custom domain ke aplikasi Nuxt di Cloudflare Pages

Bagian ini dilakukan setelah aplikasi berhasil di-deploy dan memiliki
URL `*.pages.dev`.

1.  Buka **Workers & Pages** di Cloudflare Dashboard.
2.  Pilih project Pages yang menjalankan aplikasi Nuxt.
3.  Buka tab **Custom domains**.
4.  Klik **Set up a domain**.
5.  Masukkan domain utama, misalnya `namadomain.com`.
6.  Klik **Continue** dan ikuti proses validasi yang ditampilkan
    Cloudflare.
7.  Karena domain utama sudah ditambahkan sebagai zone Cloudflare dan
    nameserver telah diarahkan ke Cloudflare, Cloudflare dapat membuat
    DNS record yang diperlukan secara otomatis.
8.  Tunggu sampai status custom domain aktif dan sertifikat HTTPS
    selesai diterbitkan.

### Tambahkan domain www (opsional)

Jika Anda juga ingin website dapat dibuka melalui `www.namadomain.com`:

1.  Masih pada menu **Custom domains** project Pages, pilih **Set up a
    domain**.
2.  Masukkan `www.namadomain.com`.
3.  Ikuti instruksi Cloudflare sampai domain berhasil ditambahkan.
4.  Pastikan record DNS untuk `www` mengarah ke project Pages yang
    benar.

Gunakan alur **Custom domains** pada dashboard Pages untuk mengaitkan
hostname ke project. Jangan hanya membuat CNAME secara manual tanpa
mendaftarkan hostname melalui menu tersebut, karena domain dapat gagal
aktif atau menampilkan error.

## 9. Verifikasi domain dan HTTPS

Setelah konfigurasi selesai, periksa:

-   `https://namadomain.com`
-   `https://www.namadomain.com` (jika ditambahkan)
-   URL sementara `https://nama-project.pages.dev`

Pastikan halaman utama, asset CSS/JavaScript, navigasi, dan route
aplikasi berjalan dengan benar. Periksa juga sertifikat HTTPS melalui
browser.

Jika ingin hanya menggunakan satu alamat utama (misalnya tanpa `www`),
buat aturan redirect dari hostname alternatif ke hostname utama melalui
fitur Redirect Rules Cloudflare. Tentukan satu alamat canonical agar URL
website konsisten.

## 10. Alur update aplikasi

Setelah deployment Git integration berhasil, alur update aplikasi
menjadi:

``` text
Developer mengubah source code
          |
          v
       Git commit
          |
          v
       Git push
          |
          v
       GitHub repository
          |
          v
    Cloudflare Pages
          |
          v
   Install dependencies
          |
          v
       Build Nuxt
          |
          v
   Deploy production
          |
          v
   Custom domain aktif
```

Contoh perintah untuk mengirim perubahan:

``` bash
git add .
git commit -m "Update application"
git push origin main
```

Cloudflare Pages akan menjalankan deployment otomatis ketika ada
perubahan pada production branch.

## 11. Troubleshooting

  -----------------------------------------------------------------------
  Kendala                             Pemeriksaan / solusi
  ----------------------------------- -----------------------------------
  Domain masih berstatus Pending      Pastikan nameserver registrar sama
                                      persis dengan yang diberikan
                                      Cloudflare. Tunggu propagasi dan
                                      periksa status zone.

  Domain tidak dapat diakses          Pastikan custom domain sudah
                                      ditambahkan melalui menu Pages \>
                                      Custom domains dan DNS record
                                      mengarah ke project yang benar.

  Error 522 setelah membuat CNAME     Pastikan hostname sudah didaftarkan
                                      melalui menu Custom domains Pages,
                                      bukan hanya membuat CNAME manual.

  Build gagal                         Buka deployment log. Periksa versi
                                      Node.js, lockfile, dependency,
                                      script `build`, dan konfigurasi
                                      output directory.

  Halaman `pages.dev` berfungsi       Periksa status custom domain, DNS
  tetapi custom domain gagal          record, nameserver, dan proses
                                      penerbitan sertifikat SSL/TLS.

  Environment variable tidak terbaca  Pastikan variable dibuat pada
                                      environment yang tepat
                                      (Production/Preview), nama variable
                                      sesuai kode, lalu lakukan redeploy.

  Aplikasi berjalan lokal tetapi      Periksa kompatibilitas
  gagal saat deploy                   dependency/API dengan runtime
                                      Cloudflare dan konfigurasi
                                      deployment Nuxt/Nitro yang
                                      digunakan.
  -----------------------------------------------------------------------

## 12. Checklist akhir

-   [ ] Domain gTLD sudah terdaftar dan aktif.
-   [ ] Domain sudah ditambahkan ke Cloudflare.
-   [ ] Nameserver registrar sudah diarahkan ke Cloudflare.
-   [ ] Status zone Cloudflare sudah Active.
-   [ ] Source code Nuxt tersedia di GitHub.
-   [ ] Repository GitHub sudah terhubung ke Cloudflare Pages melalui
    Git integration.
-   [ ] Build dan deployment berhasil.
-   [ ] URL `pages.dev` dapat diakses.
-   [ ] Custom domain sudah ditambahkan melalui menu Pages \> Custom
    domains.
-   [ ] Domain utama dapat diakses menggunakan HTTPS.
-   [ ] Subdomain `www` sudah dikonfigurasi jika diperlukan.
-   [ ] Environment variables Production sudah diatur jika aplikasi
    membutuhkannya.

## Referensi resmi

-   [Cloudflare Pages --- Deploy a Nuxt
    site](https://developers.cloudflare.com/pages/framework-guides/deploy-a-nuxt-site/)
-   [Cloudflare Pages --- Git
    integration](https://developers.cloudflare.com/pages/configuration/git-integration/)
-   [Cloudflare Pages --- Custom
    domains](https://developers.cloudflare.com/pages/configuration/custom-domains/)
-   [Cloudflare --- Add a site /
    onboarding](https://developers.cloudflare.com/fundamentals/setup/manage-domains/add-site/)
-   [Nuxt ---
    Deployment](https://nuxt.com/docs/getting-started/deployment)

------------------------------------------------------------------------

**Catatan:** Tampilan dashboard Cloudflare dan nama menu dapat berubah.
Jika terdapat perbedaan, ikuti instruksi terbaru yang ditampilkan pada
dashboard dan dokumentasi resmi Cloudflare.
