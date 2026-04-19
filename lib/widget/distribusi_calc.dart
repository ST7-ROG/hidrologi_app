import 'dart:math';

// ── Model fleksibel per distribusi ────────────────────────────────────────────
class BarisTabel {
  final int kalaUlang;
  final List<double> nilai;
  const BarisTabel({required this.kalaUlang, required this.nilai});
}

class HasilPerhitunganDistribusi {
  final String namaDistribusi;
  final String rumus;
  final Map<String, double> parameter;
  final List<String> langkah;
  final List<String> kolomTabel;   // header kolom (selain No & Kala Ulang)
  final List<BarisTabel> tabel;
  final int indexHasil;            // index kolom Xᴛ akhir untuk highlight

  const HasilPerhitunganDistribusi({
    required this.namaDistribusi,
    required this.rumus,
    required this.parameter,
    required this.langkah,
    required this.kolomTabel,
    required this.tabel,
    required this.indexHasil,
  });
}

// ── Kelas perhitungan ─────────────────────────────────────────────────────────
class DistribusiCalc {
  static const List<int> returnPeriods = [2, 5, 10, 25, 50, 100];

  // ── Nilai k distribusi Normal (z standard) ───────────────────────────────
  static const Map<int, double> _kNormal = {
    2: 0.000,
    5: 0.840,
    10: 1.280,
    25: 1.710,
    50: 2.054,
    100: 2.326,
  };

  // ── Helper statistik ──────────────────────────────────────────────────────
  static double _mean(List<double> d) =>
      d.reduce((a, b) => a + b) / d.length;

  static double _sd(List<double> d) {
    final m = _mean(d);
    final sum = d
        .map((x) => pow(x - m, 2).toDouble())
        .reduce((a, b) => a + b);
    return sqrt(sum / (d.length - 1));
  }

  static double _cs(List<double> d) {
    final n = d.length;
    final m = _mean(d);
    final s = _sd(d);
    if (s == 0) return 0;
    final sum = d
        .map((x) => pow((x - m) / s, 3).toDouble())
        .reduce((a, b) => a + b);
    return (n / ((n - 1.0) * (n - 2.0))) * sum;
  }

  // ── DISTRIBUSI NORMAL ─────────────────────────────────────────────────────
  // Rumus: Xᴛ = X̄ + Kᴛ · S
  // Kolom : X̄ | Kᴛ | S | Xᴛ (mm)
  static HasilPerhitunganDistribusi hitungNormal(List<double> data) {
    final mean = _mean(data);
    final sd = _sd(data);

    final tabel = returnPeriods.map((t) {
      final k = _kNormal[t]!;
      final xT = mean + k * sd;
      return BarisTabel(kalaUlang: t, nilai: [mean, k, sd, xT]);
    }).toList();

    return HasilPerhitunganDistribusi(
      namaDistribusi: 'Normal',
      rumus: 'Xᴛ = X̄ + Kᴛ · S',
      parameter: {'X̄': mean, 'S': sd},
      langkah: [
        'X̄  = ${mean.toStringAsFixed(4)}',
        'S   = ${sd.toStringAsFixed(4)}',
        'Kᴛ = nilai faktor frekuensi distribusi Normal (z-score)',
        'Xᴛ = X̄ + Kᴛ × S',
      ],
      kolomTabel: ['X̄', 'Kᴛ', 'S', 'Xᴛ (mm)'],
      tabel: tabel,
      indexHasil: 3,
    );
  }

