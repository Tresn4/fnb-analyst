# F&B Business Performance Analysis

Analisis transaksi F&B dengan Python, SQL (SQLite), dan Power BI. Fokus analisis meliputi KPI transaksi, perbandingan outlet, tren bulanan, pola waktu, performa produk/kategori, metode pembayaran, dan penggunaan loyalty card.

## Sumber data
- **Anonymous Transactional Dataset v2**
- DOI: [10.17632/kcgf45y24m.2](https://doi.org/10.17632/kcgf45y24m.2)
- Dataset: https://data.mendeley.com/datasets/kcgf45y24m/2
- Lisensi: CC BY 4.0. Berikan atribusi sumber saat membagikan atau mengadaptasi dataset.

## Struktur
- `data/raw/`: dataset asli
- `data/processed/`: tabel hasil transformasi
- `notebooks/`: persiapan dan validasi data
- `sql/`: query analisis SQLite
- `database/`: database SQLite yang siap dijalankan
- `dashboard/`: tempat menyimpan file Power BI `.pbix`
- `reports/`: insight dan visual pendukung

## Cara mulai
1. Buka folder ini di VS Code.
2. Buka database `database/fnb_business_analysis.sqlite` dengan ekstensi SQLite di VS Code.
3. Jalankan query dari folder `sql/`.
4. Untuk Python, buat virtual environment lalu install `requirements.txt`.
5. Buka database atau CSV hasil olahan dari Power BI Desktop dan mulai bangun dashboard.

## Catatan analisis
- KPI pendapatan menggunakan `net_sales` (tidak termasuk pajak).
- AOV menggunakan transaksi bernilai positif saja. Transaksi bernilai nol tetap dihitung sebagai transaksi dan ditandai terpisah; penyebabnya tidak diasumsikan.
- `fact_item.net_sales` merupakan alokasi analitis dari harga daftar produk dan tax 11%, bukan pendapatan per item yang dicatat langsung POS. Gunakan `fact_transaction.net_sales` untuk KPI pendapatan resmi di level transaksi.
- Dataset tidak menyediakan biaya pokok penjualan (COGS), sehingga proyek ini tidak menyimpulkan profit atau margin.
