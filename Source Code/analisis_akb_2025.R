# ==============================================================================
# TUGAS MINI PROJECT PEMROGRAMAN STATISTIKA (STA2561)
# Analisis Faktor-Faktor yang Berasosiasi dengan Angka Kematian Bayi di Indonesia
# Tahun 2025 Menggunakan Regresi Linier Berganda: Implementasi dan Perbandingan
# Sweep Operator, Dekomposisi Cholesky, dan Ordinary Least Squares (OLS)
# ==============================================================================

# ==============================================================================
# 0. KONFIGURASI AWAL (LIBRARY & PATH DATA)
# ==============================================================================
library(readxl)
library(writexl)
library(car)
library(lmtest)
library(dplyr)
library(tidyr)
library(ggplot2)
library(corrplot)

# Path relatif terhadap folder utama repositori.
# Pastikan working directory (getwd()) mengarah ke folder utama repositori.
path_data  <- file.path("Data", "Dataset Tugas Pemrograman Kelompok 2.xlsx")
sheet_data <- "Sheet1 (2)"
path_clean <- file.path("Data", "data_clean.xlsx")


# ==============================================================================
# 1. JENIS DAN PENDEKATAN PENELITIAN
# ==============================================================================
# Penelitian kuantitatif dengan pendekatan regresi linier berganda (OLS) pada
# data tingkat kabupaten/kota di Indonesia tahun 2025, disertai implementasi
# dan perbandingan metode Sweep Operator, dekomposisi Cholesky, dan OLS.


# ==============================================================================
# 2. TAHAPAN ANALISIS DATA
# ==============================================================================

# ------------------------------------------------------------------------------
# 2.a Prapemrosesan Data (Data Wrangling)
# ------------------------------------------------------------------------------
# Pemilihan variabel berdasarkan kerangka Mosley dan Chen serta ketersediaan data
kolom_dipilih <- c(
  "Nama_Wilayah", "AKB", "P0", "RLS_P",
  "Melahirkan_Dini", "Sanitasi", "PoU", "Pengeluaran"
)
variabel_num  <- kolom_dipilih[-1]

# Pembacaan data & pemeriksaan struktur awal
data_mentah <- read_excel(path_data, sheet = sheet_data)
data        <- as.data.frame(data_mentah)

stopifnot(all(kolom_dipilih %in% names(data)))
data <- data[, kolom_dipilih]

cat("=== 2.a.1 EKSPLORASI STRUKTUR DATA AWAL ===\n")
cat("Dimensi awal:", nrow(data), "x", ncol(data), "\n")
print(names(data))
print(head(data))
print(tail(data))
str(data)
print(summary(data))

# Pembersihan format teks & konversi tipe data pada Sanitasi
data$Sanitasi <- trimws(data$Sanitasi)
cat("\n=== 2.a.2 NILAI NON-NUMERIK PADA KOLOM SANITASI ===\n")
print(data[is.na(suppressWarnings(as.numeric(data$Sanitasi))), c("Nama_Wilayah", "Sanitasi")])

data$Sanitasi <- gsub("^-+$", "", data$Sanitasi)
data$Sanitasi <- as.numeric(data$Sanitasi)
str(data)

# Identifikasi & penanganan nilai hilang (missing value / NA)
cat("\n=== 2.a.3 PEMERIKSAAN MISSING VALUE (NA) ===\n")
cat("Total NA:", sum(is.na(data)), "\n")
print(colSums(is.na(data)))
print(data[is.na(data$Sanitasi), ])

data_clean <- na.omit(data)
cat("Dimensi setelah hapus NA:", nrow(data_clean), "x", ncol(data_clean), "\n")

# Pemeriksaan duplikasi data
cat("\n=== 2.a.4 PEMERIKSAAN DUPLIKASI ===\n")
cat("Duplikasi baris penuh :", sum(duplicated(data_clean)), "\n")
cat("Duplikasi Nama_Wilayah:", sum(duplicated(data_clean$Nama_Wilayah)), "\n")
data_clean <- unique(data_clean)