  // ── DISTRIBUSI LOG NORMAL ─────────────────────────────────────────────────
  // Rumus: Yᴛ = Ȳ + Kᴛ · S  →  Xᴛ = 10^Yᴛ
  // Kolom : Ȳ | Kᴛ | S | Yᴛ | Xᴛ (mm)
  static HasilPerhitunganDistribusi hitungLogNormal(List<double> data) {
    final logData = data.map((x) => log(x) / ln10).toList();
    final meanY = _mean(logData);
    final sdY = _sd(logData);

    final tabel = returnPeriods.map((t) {
      final k = _kNormal[t]!;
      final yT = meanY + k * sdY;
      final xT = pow(10, yT).toDouble();
      return BarisTabel(kalaUlang: t, nilai: [meanY, k, sdY, yT, xT]);
    }).toList();

    return HasilPerhitunganDistribusi(
      namaDistribusi: 'Log Normal',
      rumus: 'Yᴛ = Ȳ + Kᴛ · S  →  Xᴛ = 10^Yᴛ',
      parameter: {'Ȳ (log₁₀)': meanY, 'S (log)': sdY},
      langkah: [
        'Y = log₁₀(X)  untuk setiap data',
        'Ȳ  = ${meanY.toStringAsFixed(4)}',
        'S   = ${sdY.toStringAsFixed(4)}',
        'Kᴛ = nilai faktor frekuensi Normal (sama dengan distribusi Normal)',
        'Yᴛ = Ȳ + Kᴛ × S',
        'Xᴛ = 10^Yᴛ',
      ],
      kolomTabel: ['Ȳ', 'Kᴛ', 'S', 'Yᴛ', 'Xᴛ (mm)'],
      tabel: tabel,
      indexHasil: 4,
    );
  }

  // ── DISTRIBUSI GUMBEL TIPE I ──────────────────────────────────────────────
  // Rumus: Xᴛ = X̄ + (S/Sn)(Yt − Yn)
  // Yt = −ln(−ln(1 − 1/T))
  // Kolom : Yn | Sn | Yt | S | X̄ | Xᴛ (mm)
  static HasilPerhitunganDistribusi hitungGumbel(List<double> data) {
    final n = data.length;
    final mean = _mean(data);
    final sd = _sd(data);

    final yn = _gumbelYn(n);
    final sn = _gumbelSn(n);
    final sSn = sd / sn; // S/Sn (faktor skala)

    final tabel = returnPeriods.map((t) {
      // Reduced variate Gumbel
      final yt = -log(-log(1 - 1 / t));
      final xT = mean + sSn * (yt - yn);
      return BarisTabel(kalaUlang: t, nilai: [yn, sn, yt, sd, mean, xT]);
    }).toList();

    return HasilPerhitunganDistribusi(
      namaDistribusi: 'Gumbel Tipe I',
      rumus: 'Xᴛ = X̄ + (S/Sn)(Yt − Yn)',
      parameter: {
        'X̄': mean,
        'S': sd,
        'Yn (n=$n)': yn,
        'Sn (n=$n)': sn,
        'S/Sn': sSn,
      },
      langkah: [
        'X̄    = ${mean.toStringAsFixed(4)}',
        'S     = ${sd.toStringAsFixed(4)}',
        'Yn   = ${yn.toStringAsFixed(4)}  (dari tabel Gumbel, n = $n)',
        'Sn   = ${sn.toStringAsFixed(4)}  (dari tabel Gumbel, n = $n)',
        'S/Sn = ${sSn.toStringAsFixed(4)}',
        'Yt    = −ln(−ln(1 − 1/T))  (reduced variate)',
        'Xᴛ   = X̄ + (S/Sn)(Yt − Yn)',
      ],
      kolomTabel: ['Yn', 'Sn', 'Yt', 'S', 'X̄', 'Xᴛ (mm)'],
      tabel: tabel,
      indexHasil: 5,
    );
  }

