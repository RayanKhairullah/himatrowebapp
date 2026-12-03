-- =============================================================================
-- Himatro Web App - Database Schema
-- Target   : PostgreSQL 13+ (kompatibel dengan Supabase / Prisma / Drizzle)
-- Modul    : Pengguna, Kabinet, Publikasi, Etalase Karya & Prestasi,
--            Bank Akademik, Aspirasi, Inventaris, Kemitraan
-- =============================================================================

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- -----------------------------------------------------------------------------
-- 1. Tipe Enum
-- -----------------------------------------------------------------------------
CREATE TYPE user_role     AS ENUM ('superadmin', 'kominfo', 'pengurus', 'anggota');
CREATE TYPE post_category AS ENUM ('berita', 'recap', 'artikel', 'pengumuman');
CREATE TYPE resource_type AS ENUM ('bank_soal', 'modul_praktikum', 'template_dokumen', 'data_publik');

-- -----------------------------------------------------------------------------
-- 2. Modul Pengguna & Hak Akses
-- -----------------------------------------------------------------------------
CREATE TABLE users (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nim            VARCHAR(20)  UNIQUE NOT NULL,
    full_name      VARCHAR(120) NOT NULL,
    email          VARCHAR(150) UNIQUE NOT NULL,
    password_hash  TEXT,                          -- NULL jika login full via Google/SSO kampus
    cohort_year    INT          NOT NULL,         -- Angkatan (misal: 2024)
    study_program  VARCHAR(80)  NOT NULL,         -- Misal: Teknik Elektro, Teknik Tenaga Listrik
    role           user_role    NOT NULL DEFAULT 'anggota',
    avatar_url     TEXT,
    is_active      BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- -----------------------------------------------------------------------------
-- 3. Modul Kabinet, Departemen, & Program Kerja
--    Pergantian kepengurusan tidak menghapus histori kabinet sebelumnya.
-- -----------------------------------------------------------------------------
CREATE TABLE cabinets (
    id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name               VARCHAR(100) NOT NULL,     -- Misal: "Kabinet Abya Vistara"
    period             VARCHAR(20)  NOT NULL,     -- Misal: "2026/2027"
    tagline            VARCHAR(200),
    vision             TEXT,
    mission            JSONB,                     -- Array poin misi
    logo_url           TEXT,
    logo_philosophy    TEXT,
    profile_video_url  TEXT,
    is_active          BOOLEAN      NOT NULL DEFAULT FALSE,  -- Hanya 1 kabinet aktif di beranda
    created_at         TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE divisions (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cabinet_id   UUID         NOT NULL REFERENCES cabinets(id) ON DELETE CASCADE,
    code         VARCHAR(20)  NOT NULL,           -- Misal: "PH", "IPTEK", "KOMINFO", "SENAT"
    name         VARCHAR(100) NOT NULL,
    category     VARCHAR(30)  NOT NULL DEFAULT 'eksekutif',
    description  TEXT,
    sort_order   INT          NOT NULL DEFAULT 0,
    CONSTRAINT chk_divisions_category
        CHECK (category IN ('eksekutif', 'legislatif', 'divisi_otonom')),
    CONSTRAINT uq_divisions_cabinet_code UNIQUE (cabinet_id, code)
);

CREATE TABLE cabinet_members (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    division_id   UUID         NOT NULL REFERENCES divisions(id) ON DELETE CASCADE,
    user_id       UUID         REFERENCES users(id) ON DELETE SET NULL,
    full_name     VARCHAR(120) NOT NULL,          -- Tetap disimpan agar aman jika akun user dihapus
    position      VARCHAR(100) NOT NULL,          -- Misal: "Ketua Umum", "Kepala Departemen", "Staf"
    photo_url     TEXT,
    linkedin_url  TEXT,
    sort_order    INT          NOT NULL DEFAULT 0
);

CREATE TABLE programs (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    division_id     UUID         NOT NULL REFERENCES divisions(id) ON DELETE CASCADE,
    title           VARCHAR(150) NOT NULL,
    description     TEXT,
    timeline_label  VARCHAR(50),                  -- Misal: "Triwulan 1", "April 2026", "Berkala"
    status          VARCHAR(30)  NOT NULL DEFAULT 'planned',
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_programs_status
        CHECK (status IN ('planned', 'ongoing', 'completed'))
);

-- -----------------------------------------------------------------------------
-- 4. Modul Publikasi, Berita, & Recap Triwulan
-- -----------------------------------------------------------------------------
CREATE TABLE posts (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    author_id        UUID          REFERENCES users(id) ON DELETE SET NULL,
    cabinet_id       UUID          REFERENCES cabinets(id) ON DELETE SET NULL,
    title            VARCHAR(200)  NOT NULL,
    slug             VARCHAR(220)  UNIQUE NOT NULL,
    category         post_category NOT NULL,
    quarter_tag      VARCHAR(20),                 -- Opsional untuk filter Recap: 'TW1', 'TW2', 'TW3'
    excerpt          TEXT,
    content          TEXT          NOT NULL,      -- Markdown atau HTML rich-text
    cover_image_url  TEXT,
    youtube_url      TEXT,                        -- Untuk integrasi konten video
    is_published     BOOLEAN       NOT NULL DEFAULT FALSE,
    published_at     TIMESTAMPTZ,
    created_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_posts_updated_at
    BEFORE UPDATE ON posts
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- -----------------------------------------------------------------------------
-- 5. Modul Etalase Karya Teknik & Apresiasi Prestasi
-- -----------------------------------------------------------------------------
CREATE TABLE achievements (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title          VARCHAR(200) NOT NULL,         -- Misal: "Juara 1 Kontes Robot SAR Nasional"
    student_names  VARCHAR(255) NOT NULL,
    cohort_years   VARCHAR(50),
    level          VARCHAR(50),                   -- 'Nasional', 'Internasional', 'Universitas'
    year           INT          NOT NULL,
    description    TEXT,
    photo_url      TEXT,
    created_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE engineering_projects (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title            VARCHAR(150) NOT NULL,
    slug             VARCHAR(170) UNIQUE NOT NULL,
    domain           VARCHAR(50)  NOT NULL,       -- 'IoT & Embedded', 'Power Systems', 'Telekomunikasi', 'Kontrol & Robotika'
    team_members     VARCHAR(255) NOT NULL,
    summary          TEXT         NOT NULL,
    tech_stack       JSONB,                       -- Misal: ["ESP32", "KiCad", "Next.js"]
    repo_or_demo_url TEXT,
    thumbnail_url    TEXT,
    is_featured      BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 6. Modul Bank Akademik & Arsip Publik
-- -----------------------------------------------------------------------------
CREATE TABLE academic_resources (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    uploaded_by    UUID          REFERENCES users(id) ON DELETE SET NULL,
    title          VARCHAR(180)  NOT NULL,
    type           resource_type NOT NULL,
    course_code    VARCHAR(20),                   -- Misal: "EL2101" (kosongkan jika template/data publik)
    course_name    VARCHAR(120),
    semester       INT,                           -- 1 s.d. 8
    academic_year  VARCHAR(20),                   -- Misal: "2025/2026"
    file_url       TEXT          NOT NULL,
    visibility     VARCHAR(20)   NOT NULL DEFAULT 'anggota_only',
    download_count INT           NOT NULL DEFAULT 0,
    created_at     TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_resources_visibility
        CHECK (visibility IN ('public', 'anggota_only')),
    CONSTRAINT chk_resources_semester
        CHECK (semester IS NULL OR semester BETWEEN 1 AND 14)
);

-- -----------------------------------------------------------------------------
-- 7. Modul Layanan Internal & Eksternal
-- -----------------------------------------------------------------------------

-- 7.1 Kanal Aspirasi Mahasiswa
CREATE TABLE aspirations (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sender_id       UUID         REFERENCES users(id) ON DELETE SET NULL,  -- NULL jika anonim
    is_anonymous    BOOLEAN      NOT NULL DEFAULT TRUE,
    category        VARCHAR(50)  NOT NULL,        -- 'Akademik', 'Fasilitas Lab', 'Internal Himpunan'
    subject         VARCHAR(150) NOT NULL,
    message         TEXT         NOT NULL,
    status          VARCHAR(30)  NOT NULL DEFAULT 'masuk',
    admin_response  TEXT,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_aspirations_status
        CHECK (status IN ('masuk', 'diproses', 'selesai'))
);

-- 7.2 Inventaris Alat / Sekretariat (osiloskop portabel, multimeter, sound system, dll.)
CREATE TABLE inventory_items (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    item_code      VARCHAR(30)  UNIQUE NOT NULL,
    name           VARCHAR(120) NOT NULL,
    category       VARCHAR(50),                   -- 'Alat Ukur', 'Komponen', 'Logistik Acara'
    total_qty      INT          NOT NULL DEFAULT 1,
    available_qty  INT          NOT NULL DEFAULT 1,
    condition      VARCHAR(30)  NOT NULL DEFAULT 'baik',
    photo_url      TEXT,
    CONSTRAINT chk_inventory_qty
        CHECK (total_qty >= 0 AND available_qty >= 0 AND available_qty <= total_qty)
);

CREATE TABLE inventory_loans (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    item_id          UUID         NOT NULL REFERENCES inventory_items(id) ON DELETE RESTRICT,
    borrower_id      UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    qty              INT          NOT NULL DEFAULT 1,
    purpose          TEXT         NOT NULL,
    borrow_date      TIMESTAMPTZ  NOT NULL,
    return_due_date  TIMESTAMPTZ  NOT NULL,
    returned_at      TIMESTAMPTZ,
    status           VARCHAR(30)  NOT NULL DEFAULT 'pending',
    CONSTRAINT chk_loans_status
        CHECK (status IN ('pending', 'approved', 'returned', 'rejected')),
    CONSTRAINT chk_loans_qty
        CHECK (qty > 0),
    CONSTRAINT chk_loans_dates
        CHECK (return_due_date >= borrow_date)
);

-- 7.3 Pengajuan Kemitraan / Publikasi Eksternal
CREATE TABLE partnership_requests (
    id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_name    VARCHAR(150) NOT NULL,
    contact_person       VARCHAR(120) NOT NULL,
    contact_email_or_wa  VARCHAR(120) NOT NULL,
    inquiry_type         VARCHAR(50)  NOT NULL,   -- 'Media Partner', 'Benchmarking', 'Sponsorship', 'Seminar/Workshop'
    proposal_url         TEXT,
    notes                TEXT,
    status               VARCHAR(30)  NOT NULL DEFAULT 'baru',
    created_at           TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_partnership_status
        CHECK (status IN ('baru', 'ditindaklanjuti', 'selesai'))
);

-- -----------------------------------------------------------------------------
-- 8. Indeks & Optimasi
-- -----------------------------------------------------------------------------

-- Memastikan hanya satu kabinet yang aktif di beranda
CREATE UNIQUE INDEX uq_cabinets_one_active ON cabinets (is_active) WHERE is_active;

-- Halaman publik
CREATE INDEX idx_posts_published   ON posts (is_published, category, published_at DESC);
CREATE INDEX idx_academic_filter   ON academic_resources (type, semester, visibility);
CREATE INDEX idx_projects_featured ON engineering_projects (is_featured, domain);

-- Foreign key yang sering di-join
CREATE INDEX idx_divisions_cabinet  ON divisions (cabinet_id, sort_order);
CREATE INDEX idx_members_division   ON cabinet_members (division_id, sort_order);
CREATE INDEX idx_programs_division  ON programs (division_id);
CREATE INDEX idx_loans_item         ON inventory_loans (item_id);
CREATE INDEX idx_loans_borrower     ON inventory_loans (borrower_id, status);
CREATE INDEX idx_aspirations_status ON aspirations (status, created_at DESC);

-- =============================================================================
-- Catatan Kontrol Akses (diterapkan di aplikasi / Supabase RLS)
-- -----------------------------------------------------------------------------
-- public   : baca cabinets, divisions, cabinet_members, programs,
--            posts (is_published = TRUE), achievements, engineering_projects,
--            academic_resources (visibility = 'public'); kirim partnership_requests.
-- anggota  : akses academic_resources (anggota_only), kirim aspirations,
--            ajukan inventory_loans.
-- kominfo / pengurus : akses penuh dashboard CMS (konten, verifikasi
--            peminjaman, balas aspirasi).
-- =============================================================================