# Ringkasan akhir & penyimpanan data bersih
cat("\n=== 2.a.5 RINGKASAN DATA BERSIH ===\n")
str(data_clean)
print(summary(data_clean))
write_xlsx(data_clean, path_clean)
cat("Data bersih disimpan ke:", path_clean, "\n")

# Opsional: samakan skala Melahirkan_Dini (proporsi 0-1) ke persen (0-100) bila diperlukan
# data_clean$Melahirkan_Dini <- data_clean$Melahirkan_Dini * 100


# ------------------------------------------------------------------------------
# 2.b Exploratory Data Analysis (EDA)
# ------------------------------------------------------------------------------
# Memilih variabel numerik dari data bersih
data_num   <- data_clean %>% dplyr::select(all_of(variabel_num))
variabel_x <- setdiff(variabel_num, "AKB")

# 2.b.1 Statistik Deskriptif (Ringkasan, Rata-rata, dan Standar Deviasi)
cat("\n=== 2.b.1 STATISTIK DESKRIPTIF ===\n")
print(summary(data_num))

stat_mean_sd <- sapply(data_num, function(x) {
  c(
    Mean = mean(x),
    SD   = sd(x)
  )
})
cat("\nRata-rata dan Standar Deviasi:\n")
print(round(stat_mean_sd, 4))

# 2.b.2 Visualisasi Distribusi Variabel Penelitian (Histogram)
p_hist <- data_num %>%
  pivot_longer(
    cols      = everything(),
    names_to  = "Variabel",
    values_to = "Nilai"
  ) %>%
  ggplot(aes(x = Nilai)) +
  geom_histogram(
    bins  = 25,
    fill  = "skyblue",
    color = "white"
  ) +
  facet_wrap(~ Variabel, scales = "free") +
  theme_minimal() +
  labs(
    title = "Distribusi Variabel Penelitian",
    x     = "Nilai",
    y     = "Frekuensi"
  )
print(p_hist)

# 2.b.3 Scatterplot Variabel Penjelas terhadap AKB
p_scatter <- data_clean %>%
  pivot_longer(
    cols      = all_of(variabel_x),
    names_to  = "Variabel",
    values_to = "Nilai"
  ) %>%
  ggplot(aes(x = Nilai, y = AKB)) +
  geom_point(alpha = 0.6) +
  geom_smooth(
    method = "lm",
    se     = TRUE,
    color  = "red"
  ) +
  facet_wrap(~ Variabel, scales = "free_x") +
  theme_minimal() +
  labs(
    title = "Hubungan Variabel Penjelas dengan Angka Kematian Bayi",
    x     = "Variabel Penjelas",
    y     = "Angka Kematian Bayi (AKB)"
  )
print(p_scatter)

# 2.b.4 Matriks Korelasi & Visualisasi Corrplot
cat("\n=== 2.b.4 MATRIKS KORELASI ===\n")
cor_matrix <- cor(data_num)
print(round(cor_matrix, 4))

corrplot(
  cor_matrix,
  method      = "color",
  type        = "upper",
  addCoef.col = "black",
  tl.col      = "black",
  diag        = FALSE,
  title       = "Matriks Korelasi Variabel Penelitian",
  mar         = c(0, 0, 2, 0)
)
par(mar = c(5, 4, 4, 2) + 0.1)  # Reset margin agar plot base R berikutnya normal

# 2.b.5 Pemeriksaan Kemencengan Distribusi (Skewness) — Fisher-Pearson (G1)
skew_g1 <- function(x) {
  x <- na.omit(x)
  n <- length(x)
  (n / ((n - 1) * (n - 2))) * sum(((x - mean(x)) / sd(x))^3)
}

cat("\n=== 2.b.5 NILAI SKEWNESS ===\n")
tabel_skew <- data.frame(
  Variabel  = variabel_num,
  Skewness  = round(sapply(data_clean[variabel_num], skew_g1), 4),
  row.names = NULL
)
print(tabel_skew, row.names = FALSE)

