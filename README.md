# 📊 Analisis Faktor-Faktor yang Berasosiasi dengan Angka Kematian Bayi di Indonesia Tahun 2025 Menggunakan Regresi Linier Berganda: Implementasi dan Perbandingan Sweep Operator, Dekomposisi Cholesky, dan Ordinary Least Squares (OLS)

**Kelompok 2 Paralel 1 – Tugas Mini Project Pemrograman Statistika (STA2561)**  
Program Studi Statistika dan Sains Data  
Sekolah Sains Data, Matematika, dan Informatika  
Institut Pertanian Bogor — 2026

- Uluan Raja Sitorus (`X1005261003`)
- Wildatunnisa (`M0501261031`)
- Meliawati (`M0501261018`)

---

## 📌 Pendahuluan
Proyek ini bertujuan untuk menganalisis faktor-faktor yang berasosiasi dengan Angka Kematian Bayi (AKB) pada tingkat kabupaten/kota di Indonesia tahun 2025 menggunakan regresi linier berganda dengan mengimplementasikan dan membandingkan metode **Sweep Operator**, **Dekomposisi Cholesky**, serta **Ordinary Least Squares (OLS)**. Perbandingan ini dilakukan untuk melihat perbedaan maupun konsistensi hasil estimasi dari ketiga metode sekaligus memastikan ketepatan pendekatan perhitungan dalam memodelkan hubungan antara variabel penjelas dengan AKB antarwilayah (variabel respon).

---

## 📖 Latar Belakang
Angka Kematian Bayi (AKB) merupakan indikator penting untuk menilai derajat kesehatan masyarakat dan keberhasilan pembangunan sosial ekonomi. Berdasarkan hasil SUPAS 2025 yang dirilis BPS pada Mei 2026, AKB Indonesia tercatat sebesar **14,12 per 1.000 kelahiran hidup**, menurun dari **16,85 (2020)** dan **26 (2010)**. Meskipun demikian, angka tersebut masih berada di atas target tahun 2025 sebesar **12,62** sehingga diperlukan upaya lebih lanjut untuk mencapai target RPJMN 2025–2029 dan komitmen SDGs 2030. Selain itu, kesenjangan antarwilayah masih cukup lebar, terlihat dari Papua Pegunungan (**37,04**) yang hampir empat kali lebih tinggi dibandingkan DKI Jakarta (**9,26**).

Kesenjangan tersebut menunjukkan bahwa penurunan AKB belum merata di seluruh wilayah Indonesia. Evaluasi pada tingkat nasional saja belum cukup untuk menggambarkan kondisi setiap daerah dan menentukan kebijakan yang tepat sasaran. Oleh karena itu, kajian AKB pada tingkat kabupaten/kota diperlukan untuk mengidentifikasi faktor-faktor yang berkaitan dengan perbedaan AKB antarwilayah, meliputi kondisi ekonomi, pendidikan perempuan, lingkungan tempat tinggal, dan pemenuhan kebutuhan pangan.

Sejumlah studi terdahulu mendukung pentingnya faktor-faktor tersebut:
- **Kavit dan Sugiharti (2025)** di Provinsi Nusa Tenggara Timur menunjukkan bahwa pendidikan perempuan, partisipasi angkatan kerja perempuan, dan pengeluaran per kapita berhubungan signifikan dengan AKB.
- **Schellekens (2021)** menemukan bahwa peningkatan pendidikan ibu turut berperan dalam penurunan angka kematian bayi di Indonesia selama periode 1980–2015, di mana pendidikan ibu yang lebih tinggi berkaitan dengan peluang kelangsungan hidup anak yang lebih baik.
- **Prasetyoputra et al. (2022)** menemukan bahwa akses sanitasi memiliki arah hubungan yang melindungi kelangsungan hidup anak, tetapi tidak signifikan secara statistik; temuan serupa juga dilaporkan oleh **Kavit dan Sugiharti (2025)** di Nusa Tenggara Timur, sehingga hubungan sanitasi dengan kematian bayi masih perlu dikaji bersama faktor lainnya.

Secara konseptual, hubungan antara kondisi sosial ekonomi dan kelangsungan hidup anak dapat dijelaskan melalui kerangka **Mosley dan Chen (1984)**, yang menyatakan bahwa faktor sosial ekonomi berkaitan dengan kematian anak melalui beberapa faktor antara (*proximate determinants*), yaitu kondisi ibu, pencemaran lingkungan, kekurangan nutrisi, cedera, dan pengendalian penyakit. Melalui pemodelan regresi linier berganda yang memenuhi asumsi klasik serta implementasi dan perbandingan metode *Sweep Operator*, dekomposisi Cholesky, dan OLS pada data agregat kabupaten/kota tahun 2025, penelitian ini memberikan bukti empiris mengenai faktor prioritas penurunan AKB berbasis wilayah sekaligus memastikan konsistensi metode estimasi yang digunakan.