  // ── DISTRIBUSI LOG PEARSON III ────────────────────────────────────────────
  // Rumus: log Xᴛ = log x̄ + Kᴛ · S
  // Cs dihitung dari data log; Kᴛ dari tabel LP3
  // Kolom : log x̄ | Kᴛ | S | Log Xᴛ | Xᴛ (mm)
  static HasilPerhitunganDistribusi hitungLogPearson3(List<double> data) {
    final logData = data.map((x) => log(x) / ln10).toList();
    final meanY = _mean(logData);
    final sdY = _sd(logData);
    final csY = _cs(logData);

    final tabel = returnPeriods.map((t) {
      final k = _kLP3(csY, t);
      final logXT = meanY + k * sdY;
      final xT = pow(10, logXT).toDouble();
      return BarisTabel(kalaUlang: t, nilai: [meanY, k, sdY, logXT, xT]);
    }).toList();

    return HasilPerhitunganDistribusi(
      namaDistribusi: 'Log Pearson III',
      rumus: 'log Xᴛ = log x̄ + Kᴛ · S',
      parameter: {
        'log x̄': meanY,
        'S (log)': sdY,
        'Cs (log)': csY,
      },
      langkah: [
        'Y = log₁₀(X)  untuk setiap data',
        'log x̄ = ${meanY.toStringAsFixed(4)}',
        'S       = ${sdY.toStringAsFixed(4)}',
        'Cs      = ${csY.toStringAsFixed(6)}  (dari data log)',
        'Kᴛ     = interpolasi tabel LP3 berdasarkan Cs & T',
        'log Xᴛ = log x̄ + Kᴛ × S',
        'Xᴛ     = 10^(log Xᴛ)',
      ],
      kolomTabel: ['log x̄', 'Kᴛ', 'S', 'Log Xᴛ', 'Xᴛ (mm)'],
      tabel: tabel,
      indexHasil: 4,
    );
  }

  // ── Tabel Gumbel Yn (Soewarno 1995) ──────────────────────────────────────
  static double _gumbelYn(int n) {
    const table = <int, double>{
      10: 0.4952, 15: 0.5128, 20: 0.5236, 25: 0.5309, 30: 0.5362,
      35: 0.5403, 40: 0.5436, 45: 0.5463, 50: 0.5485, 55: 0.5504,
      60: 0.5521, 65: 0.5535, 70: 0.5548, 75: 0.5559, 80: 0.5569,
      85: 0.5578, 90: 0.5586, 95: 0.5593, 100: 0.5600,
    };
    return _interpolasiTabel(table, n, fallback: 0.5600);
  }

  // ── Tabel Gumbel Sn (Soewarno 1995) ──────────────────────────────────────
  static double _gumbelSn(int n) {
    const table = <int, double>{
      10: 0.9496, 15: 1.0206, 20: 1.0628, 25: 1.0915, 30: 1.1124,
      35: 1.1285, 40: 1.1413, 45: 1.1518, 50: 1.1607, 55: 1.1681,
      60: 1.1747, 65: 1.1803, 70: 1.1854, 75: 1.1898, 80: 1.1938,
      85: 1.1974, 90: 1.2007, 95: 1.2037, 100: 1.2065,
    };
    return _interpolasiTabel(table, n, fallback: 1.2065);
  }

  static double _interpolasiTabel(Map<int, double> table, int n,
      {required double fallback}) {
    final keys = table.keys.toList()..sort();
    if (n <= keys.first) return table[keys.first]!;
    if (n >= keys.last) return fallback;
    for (int i = 0; i < keys.length - 1; i++) {
      if (n >= keys[i] && n <= keys[i + 1]) {
        final lo = keys[i], hi = keys[i + 1];
        final ratio = (n - lo) / (hi - lo);
        return table[lo]! + ratio * (table[hi]! - table[lo]!);
      }
    }
    return fallback;
  }