# 2.b.6 Deteksi Awal Potensi Pencilan (Outlier) — Inspeksi tanpa Langsung Dihapus
par(mfrow = c(2, 4))
for (v in variabel_num) {
  boxplot(data_clean[[v]], main = paste("Boxplot", v))
}
par(mfrow = c(1, 1))

cat("\n=== 2.b.6 DETEKSI CALON OUTLIER (METODE IQR) ===\n")
flag_outlier           <- matrix(FALSE, nrow = nrow(data_clean), ncol = length(variabel_num))
colnames(flag_outlier) <- variabel_num

for (k in seq_along(variabel_num)) {
  v           <- variabel_num[k]
  x           <- data_clean[[v]]
  Q1          <- quantile(x, 0.25, na.rm = TRUE)
  Q3          <- quantile(x, 0.75, na.rm = TRUE)
  IQR_val     <- Q3 - Q1
  batas_bawah <- Q1 - 1.5 * IQR_val
  batas_atas  <- Q3 + 1.5 * IQR_val
  kondisi     <- (x < batas_bawah | x > batas_atas)
  flag_outlier[, k] <- !is.na(kondisi) & kondisi
  
  cat(sprintf(
    "%-16s | Batas: [%8.2f, %9.2f] | Calon outlier: %2d\n",
    v, batas_bawah, batas_atas, sum(flag_outlier[, k])
  ))
}

jml_wilayah_outlier <- sum(rowSums(flag_outlier) > 0)
cat(sprintf(
  "Total wilayah calon outlier (>= 1 variabel): %d dari %d (%.2f%%)\n",
  jml_wilayah_outlier, nrow(data_clean),
  100 * jml_wilayah_outlier / nrow(data_clean)
))


# ------------------------------------------------------------------------------
# 2.c Pemodelan Awal dan Uji Asumsi Klasik
# ------------------------------------------------------------------------------
model <- lm(
  AKB ~ P0 + RLS_P + Melahirkan_Dini + Sanitasi + PoU + Pengeluaran,
  data = data_clean
)

cat("\n=== 2.c RINGKASAN MODEL OLS AWAL (AKB) ===\n")
print(summary(model))

resid_ols  <- residuals(model)
fitted_ols <- fitted(model)
sqrt_abs   <- sqrt(abs(rstandard(model)))

# Uji Normalitas Residual (Shapiro-Wilk, Histogram, Normal Q-Q Plot)
cat("\n=== 2.c.1 UJI NORMALITAS (OLS AWAL) ===\n")
print(shapiro.test(resid_ols))

par(mfrow = c(1, 2))
h_awal      <- hist(resid_ols, breaks = 25, plot = FALSE)
x_grid_awal <- seq(min(h_awal$breaks), max(h_awal$breaks), length.out = 300)
y_norm_awal <- dnorm(x_grid_awal, mean = mean(resid_ols), sd = sd(resid_ols))
y_max_awal  <- max(h_awal$density, y_norm_awal) * 1.15

plot(
  h_awal,
  freq   = FALSE,
  col    = adjustcolor("steelblue", alpha.f = 0.7),
  border = "white",
  ylim   = c(0, y_max_awal),
  main   = "Histogram Residual\nOLS Awal (AKB)",
  xlab   = "Residual",
  ylab   = "Densitas"
)
lines(x_grid_awal, y_norm_awal, col = "red", lwd = 2)
legend("topright", legend = "Kurva Normal", col = "red", lwd = 2, bty = "n")

qqnorm(
  resid_ols,
  main = "Normal Q-Q Plot Residual\nOLS Awal (AKB)",
  xlab = "Kuantil Teoritis",
  ylab = "Kuantil Sampel",
  pch  = 16,
  cex  = 0.6,
  col  = adjustcolor("steelblue", alpha.f = 0.7)
)
qqline(resid_ols, col = "red", lwd = 2)
par(mfrow = c(1, 1))

# Uji Non-Multikolinearitas (VIF & Tolerance)
cat("\n=== 2.c.2 UJI MULTIKOLINEARITAS (OLS AWAL) ===\n")
vif_val <- vif(model)
print(data.frame(VIF = vif_val, Tolerance = 1 / vif_val))