---

## 🎯 Tujuan Penelitian
1. Mengidentifikasi faktor-faktor yang berasosiasi dengan Angka Kematian Bayi (AKB) di Indonesia tahun 2025 menggunakan regresi linier berganda.
2. Mengimplementasikan dan membandingkan hasil perhitungan estimasi regresi (koefisien dan *Sum of Squares Error*/SSE) antara metode *Sweep Operator* dan dekomposisi Cholesky terhadap hasil metode *Ordinary Least Squares* (OLS).

---

## 🗂️ Data dan Variabel
- **Sumber Data:** Badan Pusat Statistik (BPS)
- **Tahun:** 2025
- **Unit Analisis:** 514 Kabupaten/Kota
- **Variabel:** 7 Indikator

| No. | Nama Variabel | Kode | Sumber Data |
| :---: | :--- | :--- | :--- |
| 1 | Angka Kematian Bayi Menurut Kabupaten/Kota 2025 | `AKB` | [Tabel BPS](https://www.bps.go.id/id/statistics-table/2/MjgxMSMy/angka-kematian-bayi-menurut-kabupaten-kota--hasil-supas.html) |
| 2 | Persentase Penduduk Miskin (P0) Menurut Kabupaten/Kota (Persen) | `P0` | [Tabel BPS](https://www.bps.go.id/id/statistics-table/2/NjIxIzI=/persentase-penduduk-miskin--p0--menurut-kabupaten-kota--persen-.html) |
| 3 | Rata-rata Lama Sekolah (RLS) Perempuan Menurut Kabupaten/Kota (Tahun) | `RLS_P` | [Tabel BPS](https://www.bps.go.id/id/statistics-table/2/NDU5IzI=/rata-rata-lama-sekolah--rls--menurut-jenis-kelamin--tahun-.html) |
| 4 | Proporsi Perempuan Pernah Kawin 15–49 Tahun yang Melahirkan Anak Lahir Hidup Pertama Kali Berumur < 20 Tahun Menurut Kabupaten/Kota | `Melahirkan_Dini` | [Tabel BPS](https://www.bps.go.id/id/statistics-table/2/MjE5OCMy/proporsi--perempuan-pernah-kawin-15-49-tahun-yang--melahirkan--anak-lahir-hidup-yang-pertama-kali-berumur-kurang-dari-20-tahun-menurut-kabupaten-kota.html) |
| 5 | Persentase Rumah Tangga yang Memiliki Akses Terhadap Sanitasi Layak Menurut Kabupaten/Kota (Persen) | `Sanitasi` | [Tabel BPS](https://www.bps.go.id/id/statistics-table/2/Mjc0OCMy/6-2-1--persentase-rumah-tangga-yang-memiliki-akses-terhadap-sanitasi-layak-menurut-kabupaten-kota--persen-.html) |
| 6 | Prevalensi Ketidakcukupan Konsumsi Pangan Per Kabupaten/Kota (Persen) | `PoU` | [Tabel BPS](https://www.bps.go.id/id/statistics-table/2/MjI2OSMy/prevalensi-ketidakcukupan-konsumsi-pangan--persen--per-kabupaten-kota--persen-.html) |
| 7 | Pengeluaran per Kapita Disesuaikan (Ribu Rupiah/Orang/Tahun) | `Pengeluaran` | [Tabel BPS](https://www.bps.go.id/id/statistics-table/2/NDE2IzI=/-metode-baru--pengeluaran-per-kapita-disesuaikan--ribu-rupiah-orang-tahun-.html) |

Pemilihan variabel dalam penelitian ini berlandaskan pada kerangka kelangsungan hidup anak (*child survival*) dari **Mosley dan Chen (1984)**, yang menjelaskan bahwa determinan sosial ekonomi memengaruhi kematian anak melalui determinan antara (*proximate determinants*). Dengan mempertimbangkan ketersediaan data, enam variabel prediktor mencakup determinan sosial ekonomi (`RLS_P`, `Pengeluaran`, `P0`) serta tiga kategori determinan antara (`Melahirkan_Dini` sebagai faktor ibu, `Sanitasi` sebagai kontaminasi lingkungan, dan `PoU` sebagai defisiensi gizi). Kategori lain seperti cedera (*injury*) dan pengendalian penyakit pribadi (*personal illness control*) belum tercakup karena keterbatasan data.

---

## 🔬 Metodologi Penelitian
1. **Jenis dan Pendekatan Penelitian**  
   Penelitian kuantitatif dengan pendekatan regresi linier berganda (*Ordinary Least Squares*/OLS) untuk menganalisis faktor-faktor yang berasosiasi dengan AKB tingkat kabupaten/kota di Indonesia tahun 2025 serta membandingkan hasil estimasi antara *Sweep Operator*, dekomposisi Cholesky, dan OLS.
2. **Tahapan Analisis Data**
   - **a. Prapemrosesan data (*data wrangling*):** pemilihan variabel prediktor berdasarkan kerangka Mosley dan Chen serta ketersediaan data, pembacaan serta pemeriksaan struktur dan tipe data, pembersihan format teks dan konversi tipe data, identifikasi serta penanganan nilai hilang (*missing value*), dan pemeriksaan duplikasi untuk memastikan setiap wilayah tercatat unik.
   - **b. *Exploratory Data Analysis* (EDA):** pemeriksaan korelasi bivariat melalui *scatterplot*, kemencengan distribusi (*skewness*), serta deteksi awal potensi pencilan (*outlier*) menggunakan visualisasi *boxplot* dan metode *Interquartile Range* (IQR) untuk menginspeksi apakah nilai ekstrem mencerminkan kesalahan pencatatan atau variasi riil antarwilayah.
   - **c. Pemodelan awal dan uji asumsi klasik:** estimasi model regresi linier berganda awal menggunakan OLS serta pengujian asumsi klasik meliputi normalitas residual (uji Shapiro-Wilk, histogram, dan *Normal Q-Q Plot*), non-multikolinearitas (VIF dan *Tolerance*), homoskedastisitas (uji *studentized* Breusch-Pagan, *Residual vs Fitted Values*, dan *Scale-Location Plot*), serta linearitas bentuk fungsional (uji Ramsey RESET dan pola sebaran residual).
   - **d. Transformasi variabel dan uji ulang asumsi:** apabila model awal belum memenuhi asumsi klasik, dilakukan evaluasi alternatif transformasi variabel yang paling sesuai dan pengujian ulang hingga seluruh asumsi klasik yang diuji terpenuhi.
3. **Uji Signifikansi dan Interpretasi Hasil**  
   Uji simultan (Uji F), evaluasi nilai $R^2$ dan *Adjusted* $R^2$, uji parsial (Uji t pada taraf signifikansi $\alpha = 0{,}05$), serta interpretasi arah dan besaran koefisien terhadap AKB secara *ceteris paribus* sesuai bentuk skala model yang digunakan.
4. **Estimasi Regresi Menggunakan Metode *Sweep Operator***  
   Operasi baris elementer pada matriks $X^TX$ untuk memperoleh dugaan koefisien, *Sum of Squares Error* (SSE), dan *generalized inverse* secara bersamaan melalui:
   - Pembentukan matriks *augmented* $M$ berukuran $(p+1) \times (p+1)$ dari komponen $X^TX$, $X^Ty$, $y^TX$, dan $y^Ty$ pada model regresi terpilih (dengan $p$ menyatakan jumlah parameter, meliputi intersep dan prediktor).
   - Pelaksanaan operasi *sweep* secara bertahap pada indeks pivot $k = 1$ hingga $p$, sementara baris dan kolom respons dibiarkan tidak di-*sweep*.
   - Ekstraksi vektor dugaan koefisien dari baris $1$ hingga $p$ kolom respons serta nilai SSE dari elemen posisi $(p+1,p+1)$.
5. **Estimasi Regresi Menggunakan Metode Dekomposisi Cholesky**  
   Faktorisasi matriks simetris definit positif $X^TX$ menjadi $LL^T$ untuk menyelesaikan persamaan normal tanpa menghitung invers secara langsung melalui:
   - Pembentukan matriks $X^TX$ berukuran $p \times p$ dan vektor $X^Ty$ pada model regresi terpilih.
   - Faktorisasi $X^TX = LL^T$.
   - Penyelesaian substitusi maju ($Lz = X^Ty$) dan substitusi mundur ($L^T\beta = z$) untuk memperoleh vektor dugaan koefisien $\beta$ (serta perhitungan SSE dari $y^Ty - z^Tz$).
6. **Evaluasi dan Perbandingan Metode Estimasi**  
   Perbandingan dugaan koefisien, SSE, dan selisih antara *Sweep Operator*, dekomposisi Cholesky, serta OLS bawaan R (dekomposisi QR) untuk mengevaluasi konsistensi dan ketepatan perhitungan ketiga metode.

---

## 🧹 Data Wrangling dan Exploratory Data Analysis (EDA)
1. **Pembacaan dataset dan eksplorasi awal:** dataset awal berukuran **514 baris × 8 kolom** (`Nama_Wilayah`, `AKB`, `P0`, `RLS_P`, `Melahirkan_Dini`, `Sanitasi`, `PoU`, dan `Pengeluaran`). Enam indikator sudah bertipe numerik, sedangkan `Nama_Wilayah` dan `Sanitasi` terbaca sebagai teks (`chr`).
2. **Pembersihan format teks dan konversi tipe data:** ditemukan satu simbol `"-"` pada kolom `Sanitasi` untuk **Kabupaten Puncak** (baris ke-505 di R / baris ke-506 di Excel). Setelah dibersihkan dan dikonversi, seluruh kolom indikator bertipe numerik.
3. **Analisis korelasi bivariat dan deteksi awal pola hubungan:** berdasarkan diagram pencar (*scatterplot*), arah hubungan antara variabel penjelas dan `AKB` terbagi menjadi dua:
   - **Berhubungan positif** (`P0`, `PoU`, dan `Melahirkan_Dini`): kenaikannya cenderung diikuti kenaikan `AKB`, dengan garis tren paling tegas pada `P0` dan paling landai pada `Melahirkan_Dini`.
   - **Berhubungan negatif** (`Pengeluaran`, `RLS_P`, dan `Sanitasi`): data `RLS_P` banyak menumpuk di kisaran 7–11 dan `Sanitasi` di kisaran 75–100.
   - Khusus pada `Pengeluaran`, hubungannya dengan `AKB` membentuk pola **melengkung (non-linear)** yang turun tajam lalu mendatar di sekitar angka 10, sehingga garis lurus memprediksi nilai negatif pada pengeluaran di atas kisaran 21.000. Selain itu, sebaran titik yang melebar pada `PoU` dan `P0` serta beberapa nilai ekstrem `AKB` di kisaran 40–50 mengindikasikan potensi heteroskedastisitas dan keberadaan pencilan (*outlier*), yang perlu dikonfirmasi melalui uji asumsi klasik dan dipertimbangkan untuk ditangani melalui transformasi data.

   ![Scatterplot Hubungan Variabel Penjelas dengan AKB](Image/korelasi.png)

4. **Penanganan nilai hilang (*missing value*/NA):** terdeteksi tepat **1 nilai NA** pada kolom `Sanitasi` (Kabupaten Puncak: `AKB = 39,62`; `P0 = 36,94`; `RLS_P = 1,66`; `Melahirkan_Dini = 0,362`; `PoU = 48,22`; `Pengeluaran = 6.496`). Karena sebaran `Sanitasi` condong ke kiri (rata-rata 82,93; median 88,19; *skewness* −2,28), baris tersebut dihapus menggunakan `na.omit()` agar tidak mendistorsi karakteristik wilayah, sehingga dataset menjadi **513 baris × 8 kolom**.
5. **Pemeriksaan duplikasi:** tidak ditemukan data ganda (`0` duplikasi), sehingga seluruh 513 wilayah bersifat unik.
6. **Deteksi awal potensi pencilan (*outlier*):** diperiksa melalui visualisasi *boxplot* dan metode IQR tanpa langsung menghapus data karena nilai ekstrem berpotensi mencerminkan variasi kondisi riil antarwilayah. Sebanyak **96 dari 513 wilayah (18,71%)** terindikasi calon pencilan pada minimal satu variabel dan seluruhnya tetap dipertahankan:

| Variabel | Batas Bawah IQR | Batas Atas IQR | Jumlah Calon Outlier |
| :--- | :---: | :---: | :---: |
| `AKB` | 1,23 | 32,23 | 28 |
| `P0` | −4,25 | 22,98 | 39 |
| `RLS_P` | 4,88 | 12,43 | 14 |
| `Melahirkan_Dini` | −0,01 | 0,51 | 0 |
| `Sanitasi` | 54,45 | 116,88 | 29 |
| `PoU` | −2,91 | 20,61 | 50 |
| `Pengeluaran` | 5.000,00 | 18.320,00 | 16 |

![Boxplot Variabel Numerik](Image/boxplot_eda.png)

7. **Pemeriksaan akhir:** dataset akhir `data_clean` berukuran **513 baris × 8 kolom**, lengkap tanpa nilai hilang maupun duplikasi, seluruh indikator bertipe numerik dengan rentang nilai yang wajar, dan siap diolah lebih lanjut.

---

## 🔍 Uji Asumsi Klasik Regresi Linier Berganda (Model OLS Awal)
Empat asumsi utama diperiksa pada model OLS awal (`AKB` skala asli) untuk menjamin keabsahan inferensi statistik (Uji F simultan dan Uji t parsial):

| Asumsi | Uji | Hasil | Kesimpulan |
| :--- | :--- | :--- | :--- |
| Normalitas residual | Shapiro-Wilk | W = 0,96167; *p* = 2,667 × 10⁻¹⁰ | Tidak terpenuhi |
| Non-multikolinearitas | VIF & Tolerance | VIF: 1,3958 – 2,5392; Tolerance: 0,3938 – 0,7165 | Terpenuhi |
| Homoskedastisitas | *Studentized* Breusch-Pagan | BP = 83,649; df = 6; *p* = 6,286 × 10⁻¹⁶ | Tidak terpenuhi |
| Linearitas | Ramsey RESET | RESET = 23,399; df1 = 2, df2 = 504; *p* = 1,917 × 10⁻¹⁰ | Tidak terpenuhi |

| Variabel (Model Awal) | VIF | Tolerance |
| :--- | :---: | :---: |
| `P0` | 2,539192 | 0,3938260 |
| `RLS_P` | 2,364551 | 0,4229134 |
| `Melahirkan_Dini` | 1,395760 | 0,7164554 |
| `Sanitasi` | 1,800738 | 0,5553279 |
| `PoU` | 1,782325 | 0,5610649 |
| `Pengeluaran` | 2,444708 | 0,4090468 |

![Normalitas Residual OLS Awal](Image/normalitas_ols_awal.png)
![Homoskedastisitas OLS Awal](Image/homoskedastisitas_ols_awal.png)

---

## 🔄 Transformasi Variabel dan Uji Ulang Asumsi Klasik
Karena model OLS awal belum memenuhi seluruh asumsi klasik, dilakukan evaluasi transformasi variabel berdasarkan kemencengan sebaran data:

| Variabel | Skewness |
| :--- | :---: |
| `AKB` | 1,5912 |
| `P0` | 1,7633 |
| `RLS_P` | −0,5048 |
| `Melahirkan_Dini` | 0,0102 |
| `Sanitasi` | −2,2771 |
| `PoU` | 2,3085 |
| `Pengeluaran` | 0,6865 |

Kombinasi transformasi resiprokal **`1/AKB`** serta logaritma natural pada **`P0`**, **`PoU`**, dan **`Pengeluaran`** dipilih karena paling efektif memenuhi seluruh asumsi klasik OLS sekaligus tetap mudah diinterpretasikan. Adapun variabel `Sanitasi` tidak ditransformasi log meskipun nilai absolut *skewness*-nya besar (−2,2771), karena arah kemencengannya miring ke kiri (ekor memanjang ke angka kecil akibat mayoritas kabupaten/kota sudah memiliki akses sanitasi tinggi), sehingga transformasi log justru akan memperparah kemencengan ke kirinya.

### ✅ Hasil Uji Ulang Asumsi Klasik (Model Transformasi `1/AKB`)
| Asumsi | Uji | Hasil | Kesimpulan |
| :--- | :--- | :--- | :--- |
| Normalitas residual | Shapiro-Wilk | W = 0,99583; *p* = 0,1928 | Terpenuhi |
| Non-multikolinearitas | VIF & Tolerance | VIF: 1,3073 – 3,2218 (seluruh VIF < 5; Tolerance > 0,20) | Terpenuhi |
| Homoskedastisitas | *Studentized* Breusch-Pagan | BP = 4,7908; df = 6; *p* = 0,5709 | Terpenuhi |
| Linearitas | Ramsey RESET | RESET = 1,7949; df1 = 2, df2 = 504; *p* = 0,1672 | Terpenuhi |

| Variabel (Model Transformasi) | VIF |
| :--- | :---: |
| `log(P0)` | 2,158891 |
| `RLS_P` | 2,350143 |
| `Melahirkan_Dini` | 1,307290 |
| `Sanitasi` | 1,734754 |
| `log(PoU)` | 1,619772 |
| `log(Pengeluaran)` | 3,221779 |

Pada pemeriksaan visual normalitas model transformasi, histogram residual membentuk sebaran menyerupai lonceng simetris di sekitar nol serta *Normal Q-Q Plot* menunjukkan mayoritas titik menyebar rapat mengikuti garis diagonal normal, dengan sedikit deviasi ringan di ujung ekor kiri yang tidak signifikan secara statistik.

![Diagnostik Model Transformasi](Image/diagnostik_transformasi.png)

---

## 📈 Hasil Uji F, Uji t, dan Interpretasi Koefisien
Berdasarkan estimasi OLS pada model transformasi (`model_inv_log`) menggunakan fungsi `lm()` di R terhadap **513 kabupaten/kota** (1 intersep dan 6 prediktor; df residual = **506**), diperoleh persamaan regresi dugaan:

```math
\begin{aligned}
\widehat{\frac{1}{\text{AKB}}} &= -0{,}3106 - 0{,}0076 \ln(\text{P0}) - 0{,}0032\,\text{RLS\_P} - 0{,}0602\,\text{Melahirkan\_Dini} \\
&\quad + 0{,}0002\,\text{Sanitasi} - 0{,}0024 \ln(\text{PoU}) + 0{,}0453 \ln(\text{Pengeluaran})
\end{aligned}
```

### 📐 1. Uji Simultan (Uji F) dan Kelayakan Model
- **F-hitung:** `144,3` (df1 = 6, df2 = 506) vs **F-tabel ($\alpha = 0{,}05$):** `2,1165`
- **p-value:** `< 2,2e-16` → **Tolak $H_0$** (keenam prediktor secara serentak berpengaruh signifikan terhadap `1/AKB`)
- **Multiple $R^2$:** `0,6311` (**63,11%** variasi `1/AKB` dijelaskan oleh keenam prediktor; **36,89%** oleh faktor lain di luar model seperti ketersediaan fasilitas kesehatan, tenaga medis, maupun kondisi geografis)
- **Adjusted $R^2$:** `0,6267` (**62,67%**)
- **Residual Standard Error:** `0,01259` (df = 506)

### 🧪 2. Uji Parsial (Uji t)
Dengan taraf nyata $\alpha = 0{,}05$ (uji dua arah, df = 506), diperoleh nilai kritis **$t_{0{,}025;\,506} = 1{,}9647$**.

| Parameter | Estimate | Std. Error | t value | Pr(>\|t\|) | Signifikansi |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `(Intercept)` | −3,106e-01 | 3,828e-02 | −8,114 | 3,75e-15 | `***` |
| `log(P0)` | −7,554e-03 | 1,407e-03 | −5,368 | 1,21e-07 | `***` |
| `RLS_P` | −3,180e-03 | 5,033e-04 | −6,319 | 5,79e-10 | `***` |
| `Melahirkan_Dini` | −6,022e-02 | 7,057e-03 | −8,534 | `< 2e-16` | `***` |
| `Sanitasi` | 1,841e-04 | 4,368e-05 | 4,214 | 2,97e-05 | `***` |
| `log(PoU)` | −2,384e-03 | 1,106e-03 | −2,156 | 0,0315 | `*` |
| `log(Pengeluaran)` | 4,533e-02 | 4,022e-03 | 11,269 | `< 2e-16` | `***` |

*Kode signifikansi:* `***` *p* < 0,001, `*` *p* < 0,05. Seluruh parameter signifikan secara parsial pada taraf 5% (lima prediktor signifikan sangat kuat pada taraf 0,1% dan `log(PoU)` signifikan pada taraf 5%).

### 💡 3. Interpretasi Koefisien Regresi
Karena variabel respons berbentuk resiprokal (`1/AKB`), pembacaan tanda koefisien berlaku berkebalikan terhadap AKB asli (tanda negatif menurunkan `1/AKB` / berasosiasi dengan **naiknya AKB**, sedangkan tanda positif menaikkan `1/AKB` / berasosiasi dengan **turunnya AKB**), dengan asumsi *ceteris paribus*:
- **`(Intercept)` (−0,3106):** hanya berfungsi sebagai konstanta matematis tanpa makna praktis karena nilai nol pada prediktor logaritma berada di luar rentang data.
- **`log(P0)` dan `log(PoU)`:** kenaikan 1% pada `P0` dan `PoU` masing-masing menurunkan prediksi `1/AKB` sekitar `0,0000755` dan `0,0000238` satuan (berasosiasi dengan **naiknya AKB**), sejalan dengan teori kerentanan akibat kemiskinan dan kerawanan pangan.
- **`Melahirkan_Dini`:** kenaikan 1 satuan menurunkan prediksi `1/AKB` sebesar `0,06022` satuan (berasosiasi dengan **naiknya AKB**), sejalan dengan risiko persalinan usia dini.
- **`log(Pengeluaran)`:** kenaikan 1% menaikkan prediksi `1/AKB` sekitar `0,0004533` satuan (berasosiasi dengan **turunnya AKB**) sekaligus menjadi prediktor paling signifikan (`|t| = 11,269`).
- **`Sanitasi`:** kenaikan 1 satuan menaikkan prediksi `1/AKB` sebesar `0,0001841` satuan (berasosiasi dengan **turunnya AKB**).
- **`RLS_P`:** kenaikan 1 satuan menurunkan prediksi `1/AKB` sebesar `0,003180` satuan; arah yang berlawanan dengan teori umum ini tidak dimaknai sebagai hubungan kausal, melainkan sebagai asosiasi parsial (*suppression effect*) akibat keterkaitannya dengan indikator pembangunan lain maupun faktor di luar model.

---

## ⚙️ Implementasi dan Perbandingan Metode Sweep Operator dan Dekomposisi Cholesky

### 🔁 1. Sweep Operator
*Sweep Operator* melakukan operasi baris elementer pada matriks $X^TX$ (serupa dengan eliminasi Gauss) untuk memperoleh dugaan koefisien regresi, *Sum of Squares Error* (SSE/JKG), dan *generalized inverse* secara bersamaan. Pada penelitian ini, *Sweep Operator* diterapkan pada model transformasi (`y = 1/AKB`, $p = 7$) dengan membentuk matriks *augmented* $M$ berukuran $8 \times 8$ dari $X^TX$, $X^Ty$, $y^TX$, dan $y^Ty$. Operasi *sweep* dijalankan bertahap pada indeks pivot $k = 1$ hingga $7$ (baris dan kolom ke-8 milik respons dibiarkan tidak di-*sweep*). Dari matriks akhir $A$, vektor dugaan koefisien diekstraksi dari baris 1–7 kolom ke-8 dan nilai SSE dari elemen $(8, 8)$.

| Parameter | Koefisien | Std. Error |
| :--- | :---: | :---: |
| `(Intercept)` | −0,310606 | 3,828164e-02 |
| `ln_P0` | −0,007554 | 1,407077e-03 |
| `RLS_P` | −0,003180 | 5,032896e-04 |
| `Melahirkan_Dini` | −0,060223 | 7,057170e-03 |
| `Sanitasi` | 0,000184 | 4,367785e-05 |
| `ln_PoU` | −0,002384 | 1,105820e-03 |
| `ln_Pengeluaran` | 0,045326 | 4,022131e-03 |

- **SSE (*Sweep Operator*):** `0,08020521`

### 🧩 2. Dekomposisi Cholesky
Dekomposisi Cholesky memfaktorkan matriks simetris definit positif $X^TX$ berukuran $7 \times 7$ menjadi hasil kali matriks segitiga bawah dan transposnya ($LL^T$) untuk menyelesaikan persamaan normal secara efisien tanpa menghitung invers secara langsung. Vektor $z$ diperoleh lewat substitusi maju ($Lz = X^Ty$), dugaan koefisien $\beta$ diperoleh lewat substitusi mundur ($L^T\beta = z$), dan SSE dihitung dari $y^Ty - z^Tz$.

| Parameter | Koefisien | Std. Error |
| :--- | :---: | :---: |
| `(Intercept)` | −0,310606 | 3,828164e-02 |
| `ln_P0` | −0,007554 | 1,407077e-03 |
| `RLS_P` | −0,003180 | 5,032896e-04 |
| `Melahirkan_Dini` | −0,060223 | 7,057170e-03 |
| `Sanitasi` | 0,000184 | 4,367785e-05 |
| `ln_PoU` | −0,002384 | 1,105820e-03 |
| `ln_Pengeluaran` | 0,045326 | 4,022131e-03 |

- **SSE (Dekomposisi Cholesky):** `0,08020521`

---

## ⚖️ Perbandingan Hasil Antara Sweep Operator, Dekomposisi Cholesky, dan OLS

### 📋 Perbandingan Koefisien (Skala `1/AKB`)
| Parameter | Sweep | Cholesky | OLS (`lm`) | Diff Sweep–OLS | Diff Cholesky–OLS | Diff Sweep–Cholesky |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `(Intercept)` | −0,310606 | −0,310606 | −0,310606 | 1,529610e-12 | 1,558254e-12 | 2,864375e-14 |
| `ln_P0` | −0,007554 | −0,007554 | −0,007554 | 2,098929e-14 | 2,039775e-14 | 5,915407e-16 |
| `RLS_P` | −0,003180 | −0,003180 | −0,003180 | 5,777930e-15 | 6,260617e-15 | 4,826868e-16 |
| `Melahirkan_Dini` | −0,060223 | −0,060223 | −0,060223 | 4,142520e-14 | 4,026640e-14 | 1,158795e-15 |
| `Sanitasi` | 0,000184 | 0,000184 | 0,000184 | 3,094584e-16 | 3,217099e-16 | 1,225148e-17 |
| `ln_PoU` | −0,002384 | −0,002384 | −0,002384 | 2,119355e-14 | 2,180504e-14 | 6,114900e-16 |
| `ln_Pengeluaran` | 0,045326 | 0,045326 | 0,045326 | 1,608852e-13 | 1,645073e-13 | 3,622103e-15 |

### 📏 Perbandingan SSE dan Varians Galat ($\hat{\sigma}^2$)
| Metode | SSE | $\hat{\sigma}^2$ | Diff SSE vs OLS |
| :--- | :---: | :---: | :---: |
| Sweep Operator | 0,08020521 | 0,0001585083 | 6,983303e-14 |
| Dekomposisi Cholesky | 0,08020521 | 0,0001585083 | 7,240042e-14 |
| OLS (`lm`) | 0,08020521 | 0,0001585083 | 0 |

Ketiga metode menghasilkan dugaan koefisien, SSE (`0,08020521`), dan varians galat (`0,0001585083`) yang sama pada model transformasi `1/AKB`. Selisih numerik berada sangat dekat dengan nol (orde $10^{-12}$ hingga $10^{-17}$) sehingga tidak mengubah hasil maupun arah pengaruh variabel:
- **Terhadap `lm()`:** selisih koefisien berkisar `3,09e-16` hingga `1,56e-12`, sedangkan selisih SSE hanya `6,98e-14` (*Sweep*) dan `7,24e-14` (Cholesky).
- **Antara *Sweep* dan Cholesky:** selisih lebih kecil lagi (`1,23e-17` hingga `2,86e-14`) karena keduanya sama-sama dihitung dari matriks $X^TX$, sementara `lm()` menggunakan dekomposisi QR. Selisih tipis ini wajar muncul akibat perbedaan urutan langkah pembulatan pada tiap metode.

Dengan demikian, ketiga metode konsisten dan sama-sama valid untuk digunakan pada model penelitian ini, sekaligus membuktikan bahwa implementasi manual *Sweep Operator* dan dekomposisi Cholesky sudah berjalan dengan benar.

---

## 🎓 Implementasi Materi Perkuliahan yang Digunakan
| No. | Materi | Implementasi |
| :---: | :--- | :--- |
| 1 | Pengantar Algoritma & Pemrograman | Penggunaan struktur kontrol perulangan (pembuatan *boxplot*, perhitungan batas IQR, iterasi *sweep* pada pivot 1–7, serta perulangan bersarang matriks), percabangan bersyarat, validasi kondisi galat/input (matriks singular, tidak definit positif, dan batas indeks), serta manipulasi vektor, *data frame*, dan matriks. |
| 2 | Teknik Munging/Wrangling | Pembacaan file Excel, pemeriksaan struktur data awal, pembersihan spasi dan simbol tanda hubung pada kolom `Sanitasi` beserta konversi tipe data ke numerik, pelacakan dan penghapusan *missing value*, pengecekan duplikasi dan keunikan wilayah, pemeriksaan calon *outlier* berbasis IQR, penyaringan nilai tak hingga (*non-finite*), serta penyimpanan dataset bersih. |
| 3 | Visualisasi Data | Penyusunan panel grafik multi-kolom meliputi *boxplot* tujuh peubah numerik, histogram residual dengan kurva normal teoritis, *Normal Q-Q Plot* (sebelum dan sesudah transformasi), *Residual vs Fitted Values* dan *Scale-Location Plot* (lengkap dengan garis tren LOWESS), serta grafik diagnostik bawaan model regresi. |
| 4 | Pengembangan Fungsi | Pembuatan 5 fungsi mandiri: `skew_g1` (kemencengan sampel), `sweep_op` (operasi *sweep*), `cholesky_manual` (faktorisasi matriks $LL^T$), `forward_sub` (substitusi maju), dan `backward_sub` (substitusi mundur), masing-masing dengan argumen, validasi kesalahan, dan nilai kembalian. |
| 5 | Komputasi Untuk Regresi | Pembentukan matriks desain dan persamaan normal ($X^TX$, $X^Ty$, $y^TX$, dan $y^Ty$), pemeriksaan *condition number* matriks, uji diagnostik asumsi klasik (Shapiro-Wilk, VIF/*Tolerance*, Breusch-Pagan, dan Ramsey RESET), implementasi manual *Sweep Operator* dan dekomposisi Cholesky, serta validasi konsistensi koefisien, *standard error*, dan SSE terhadap metode OLS berbasis dekomposisi QR. |

---

## 📁 Struktur Repositori
```text
├── Data/
│   ├── Dataset Tugas Pemrograman Kelompok 2.xlsx
│   └── data_clean.xlsx
├── Image/
│   ├── korelasi.png
│   ├── boxplot_eda.png
│   ├── normalitas_ols_awal.png
│   ├── homoskedastisitas_ols_awal.png
│   └── diagnostik_transformasi.png
├── Source Code/
│   └── analisis_akb_2025.R
└── README.md
```

## 🚀 Cara Menjalankan
1. Pastikan paket R berikut sudah terpasang: `readxl`, `writexl`, `car`, `lmtest`, `dplyr`, `tidyr`, `ggplot2`, dan `corrplot`. Jika belum, jalankan perintah berikut di R Console:
   ```r
   install.packages(c("readxl", "writexl", "car", "lmtest", "dplyr", "tidyr", "ggplot2", "corrplot"))
   ```
2. Unduh seluruh isi repositori, lalu buka dan jalankan `Source Code/analisis_akb_2025.R` dari direktori utama repositori.

## 📚 Daftar Pustaka
- Badan Pusat Statistik (BPS). (2025–2026). Data Indikator Angka Kematian Bayi (hasil SUPAS 2025) dan Indikator Sosial Ekonomi Tingkat Kabupaten/Kota.
- Kavit, N. A., & Sugiharti, L. (2025). Analysis of socio-economic determinants on infant mortality in East Nusa Tenggara Province. *Jurnal Ilmu Ekonomi Terapan*, 10(1), 44–56. https://doi.org/10.20473/jiet.v10i1.66299
- Mosley, W. H., & Chen, L. C. (1984). An analytical framework for the study of child survival in developing countries. *Population and Development Review*, 10, 25–45. https://doi.org/10.2307/2807954
- Prasetyoputra, P., Prasojo, A. P. S., Sitohang, M. Y., Rahadian, A. S., & Ghani, M. W. (2022). Socio-economic, demographic, and environmental determinants of under-five mortality in Indonesia: Insights from a national survey. *IOP Conference Series: Earth and Environmental Science*, 977, 012104. https://doi.org/10.1088/1755-1315/977/1/012104
- Schellekens, J. (2021). Maternal education and infant mortality decline: The evidence from Indonesia, 1980–2015. *Demographic Research*, 45, 807–824. https://doi.org/10.4054/DemRes.2021.45.24
