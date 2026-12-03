# Himatro Project

Repositori utama untuk pengembangan web **Himatro** (`himatrowebapp`) beserta aset pendukung dan konfigurasi kolaborasi.

## Tech Stack

- **Framework:** Next.js `16.5.0` (App Router)
- **UI Library:** React `19.3.1`
- **Language:** TypeScript `^5`
- **Styling:** Tailwind CSS `4.3.3`
- **Backend / Database:** Supabase
- **Linter:** ESLint `^10` (`eslint-config-next`)

## Struktur Project

```text
HimatroProject/
├── .agents/                  # Konfigurasi AI Agent bersama untuk tim
│   ├── plugins/
│   │   └── supabase-mcp/     # Konfigurasi MCP server Supabase (opsional/admin DB)
│   └── skills/               # Kumpulan skill agent (ponytail, security-audit, supabase)
├── assets/                   # Aset mentah project (desain, gambar, ikon, dokumen)
├── himatrowebapp/            # Source code aplikasi web Next.js
│   ├── app/                  # Halaman, layout, dan routing (Next.js App Router)
│   ├── public/               # File statis yang diakses langsung oleh web
│   ├── .env                  # Environment variables lokal (jangan di-commit)
│   ├── .env.example          # Template environment variables Supabase
│   ├── AGENTS.md             # Aturan & konteks project untuk AI agent
│   ├── next.config.ts        # Konfigurasi Next.js
│   ├── package.json          # Dependensi & script npm
│   └── tsconfig.json         # Konfigurasi TypeScript
├── README.md                 # Dokumentasi utama project
└── skills-lock.json          # Lockfile daftar agent skills
```

![Struktur direktori project](assets/docs/image.png)

## Cara Menjalankan di Lokal

1. **Clone repositori:**

   ```bash
   git clone https://github.com/RayanKhairullah/himatrowebapp.git
   cd HimatroProject/himatrowebapp
   ```

2. **Install dependencies:**

   ```bash
   npm install
   ```

3. **Siapkan environment variables:**

   Salin `.env.example` menjadi `.env`:

   ```bash
   cp .env.example .env
   ```

4. **Jalankan development server:**

   ```bash
   npm run dev
   ```

   Buka [http://localhost:3000](http://localhost:3000) di browser.

## Script yang Tersedia (`himatrowebapp/`)

| Perintah           | Fungsi                                        |
| ------------------ | --------------------------------------------- |
| `npm run dev`      | Menjalankan server development lokal          |
| `npm run build`    | Membuat build production                      |
| `npm run start`    | Menjalankan hasil build production            |
| `npm run lint`     | Mengecek kualitas & aturan kode dengan ESLint |
| `npm run lint:fix` | Memperbaiki masalah lint secara otomatis      |

## Aturan Commit

Standar referensi: [Conventional Commits](https://www.conventionalcommits.org/).

### Type

| Type       | Kegunaan                                                 |
| ---------- | -------------------------------------------------------- |
| `feat`     | Menambah fitur baru                                      |
| `fix`      | Memperbaiki bug                                          |
| `docs`     | Perubahan dokumentasi (README, AGENTS.md, dll.)          |
| `style`    | Perubahan format/tampilan kode tanpa ubah logika         |
| `refactor` | Merapikan kode tanpa menambah fitur atau memperbaiki bug |
| `perf`     | Peningkatan performa                                     |
| `test`     | Menambah atau memperbaiki test                           |
| `chore`    | Tugas rutin (update dependensi, konfigurasi, dll.)       |
| `build`    | Perubahan sistem build atau dependensi                   |
| `ci`       | Perubahan konfigurasi CI/CD                              |
| `revert`   | Membatalkan commit sebelumnya                            |

### Contoh

```text
feat(auth): tambah halaman login dengan Supabase
fix(app): perbaiki layout navbar di tampilan mobile
docs(readme): tambah gambar dan aturan commit
chore(deps): update next ke versi terbaru
refactor(supabase): pisahkan client dan server helper
style(app): rapikan indentasi pada layout
```

### Aturan Penulisan

- Gunakan huruf kecil di awal deskripsi dan jangan akhiri dengan titik.
- Tulis dalam bentuk perintah, misalnya "tambah", "perbaiki", "hapus".
- Batasi baris pertama maksimal 72 karakter.
- Satu commit untuk satu perubahan yang fokus.
- Jangan pernah meng-commit file `.env` atau kredensial apa pun.

## Aturan Branch

### Branch Utama

| Branch    | Fungsi                                                          |
| --------- | --------------------------------------------------------------- |
| `main`    | Kode stabil yang siap rilis/deploy. **Dilarang push langsung.** |
| `develop` | Tempat penggabungan semua fitur sebelum masuk ke `main`.        |

### Branch Kerja

Gunakan type yang sama dengan Conventional Commits:

| Prefix      | Kegunaan                               | Contoh                        |
| ----------- | -------------------------------------- | ----------------------------- |
| `feat/`     | Fitur baru                             | `feat/halaman-login`          |
| `fix/`      | Perbaikan bug                          | `fix/navbar-mobile`           |
| `docs/`     | Perubahan dokumentasi                  | `docs/update-readme`          |
| `refactor/` | Merapikan kode                         | `refactor/supabase-client`    |
| `style/`    | Perubahan tampilan/format kode         | `style/rapikan-layout`        |
| `chore/`    | Konfigurasi, dependensi, tugas rutin   | `chore/update-dependensi`     |
| `hotfix/`   | Perbaikan darurat langsung dari `main` | `hotfix/error-login-produksi` |

### Aturan Penamaan

- Gunakan huruf kecil semua.
- Pisahkan kata dengan tanda hubung (`-`), bukan spasi atau underscore.
- Nama singkat tapi jelas menggambarkan isi pekerjaan.
- Opsional: tambahkan nama atau nomor issue, misalnya `feat/12-halaman-login`.

### Alur Kerja

1. **Ambil kode terbaru:**

   ```bash
   git checkout develop
   git pull origin develop
   ```

2. **Buat branch baru:**

   ```bash
   git checkout -b feat/halaman-login
   ```

3. **Kerjakan dan commit** (ikuti aturan commit):

   ```bash
   git add .
   git commit -m "feat(auth): tambah halaman login"
   ```

4. **Push branch:**

   ```bash
   git push origin feat/halaman-login
   ```

5. Buka Pull Request ke `develop`.
6. Review, lalu merge.
7. Hapus branch setelah merge.

### Aturan Pull Request

- Target PR ke `develop`, bukan ke `main` (kecuali `hotfix`).
- Judul PR mengikuti format Conventional Commits.
- Minimal 1 anggota tim melakukan review sebelum merge.
- Pastikan project bisa di-build tanpa error (`npm run build`) sebelum membuka PR.
- Jangan merge PR sendiri tanpa persetujuan reviewer.
- Hapus branch setelah PR di-merge.

### Rilis ke Main

```text
develop → Pull Request → main
```

Penggabungan ke `main` hanya dilakukan oleh koordinator setelah semua fitur diuji.

### Hotfix

Untuk bug kritis di produksi:

```bash
git checkout main
git pull origin main
git checkout -b hotfix/nama-bug
# perbaiki, commit, push
# PR ke main, lalu merge juga ke develop
```