# Uji Homoskedastisitas (Breusch-Pagan, Residual vs Fitted, Scale-Location)
cat("\n=== 2.c.3 UJI HETEROSKEDASTISITAS (OLS AWAL) ===\n")
print(bptest(model))

par(mfrow = c(1, 2))
plot(
  fitted_ols, resid_ols,
  main = "Residual vs Fitted Values\nOLS Awal (AKB)",
  xlab = "Fitted Values (AKB Prediksi)",
  ylab = "Residual",
  pch  = 16,
  cex  = 0.6,
  col  = adjustcolor("steelblue", alpha.f = 0.65)
)
abline(h = 0, col = "gray40", lty = 2, lwd = 1.5)
lines(lowess(fitted_ols, resid_ols), col = "red", lwd = 2)
legend(
  "topleft",
  legend = c("Tren LOWESS", "Garis y = 0"),
  col    = c("red", "gray40"),
  lty    = c(1, 2),
  lwd    = c(2, 1.5),
  bty    = "n",
  cex    = 0.85
)

plot(
  fitted_ols, sqrt_abs,
  main = "Scale-Location Plot\nOLS Awal (AKB)",
  xlab = "Fitted Values (AKB Prediksi)",
  ylab = expression(sqrt("|Standardized Residual|")),
  pch  = 16,
  cex  = 0.6,
  col  = adjustcolor("steelblue", alpha.f = 0.65)
)
lines(lowess(fitted_ols, sqrt_abs), col = "red", lwd = 2)
legend(
  "topleft",
  legend = "Tren LOWESS",
  col    = "red",
  lwd    = 2,
  bty    = "n",
  cex    = 0.85
)
par(mfrow = c(1, 1))

# Uji Linearitas Bentuk Fungsional (Ramsey RESET)
cat("\n=== 2.c.4 UJI LINEARITAS (OLS AWAL) ===\n")
print(resettest(model, power = 2, type = "fitted"))
print(resettest(model, power = 2:3, type = "fitted"))

# Plot Diagnostik Bawaan R
par(mfrow = c(2, 2))
plot(model)
par(mfrow = c(1, 1))


# ------------------------------------------------------------------------------
# 2.d Transformasi Variabel dan Uji Ulang Asumsi Klasik
# ------------------------------------------------------------------------------
# Pembentukan dataset transformasi: 1/AKB dan ln(P0, PoU, Pengeluaran)
# (Di R, fungsi log() menghitung logaritma natural / ln)
df_trans <- data.frame(
  inv_AKB         = 1 / data_clean$AKB,
  ln_P0           = log(data_clean$P0),
  RLS_P           = data_clean$RLS_P,
  Melahirkan_Dini = data_clean$Melahirkan_Dini,
  Sanitasi        = data_clean$Sanitasi,
  ln_PoU          = log(data_clean$PoU),
  ln_Pengeluaran  = log(data_clean$Pengeluaran)
)

# Pastikan seluruh baris bernilai hingga (tanpa NA/NaN/Inf)
idx_valid <- apply(df_trans, 1, function(r) all(is.finite(r)))
if (!all(idx_valid)) {
  message("Baris tidak valid dibuang: ", sum(!idx_valid))
  df_trans <- df_trans[idx_valid, ]
}

formula_model <- inv_AKB ~ ln_P0 + RLS_P + Melahirkan_Dini + Sanitasi + ln_PoU + ln_Pengeluaran
model_inv_log <- lm(formula_model, data = df_trans)
r_new         <- residuals(model_inv_log)

# Uji ulang Normalitas Residual
cat("\n=== 2.d.1 UJI NORMALITAS (MODEL TRANSFORMASI) ===\n")
print(shapiro.test(r_new))

par(mfrow = c(1, 2))
h_new      <- hist(r_new, breaks = 25, plot = FALSE)
x_grid_new <- seq(min(h_new$breaks), max(h_new$breaks), length.out = 300)
y_norm_new <- dnorm(x_grid_new, mean = mean(r_new), sd = sd(r_new))
y_max_new  <- max(h_new$density, y_norm_new) * 1.15

