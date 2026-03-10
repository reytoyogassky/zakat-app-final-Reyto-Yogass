-- =============================================
-- APLIKASI ZAKAT FITRAH — SUPABASE SCHEMA
-- =============================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- TABLE: muzaki
CREATE TABLE muzaki (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  no_urut SERIAL,
  nama_kepala_keluarga VARCHAR(100) NOT NULL,
  no_kk VARCHAR(20),
  rt VARCHAR(5), rw VARCHAR(5),
  anggota_keluarga TEXT[],
  jumlah_jiwa INTEGER DEFAULT 1,

  -- Zakat Fitrah
  jenis_bayar VARCHAR(10) CHECK (jenis_bayar IN ('uang','beras','keduanya')) DEFAULT 'uang',
  jiwa_uang INTEGER DEFAULT 0,
  jiwa_beras INTEGER DEFAULT 0,
  jumlah_uang BIGINT DEFAULT 0,
  jumlah_beras DECIMAL(8,2) DEFAULT 0,

  -- Infak Wajib (per jiwa)
  jiwa_infak INTEGER DEFAULT 0,
  jumlah_infak BIGINT DEFAULT 0,         -- jiwa_infak * nominal_infak_per_jiwa
  infak_tambahan BIGINT DEFAULT 0,       -- infak sukarela tambahan

  -- Shodaqoh (uang/beras lebih)
  jumlah_sadaqah_uang BIGINT DEFAULT 0,
  jumlah_sadaqah_beras DECIMAL(8,2) DEFAULT 0,

  tanggal_bayar DATE DEFAULT CURRENT_DATE,
  hari_ke INTEGER CHECK (hari_ke BETWEEN 1 AND 10),
  keterangan TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- TABLE: mustahik
CREATE TABLE mustahik (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  no_urut SERIAL,
  nama VARCHAR(100) NOT NULL,
  nik VARCHAR(20),
  kategori VARCHAR(20) CHECK (kategori IN (
    'fakir','miskin','amilin','mualaf','riqab','gharim','sabilillah','ibnu_sabil'
  )) DEFAULT 'miskin',
  alamat TEXT, rt VARCHAR(5), rw VARCHAR(5),
  sudah_terima BOOLEAN DEFAULT FALSE,
  tanggal_terima DATE,
  jumlah_terima_uang BIGINT DEFAULT 0,
  jumlah_terima_beras DECIMAL(8,2) DEFAULT 0,
  keterangan TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- TABLE: pengaturan
CREATE TABLE pengaturan (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  tahun INTEGER DEFAULT EXTRACT(YEAR FROM NOW()),
  nama_masjid VARCHAR(200),
  nama_desa VARCHAR(200), nama_kecamatan VARCHAR(200), nama_kabupaten VARCHAR(200),
  beras_per_jiwa DECIMAL(4,2) DEFAULT 2.5,
  nisab_zakat_uang BIGINT DEFAULT 40000,
  harga_beras_per_kg INTEGER DEFAULT 15000,
  nominal_infak_per_jiwa BIGINT DEFAULT 5000,
  harga_beras_per_liter INTEGER DEFAULT 15000,  -- legacy
  ketua_amilin VARCHAR(100), sekretaris VARCHAR(100), bendahara VARCHAR(100),
  tanggal_mulai DATE, tanggal_selesai DATE,
  created_at TIMESTAMPTZ DEFAULT NOW(), updated_at TIMESTAMPTZ DEFAULT NOW()
);

INSERT INTO pengaturan (tahun, nama_masjid, nama_desa, beras_per_jiwa, nisab_zakat_uang, harga_beras_per_kg, nominal_infak_per_jiwa)
VALUES (2025, 'Masjid Al-Ikhlas', 'Desa ...', 2.5, 40000, 15000, 5000);

-- VIEWS
CREATE VIEW v_laporan_harian AS
SELECT
  hari_ke, tanggal_bayar,
  COUNT(*)               AS jumlah_kk,
  SUM(jumlah_jiwa)       AS jumlah_jiwa,
  SUM(jumlah_uang)       AS total_uang,
  SUM(jumlah_beras)      AS total_beras,
  SUM(jumlah_infak)      AS total_infak,
  SUM(infak_tambahan)    AS total_infak_tambahan,
  SUM(jumlah_sadaqah_uang)  AS total_sadaqah_uang,
  SUM(jumlah_sadaqah_beras) AS total_sadaqah_beras
FROM muzaki GROUP BY hari_ke, tanggal_bayar ORDER BY hari_ke;

CREATE VIEW v_laporan_keseluruhan AS
SELECT
  COUNT(*)               AS total_kk,
  SUM(jumlah_jiwa)       AS total_jiwa,
  SUM(jumlah_uang)       AS total_uang,
  SUM(jumlah_beras)      AS total_beras,
  SUM(jumlah_infak)      AS total_infak,
  SUM(infak_tambahan)    AS total_infak_tambahan,
  SUM(jumlah_sadaqah_uang)  AS total_sadaqah_uang,
  SUM(jumlah_sadaqah_beras) AS total_sadaqah_beras,
  COUNT(CASE WHEN jenis_bayar IN ('uang','keduanya') THEN 1 END) AS pembayar_uang,
  COUNT(CASE WHEN jenis_bayar IN ('beras','keduanya') THEN 1 END) AS pembayar_beras
FROM muzaki;

-- TRIGGERS
CREATE OR REPLACE FUNCTION upd_ts() RETURNS TRIGGER AS $$ BEGIN NEW.updated_at=NOW(); RETURN NEW; END; $$ LANGUAGE plpgsql;
CREATE TRIGGER t_muzaki    BEFORE UPDATE ON muzaki    FOR EACH ROW EXECUTE FUNCTION upd_ts();
CREATE TRIGGER t_mustahik  BEFORE UPDATE ON mustahik  FOR EACH ROW EXECUTE FUNCTION upd_ts();
CREATE TRIGGER t_pengaturan BEFORE UPDATE ON pengaturan FOR EACH ROW EXECUTE FUNCTION upd_ts();

-- ==============================
-- JIKA DB SUDAH ADA — jalankan ALTER ini saja:
-- ==============================
-- ALTER TABLE muzaki
--   ADD COLUMN IF NOT EXISTS jiwa_uang INTEGER DEFAULT 0,
--   ADD COLUMN IF NOT EXISTS jiwa_beras INTEGER DEFAULT 0,
--   ADD COLUMN IF NOT EXISTS jiwa_infak INTEGER DEFAULT 0,
--   ADD COLUMN IF NOT EXISTS infak_tambahan BIGINT DEFAULT 0,
--   ADD COLUMN IF NOT EXISTS jumlah_sadaqah_uang BIGINT DEFAULT 0,
--   ADD COLUMN IF NOT EXISTS jumlah_sadaqah_beras DECIMAL(8,2) DEFAULT 0;
--
-- ALTER TABLE pengaturan
--   ADD COLUMN IF NOT EXISTS beras_per_jiwa DECIMAL(4,2) DEFAULT 2.5,
--   ADD COLUMN IF NOT EXISTS harga_beras_per_kg INTEGER DEFAULT 15000,
--   ADD COLUMN IF NOT EXISTS nominal_infak_per_jiwa BIGINT DEFAULT 5000;
