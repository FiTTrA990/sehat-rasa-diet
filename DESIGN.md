# DESIGN.md — SehatRasa

## Identitas & Karakter

- **Nama Produk**: SehatRasa
- **Arah Visual**: Editorial Luxury Nutrition (Mewah, tenang, bersih, minim gambar, fokus pada tipografi, ruang kosong yang lega, garis tipis presisi, dan aksen oranye hangat di atas putih bersih).
- **Audiens**: Pengguna yang menginginkan pengalaman diet yang terasa premium, elegan, dan nyaman dipandang setiap hari.

## Tiga Dial Liveliness

- **ENERGY**: 2 (Hangat, berkelas, dan berwibawa tanpa berisik)
- **RHYTHM**: 2 (Variasi komposisi antara kartu editorial utama, ringkasan angka tabular, dan daftar item yang rapi)
- **MOTION**: 1 (Transisi halus dan respons sentuh yang presisi)

## Palet Warna (Orange & Putih Mewah — WCAG AA Compliant)

- **Primary Orange (Burnt Tangerine)**: `#C84B14` — kontras `> 4.6:1` dengan teks putih `#FFFFFF`, digunakan untuk tombol utama, kartu sorotan, dan indikator aktif.
- **Vibrant Orange Accent**: `#EA580C` — digunakan untuk ikon aktif, garis aksen halus, dan label angka penting di atas latar putih.
- **Soft Peach Tint**: `#FFF5EE` — latar lembut untuk penekanan ringan (status aman, badge kategori, item terpilih).
- **Canvas & Surface**: `#FAF8F5` (Alabaster Warm White untuk latar halaman), `#FFFFFF` (Pure White untuk kartu dan bottom sheet).
- **Text & Hairline**: `#1A1715` (Warm Charcoal, teks utama), `#6B625C` (Warm Slate, teks sekunder), `#EAE2DA` (Hairline border 1px yang memberi kesan desain editorial mewah).
- **Status Pantangan / Peringatan**: `#B42318` di atas `#FEF3F2`.

## Tipografi & Angka

- Hierarki tegas antara judul besar (`fontWeight: w700`, `letterSpacing: -0.4`), label kategori ringkas, dan angka nutrisi dengan `FontFeature.tabularFigures()` agar kolom kalori, gram, protein, dan lemak sejajar sempurna.