plot(
  h_new,
  freq   = FALSE,
  col    = adjustcolor("steelblue", alpha.f = 0.7),
  border = "white",
  ylim   = c(0, y_max_new),
  main   = "Histogram Residual\nModel Transformasi (1/AKB)",
  xlab   = "Residual (skala 1/AKB)",
  ylab   = "Densitas"
)
lines(x_grid_new, y_norm_new, col = "red", lwd = 2)
legend("topright", legend = "Kurva Normal", col = "red", lwd = 2, bty = "n")

qqnorm(
  r_new,
  main = "Normal Q-Q Plot Residual\nModel Transformasi (1/AKB)",
  xlab = "Kuantil Teoritis",
  ylab = "Kuantil Sampel",
  pch  = 16,
  cex  = 0.6,
  col  = adjustcolor("steelblue", alpha.f = 0.7)
)
qqline(r_new, col = "red", lwd = 2)
par(mfrow = c(1, 1))

# Uji ulang Non-Multikolinearitas
cat("\n=== 2.d.2 UJI MULTIKOLINEARITAS (MODEL TRANSFORMASI) ===\n")
vif_new <- vif(model_inv_log)
print(data.frame(VIF = vif_new, Tolerance = 1 / vif_new))

# Uji ulang Homoskedastisitas
cat("\n=== 2.d.3 UJI HETEROSKEDASTISITAS (MODEL TRANSFORMASI) ===\n")
print(bptest(model_inv_log))

# Uji ulang Linearitas
cat("\n=== 2.d.4 UJI LINEARITAS (MODEL TRANSFORMASI) ===\n")
print(resettest(model_inv_log, power = 2:3, type = "fitted"))


# ==============================================================================
# 3. UJI SIGNIFIKANSI DAN INTERPRETASI HASIL (MODEL TERPILIH)
# ==============================================================================
smry_model <- summary(model_inv_log)
print(smry_model)

# ------------------------------------------------------------------------------
# 3.a Uji Simultan (Uji F), R-squared, dan Adjusted R-squared
# ------------------------------------------------------------------------------
fstat    <- smry_model$fstatistic
f_hitung <- unname(fstat["value"])
df1      <- unname(fstat["numdf"])
df2      <- unname(fstat["dendf"])
f_tabel  <- qf(0.95, df1 = df1, df2 = df2)
p_f      <- pf(f_hitung, df1 = df1, df2 = df2, lower.tail = FALSE)

cat("\n=== 3.a UJI SIMULTAN (UJI F) & KELAYAKAN MODEL ===\n")
cat(sprintf("F-hitung           : %.4f (df1 = %d, df2 = %d)\n", f_hitung, df1, df2))
cat(sprintf("F-tabel (alpha=5%%) : %.4f\n", f_tabel))
cat("p-value            :", format.pval(p_f, eps = 2.2e-16), "\n")
cat("Keputusan          :", ifelse(f_hitung > f_tabel & p_f < 0.05, "Tolak H0 (Signifikan simultan)", "Gagal Tolak H0"), "\n")
cat(sprintf("Multiple R-squared : %.4f (%.2f%%)\n", smry_model$r.squared, 100 * smry_model$r.squared))
cat(sprintf("Adjusted R-squared : %.4f (%.2f%%)\n", smry_model$adj.r.squared, 100 * smry_model$adj.r.squared))
cat(sprintf("Residual Std. Error: %.5f (df = %d)\n", smry_model$sigma, df2))

# ------------------------------------------------------------------------------
# 3.b Uji Parsial (Uji t Dua Arah, alpha = 0,05)
# ------------------------------------------------------------------------------
t_tabel  <- qt(0.975, df = df2)
koef_mat <- smry_model$coefficients