  // ── Tabel k LP3 (Soewarno 1995 / SNI 2415) ───────────────────────────────
  // Baris = Cs, Kolom = T (kala ulang)
  static final Map<double, Map<int, double>> _tableLP3 = {
    3.0:  {2: -0.396, 5: 0.420, 10: 1.180, 25: 2.278, 50: 3.152, 100: 4.051},
    2.5:  {2: -0.360, 5: 0.518, 10: 1.250, 25: 2.262, 50: 3.048, 100: 3.845},
    2.0:  {2: -0.307, 5: 0.609, 10: 1.302, 25: 2.219, 50: 2.912, 100: 3.605},
    1.8:  {2: -0.282, 5: 0.643, 10: 1.318, 25: 2.193, 50: 2.848, 100: 3.499},
    1.6:  {2: -0.254, 5: 0.675, 10: 1.329, 25: 2.163, 50: 2.780, 100: 3.388},
    1.4:  {2: -0.225, 5: 0.705, 10: 1.337, 25: 2.128, 50: 2.706, 100: 3.271},
    1.2:  {2: -0.195, 5: 0.732, 10: 1.340, 25: 2.087, 50: 2.626, 100: 3.149},
    1.0:  {2: -0.164, 5: 0.758, 10: 1.340, 25: 2.043, 50: 2.542, 100: 3.022},
    0.9:  {2: -0.148, 5: 0.769, 10: 1.339, 25: 2.018, 50: 2.498, 100: 2.957},
    0.8:  {2: -0.132, 5: 0.780, 10: 1.336, 25: 1.993, 50: 2.453, 100: 2.891},
    0.6:  {2: -0.099, 5: 0.800, 10: 1.328, 25: 1.939, 50: 2.359, 100: 2.755},
    0.4:  {2: -0.066, 5: 0.816, 10: 1.317, 25: 1.880, 50: 2.261, 100: 2.615},
    0.2:  {2: -0.033, 5: 0.830, 10: 1.301, 25: 1.818, 50: 2.159, 100: 2.472},
    0.0:  {2:  0.000, 5: 0.842, 10: 1.282, 25: 1.751, 50: 2.054, 100: 2.326},
    -0.2:  {2:  0.033, 5: 0.850, 10: 1.258, 25: 1.680, 50: 1.945, 100: 2.178},
    -0.4:  {2:  0.066, 5: 0.855, 10: 1.231, 25: 1.606, 50: 1.834, 100: 2.029},
    -0.6:  {2:  0.099, 5: 0.857, 10: 1.200, 25: 1.528, 50: 1.720, 100: 1.880},
    -0.8:  {2:  0.132, 5: 0.856, 10: 1.166, 25: 1.448, 50: 1.606, 100: 1.733},
    -1.0:  {2:  0.164, 5: 0.852, 10: 1.128, 25: 1.366, 50: 1.492, 100: 1.588},
    -1.4:  {2:  0.225, 5: 0.833, 10: 1.041, 25: 1.198, 50: 1.267, 100: 1.318},
    -2.0:  {2:  0.307, 5: 0.777, 10: 0.895, 25: 0.959, 50: 0.980, 100: 0.990},
    -3.0:  {2:  0.396, 5: 0.636, 10: 0.660, 25: 0.666, 50: 0.666, 100: 0.667},
  };

  static double _kLP3(double cs, int t) {
    final keys = _tableLP3.keys.toList()..sort();
    // Clamp
    if (cs <= keys.first) return _tableLP3[keys.first]![t] ?? 0.0;
    if (cs >= keys.last) return _tableLP3[keys.last]![t] ?? 0.0;

    double lo = keys.first, hi = keys.last;
    for (int i = 0; i < keys.length - 1; i++) {
      if (cs >= keys[i] && cs <= keys[i + 1]) {
        lo = keys[i];
        hi = keys[i + 1];
        break;
      }
    }
    final ratio = (cs - lo) / (hi - lo);
    final kLo = _tableLP3[lo]![t] ?? 0.0;
    final kHi = _tableLP3[hi]![t] ?? 0.0;
    return kLo + ratio * (kHi - kLo);
  }

  // ── Dispatcher ───────────────────────────────────────────────────────────
  static HasilPerhitunganDistribusi? hitungUntuk(
      String namaDistribusi, List<double> data) {
    switch (namaDistribusi) {
      case 'Normal':
        return hitungNormal(data);
      case 'Log Normal':
        return hitungLogNormal(data);
      case 'Gumbel (Tipe I)':
        return hitungGumbel(data);
      case 'Log Pearson III':
        return hitungLogPearson3(data);
      default:
        return null;
    }
  }
}