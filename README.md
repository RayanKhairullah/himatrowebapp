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
![Direktori](assets/docs/image.png)

## Fungsi Setiap Bagian

- **`himatrowebapp/`**: Direktori utama web. Semua pengembangan fitur, halaman, komponen UI, dan integrasi API dilakukan di sini.
- **`himatrowebapp/public/`**: tempat aset statis (logo, favicon, gambar) di root URL web.
- **`assets/`**: Tempat file mentah atau pendukug utuk diolah/dimasukkan ke `himatrowebapp`.
- **`himatrowebapp/.env.example`**: variabel environment yang dibutuhkan untuk menghubungkan web ke Supabase (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_SECRET_KEY`, `SUPABASE_JWKS_URL`).
- **`.agents/`**: *skills* untuk konfigurasi AI agent, audit keamanan, dan Supabase.

## Cara Menjalankan di Lokal

1. **Clone repositori:**
   ```bash
   git clone <URL-REPO-GITHUB>
   cd himatroproject/himatrowebapp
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

| Perintah | Fungsi |
| --- | --- |
| `npm run dev` | Menjalankan server development lokal |
| `npm run build` | Membuat build production |
| `npm run start` | Menjalankan hasil build production |
| `npm run lint` | Mengecek kualitas & aturan kode dengan ESLint |
| `npm run lint:fix` | Memperbaiki masalah lint secara otomatis |