tabel_uji_t <- data.frame(
  Parameter = rownames(koef_mat),
  Estimate  = unname(koef_mat[, "Estimate"]),
  Std_Error = unname(koef_mat[, "Std. Error"]),
  t_hitung  = unname(koef_mat[, "t value"]),
  p_value   = unname(koef_mat[, "Pr(>|t|)"]),
  Keputusan = ifelse(
    abs(unname(koef_mat[, "t value"])) > t_tabel & unname(koef_mat[, "Pr(>|t|)"]) < 0.05,
    "Tolak H0 (Signifikan)",
    "Gagal Tolak H0"
  )
)

cat("\n=== 3.b UJI PARSIAL (UJI t DUA ARAH, alpha = 5%) ===\n")
cat(sprintf("t-tabel (alpha/2 = 0,025; df = %d): %.4f\n", df2, t_tabel))
print(tabel_uji_t, row.names = FALSE)

# ------------------------------------------------------------------------------
# 3.c Ringkasan Arah dan Besaran Efek untuk Interpretasi (Skala 1/AKB)
# ------------------------------------------------------------------------------
est_val <- unname(koef_mat[, "Estimate"])
is_int  <- rownames(koef_mat) == "(Intercept)"
is_log  <- rownames(koef_mat) %in% c("ln_P0", "ln_PoU", "ln_Pengeluaran")

tabel_interpretasi <- data.frame(
  Parameter       = rownames(koef_mat),
  Koefisien       = round(est_val, 6),
  Satuan_Ubah     = ifelse(is_int, "-", ifelse(is_log, "Per +1% prediktor", "Per +1 satuan prediktor")),
  Efek_1_per_AKB  = ifelse(is_int, NA_real_, ifelse(is_log, est_val / 100, est_val)),
  Arah_ke_AKB     = ifelse(
    is_int, "Konstanta matematis",
    ifelse(est_val > 0, "Turun (positif thd 1/AKB)", "Naik (negatif thd 1/AKB)")
  )
)

cat("\n=== 3.c RINGKASAN INTERPRETASI KOEFISIEN (CETERIS PARIBUS) ===\n")
print(tabel_interpretasi, row.names = FALSE)


# ==============================================================================
# 4. ESTIMASI REGRESI MENGGUNAKAN METODE SWEEP OPERATOR
# ==============================================================================

# ------------------------------------------------------------------------------
# 4.a Pembentukan Matriks Desain dan Matriks Augmented M ((p+1) x (p+1))
# ------------------------------------------------------------------------------
y_star     <- df_trans$inv_AKB
X_star     <- model.matrix(formula_model, data = df_trans)
nama_param <- colnames(X_star)

n <- nrow(X_star)
p <- ncol(X_star)  # p = 7 (1 intersep + 6 prediktor)
stopifnot(n > p)

XtX <- crossprod(X_star)          # p x p (7 x 7)
Xty <- crossprod(X_star, y_star)  # p x 1 (7 x 1)
yty <- crossprod(y_star)          # 1 x 1

M_star <- rbind(
  cbind(XtX, Xty),
  cbind(t(Xty), yty)
)
nama_aug         <- c(nama_param, "inv_AKB")
dimnames(M_star) <- list(nama_aug, nama_aug)

cat("\n========================================\n")
cat("4. ESTIMASI METODE SWEEP OPERATOR\n")
cat("========================================\n")
cat("Dimensi X*            :", n, "x", p, "\n")
cat("Dimensi M_star        :", nrow(M_star), "x", ncol(M_star), "\n")
cat("Condition number X*'X*:", kappa(XtX), "\n")

# ------------------------------------------------------------------------------
# 4.b Pelaksanaan Operasi Sweep pada Indeks Pivot k = 1 s.d. p
# ------------------------------------------------------------------------------
# Fungsi Sweep Operator (Konvensi Goodnight, 1979)
sweep_op <- function(A, k) {
  m <- nrow(A)
  if (k < 1 || k > m) {
    stop("Indeks pivot k di luar dimensi matriks.")
  }
  d <- A[k, k]
  if (abs(d) < .Machine$double.eps) {
    stop("Elemen pivot mendekati nol (matriks singular/hampir singular).")
  }
  
  B <- A
  for (i in seq_len(m)) {
    for (j in seq_len(m)) {
      if (i == k && j == k) {
        B[i, j] <- 1 / d
      } else if (i == k) {
        B[i, j] <- A[i, j] / d
      } else if (j == k) {
        B[i, j] <- -A[i, j] / d
      } else {
        B[i, j] <- A[i, j] - (A[i, k] * A[k, j]) / d
      }
    }
  }
  return(B)
}

