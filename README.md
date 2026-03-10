# 🕌 Aplikasi Amilin - Zakat Fitrah Digital

Sistem pengelolaan zakat fitrah berbasis web — Next.js 14 + Supabase.

## ✨ Fitur Utama

- **Split Jiwa Uang & Beras** — 1 KK bisa sebagian bayar uang, sebagian beras, kalkulasi otomatis
- **Shodaqoh Tambahan** — catat uang/beras lebih yang diikhlaskan, terpisah dari zakat wajib
- **Laporan PDF & Excel** — export lengkap dengan distribusi asnaf
- **Mobile-First** — bottom nav, modal sheet, card view di HP
- **Dark Mode** — toggle terang/gelap

## 🚀 Setup

```bash
# 1. Install
npm install

# 2. Isi env
cp .env.local.example .env.local
# Masukkan SUPABASE_URL dan SUPABASE_ANON_KEY

# 3. Jalankan SQL schema di Supabase SQL Editor
# (file: supabase-schema.sql)

# 4. Dev
npm run dev
```

## 🗄️ Update DB yang Sudah Ada

```sql
ALTER TABLE pengaturan
  ADD COLUMN IF NOT EXISTS beras_per_jiwa DECIMAL(4,2) DEFAULT 2.5,
  ADD COLUMN IF NOT EXISTS harga_beras_per_kg INTEGER DEFAULT 15000;

ALTER TABLE muzaki
  ADD COLUMN IF NOT EXISTS jumlah_sadaqah_uang BIGINT DEFAULT 0,
  ADD COLUMN IF NOT EXISTS jumlah_sadaqah_beras DECIMAL(8,2) DEFAULT 0;
```

*Barakallahu fiikum* 🌙
