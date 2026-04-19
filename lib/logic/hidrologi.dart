import 'dart:math';

// ── Model hasil identifikasi ──────────────────────────────────────────────────
class HasilIdentifikasi {
  final String nama;
  final bool memenuhi;
  final String syaratCs;
  final String syaratCk;
  final double csAktual;
  final double ckAktual;
  final double? csTeori;
  final double? ckTeori;
  final String catatan;

  const HasilIdentifikasi({
    required this.nama,
    required this.memenuhi,
    required this.syaratCs,
    required this.syaratCk,
    required this.csAktual,
    required this.ckAktual,
    this.csTeori,
    this.ckTeori,
    required this.catatan,
  });
}

// ── Kelas utama ───────────────────────────────────────────────────────────────
class Hidrologi {
  static void _validasi(List<double> data) {
    if (data.isEmpty) throw ArgumentError('Data tidak boleh kosong.');
    if (data.length < 2) throw ArgumentError('Data minimal 2 nilai.');
  }

  static int jumlahData(List<double> data) {
    _validasi(data);
    return data.length;
  }

  static double rataRata(List<double> data) {
    _validasi(data);
    return data.reduce((a, b) => a + b) / data.length;
  }

  static double standarDeviasi(List<double> data) {
    _validasi(data);
    double mean = rataRata(data);
    double sum = data
        .map((x) => pow(x - mean, 2).toDouble())
        .reduce((a, b) => a + b);
    return sqrt(sum / (data.length - 1));
  }

  static double koefVariasi(List<double> data) {
    _validasi(data);
    double mean = rataRata(data);
    if (mean == 0) throw ArgumentError('Rata-rata tidak boleh nol untuk Cv.');
    return standarDeviasi(data) / mean;
  }

  static double skewness(List<double> data) {
    _validasi(data);
    int n = data.length;
    if (n < 3) throw ArgumentError('Data minimal 3 nilai untuk Cs.');
    double mean = rataRata(data);
    double sd = standarDeviasi(data);
    if (sd == 0) throw ArgumentError('Standar deviasi nol, Cs tidak terdefinisi.');
    double sum = data
        .map((x) => pow((x - mean) / sd, 3).toDouble())
        .reduce((a, b) => a + b);
    return (n / ((n - 1.0) * (n - 2.0))) * sum;
  }

  static double kurtosis(List<double> data) {
    _validasi(data);
    int n = data.length;
    double mean = rataRata(data);
    double sd = standarDeviasi(data);
    if (sd == 0) throw ArgumentError('Standar deviasi nol, Ck tidak terdefinisi.');
    double sum = data
        .map((x) => pow((x - mean) / sd, 4).toDouble())
        .reduce((a, b) => a + b);
    return sum / n;
  }

  static Map<String, double> hitungSemua(List<double> data) {
    return {
      'n': jumlahData(data).toDouble(),
      'mean': rataRata(data),
      'sd': standarDeviasi(data),
      'cv': koefVariasi(data),
      'cs': skewness(data),
      'ck': kurtosis(data),
    };
  }

  // ── Identifikasi Sebaran Frekuensi ─────────────────────────────────────────
  /// Cs & Ck teoritis dihitung berdasarkan kriteria statistik distribusi.
  /// Toleransi mengacu pada pedoman SNI / buku Soewarno (Hidrologi).
  static List<HasilIdentifikasi> identifikasiSebaran(List<double> data) {
    final p = hitungSemua(data);
    final cs = p['cs']!;
    final ck = p['ck']!;
    final cv = p['cv']!;

    // Nilai teoritis Log Normal  (rumus eksakta)
    // Cs_LN  = Cv³ + 3·Cv
    // Ck_LN  = Cv⁸ + 6·Cv⁶ + 15·Cv⁴ + 16·Cv² + 3
    final csLN = pow(cv, 3).toDouble() + 3 * cv;
    final ckLN = pow(cv, 8).toDouble() +
        6 * pow(cv, 6).toDouble() +
        15 * pow(cv, 4).toDouble() +
        16 * pow(cv, 2).toDouble() +
        3;

    // Toleransi
    const tolCs = 0.40;
    const tolCk = 0.50;

    return [
      // ── Normal ────────────────────────────────────────────────────────────
      HasilIdentifikasi(
        nama: 'Normal',
        memenuhi: cs.abs() <= tolCs && (ck - 3.0).abs() <= tolCk,
        syaratCs: 'Cs ≈ 0  (|Cs| ≤ 0.40)',
        syaratCk: 'Ck ≈ 3  (|Ck−3| ≤ 0.50)',
        csAktual: cs,
        ckAktual: ck,
        csTeori: 0.0,
        ckTeori: 3.0,
        catatan: 'Distribusi simetris. Cocok bila data tidak menceng.',
      ),

      // ── Log Normal ────────────────────────────────────────────────────────
      HasilIdentifikasi(
        nama: 'Log Normal',
        memenuhi: (cs - csLN).abs() <= tolCs && (ck - ckLN).abs() <= tolCk * 2,
        syaratCs: 'Cs = Cv³+3Cv  (≈ ${csLN.toStringAsFixed(3)})',
        syaratCk: 'Ck = f(Cv)    (≈ ${ckLN.toStringAsFixed(3)})',
        csAktual: cs,
        ckAktual: ck,
        csTeori: csLN,
        ckTeori: ckLN,
        catatan: 'Log transformasi data berdistribusi Normal.',
      ),

      // ── Gumbel ────────────────────────────────────────────────────────────
      HasilIdentifikasi(
        nama: 'Gumbel (Tipe I)',
        memenuhi: (cs - 1.14).abs() <= tolCs && (ck - 5.4).abs() <= 0.75,
        syaratCs: 'Cs ≈ 1.14  (|Cs−1.14| ≤ 0.40)',
        syaratCk: 'Ck ≈ 5.40  (|Ck−5.40| ≤ 0.75)',
        csAktual: cs,
        ckAktual: ck,
        csTeori: 1.14,
        ckTeori: 5.40,
        catatan: 'Distribusi nilai ekstrem. Umum untuk debit banjir tahunan.',
      ),

      // ── Log Pearson III ───────────────────────────────────────────────────
      HasilIdentifikasi(
        nama: 'Log Pearson III',
        // LP3 selalu bisa diterapkan; tidak memenuhi hanya jika Cs = 0
        // (karena LP3 menjadi Log Normal ketika Cs→0)
        memenuhi: cs.abs() > 0.05,
        syaratCs: 'Cs ≠ 0  (fleksibel)',
        syaratCk: 'Ck bebas (fleksibel)',
        csAktual: cs,
        ckAktual: ck,
        catatan: 'Distribusi paling umum di hidrologi Indonesia (SNI 2415).',
      ),
    ];
  }
}