# Sweep hanya pivot 1 s.d. 7 (baris/kolom respons ke-8 tidak di-sweep)
S <- M_star
for (k in seq_len(p)) {
  S <- sweep_op(S, k)
}

cat("\nMatriks akhir hasil Sweep S (8 x 8, 4 angka penting):\n")
print(signif(S, 4))

# ------------------------------------------------------------------------------
# 4.c Ekstraksi Vektor Dugaan Koefisien dan Nilai SSE
# ------------------------------------------------------------------------------
XtX_inv_swp <- S[1:p, 1:p, drop = FALSE]
beta_swp    <- as.numeric(S[1:p, p + 1])
sse_swp     <- as.numeric(S[p + 1, p + 1])

# ------------------------------------------------------------------------------
# 4.d Perhitungan Standard Error Koefisien dan Varians Galat (Sigma^2)
# ------------------------------------------------------------------------------
sigma2_swp <- sse_swp / (n - p)
se_swp     <- unname(sqrt(diag(sigma2_swp * XtX_inv_swp)))

hasil_sweep <- data.frame(
  Parameter = nama_param,
  Koefisien = round(beta_swp, 6),
  Std_Error = se_swp
)

cat("\nEstimasi Koefisien & Standard Error (Sweep):\n")
print(hasil_sweep, row.names = FALSE)
cat("\nSSE     :", sse_swp, "\n")
cat("Sigma^2 :", sigma2_swp, "\n")


# ==============================================================================
# 5. ESTIMASI REGRESI MENGGUNAKAN METODE DEKOMPOSISI CHOLESKY
# ==============================================================================
cat("\n========================================\n")
cat("5. ESTIMASI METODE DEKOMPOSISI CHOLESKY\n")
cat("========================================\n")

# ------------------------------------------------------------------------------
# 5.a Pembentukan Matriks X'X (p x p) dan Vektor X'y
# ------------------------------------------------------------------------------
# Menggunakan XtX (7 x 7), Xty (7 x 1), dan yty (1 x 1) dari data transformasi
cat("Dimensi X*'X*:", nrow(XtX), "x", ncol(XtX), "\n")
cat("Dimensi X*'y*:", nrow(Xty), "x", ncol(Xty), "\n")

# ------------------------------------------------------------------------------
# 5.b Faktorisasi X*'X* = L L'
# ------------------------------------------------------------------------------
cholesky_manual <- function(A) {
  m <- nrow(A)
  L <- matrix(0, nrow = m, ncol = m)
  
  for (i in seq_len(m)) {
    for (j in seq_len(i)) {
      s <- if (j > 1) sum(L[i, 1:(j - 1)] * L[j, 1:(j - 1)]) else 0
      if (i == j) {
        val <- A[i, i] - s
        if (val <= 0) {
          stop("Matriks tidak definit positif (dekomposisi Cholesky gagal).")
        }
        L[i, j] <- sqrt(val)
      } else {
        L[i, j] <- (A[i, j] - s) / L[j, j]
      }
    }
  }
  return(L)
}

L           <- cholesky_manual(XtX)
dimnames(L) <- list(nama_param, nama_param)

cat("\nMatriks segitiga bawah L (7 x 7, 4 angka penting):\n")
print(signif(L, 4))

# ------------------------------------------------------------------------------
# 5.c Substitusi Maju (L z = X*'y*) dan Substitusi Mundur (L' beta = z)
# ------------------------------------------------------------------------------
forward_sub <- function(L, b) {
  b <- as.numeric(b)
  m <- length(b)
  z <- numeric(m)
  
  for (i in seq_len(m)) {
    s <- if (i > 1) sum(L[i, 1:(i - 1)] * z[1:(i - 1)]) else 0
    z[i] <- (b[i] - s) / L[i, i]
  }
  return(z)
}

backward_sub <- function(U, b) {
  b <- as.numeric(b)
  m <- length(b)
  x <- numeric(m)
  
  for (i in seq(m, 1, by = -1)) {
    s <- if (i < m) sum(U[i, (i + 1):m] * x[(i + 1):m]) else 0
    x[i] <- (b[i] - s) / U[i, i]
  }
  return(x)
}

z         <- forward_sub(L, Xty)
names(z)  <- nama_param
beta_chol <- backward_sub(t(L), z)

cat("\nVektor z (hasil substitusi maju L z = X*'y*):\n")
print(z)

# ------------------------------------------------------------------------------
# 5.d Perhitungan SSE (y*'y* - z'z), Standard Error, dan Varians Galat (Sigma^2)
# ------------------------------------------------------------------------------
L_inv        <- forwardsolve(L, diag(p))
XtX_inv_chol <- crossprod(L_inv)
sse_chol     <- as.numeric(yty - crossprod(z))
sigma2_chol  <- sse_chol / (n - p)
se_chol      <- unname(sqrt(diag(sigma2_chol * XtX_inv_chol)))

hasil_chol <- data.frame(
  Parameter = nama_param,
  Koefisien = round(beta_chol, 6),
  Std_Error = se_chol
)

cat("\nEstimasi Koefisien & Standard Error (Cholesky):\n")
print(hasil_chol, row.names = FALSE)
cat("\nSSE     :", sse_chol, "\n")
cat("Sigma^2 :", sigma2_chol, "\n")


# ==============================================================================
# 6. EVALUASI DAN PERBANDINGAN METODE ESTIMASI (SWEEP, CHOLESKY, & OLS)
# ==============================================================================
# Menggunakan objek OLS bawaan R (dekomposisi QR) dari model_inv_log
coef_lm   <- unname(coef(model_inv_log))
se_lm     <- unname(smry_model$coefficients[, "Std. Error"])
sse_lm    <- sum(residuals(model_inv_log)^2)
sigma2_lm <- sse_lm / (n - p)

tabel_koef <- data.frame(
  Parameter     = nama_param,
  Sweep         = round(beta_swp, 6),
  Cholesky      = round(beta_chol, 6),
  OLS_lm        = round(coef_lm, 6),
  Diff_Swp_OLS  = abs(beta_swp - coef_lm),
  Diff_Chol_OLS = abs(beta_chol - coef_lm),
  Diff_Swp_Chol = abs(beta_swp - beta_chol)
)

tabel_se <- data.frame(
  Parameter     = nama_param,
  SE_Sweep      = se_swp,
  SE_Cholesky   = se_chol,
  SE_OLS_lm     = se_lm,
  Diff_Swp_OLS  = abs(se_swp - se_lm),
  Diff_Chol_OLS = abs(se_chol - se_lm),
  Diff_Swp_Chol = abs(se_swp - se_chol)
)

tabel_sse <- data.frame(
  Metode          = c("Sweep", "Cholesky", "OLS (lm)"),
  SSE             = c(sse_swp, sse_chol, sse_lm),
  Sigma2          = c(sigma2_swp, sigma2_chol, sigma2_lm),
  Diff_SSE_vs_OLS = c(abs(sse_swp - sse_lm), abs(sse_chol - sse_lm), 0)
)

cat("\n========================================\n")
cat("6. PERBANDINGAN SWEEP, CHOLESKY, & OLS\n")
cat("========================================\n")
cat("--- Perbandingan Koefisien (Skala 1/AKB) ---\n")
print(tabel_koef, row.names = FALSE)

cat("\n--- Perbandingan Standard Error ---\n")
print(tabel_se, row.names = FALSE)

cat("\n--- Perbandingan SSE & Varians Galat (Sigma^2) ---\n")
print(tabel_sse, row.names = FALSE)