import 'dart:math';

// ── Model ─────────────────────────────────────────────────────────────────────
class KelasChiKuadrat {
  final int no;
  final double batasBawah;
  final double batasAtas;
  final int oi;
  final double ei;
  final double chiNilai; // (Oi-Ei)²/Ei

  const KelasChiKuadrat({
    required this.no,
    required this.batasBawah,
    required this.batasAtas,
    required this.oi,
    required this.ei,
    required this.chiNilai,
  });
}

class HasilChiKuadrat {
  final String namaDistribusi;
  final int n;
  final int k;           // jumlah kelas
  final int dk;          // derajat kebebasan
  final double chiHitung;
  final double chiKritis; // α = 5%
  final bool diterima;
  final List<KelasChiKuadrat> kelas;

  const HasilChiKuadrat({
    required this.namaDistribusi,
    required this.n,
    required this.k,
    required this.dk,
    required this.chiHitung,
    required this.chiKritis,
    required this.diterima,
    required this.kelas,
  });
}

// ── Kelas uji ─────────────────────────────────────────────────────────────────
class UjiChiKuadrat {
  // ── Tabel chi kritis α=5% ──────────────────────────────────────────────────
  static const Map<int, double> _chiKritis = {
    1: 3.841,  2: 5.991,  3: 7.815,  4: 9.488,  5: 11.070,
    6: 12.592, 7: 14.067, 8: 15.507, 9: 16.919, 10: 18.307,
    11: 19.675, 12: 21.026, 13: 22.362, 14: 23.685, 15: 24.996,
    16: 26.296, 17: 27.587, 18: 28.869, 19: 30.144, 20: 31.410,
    25: 37.652, 30: 43.773, 40: 55.758, 50: 67.505,
  };

  static double _getChiKritis(int dk) {
    if (dk < 1) dk = 1;
    if (_chiKritis.containsKey(dk)) return _chiKritis[dk]!;
    final keys = _chiKritis.keys.toList()..sort();
    for (int i = 0; i < keys.length - 1; i++) {
      if (dk > keys[i] && dk < keys[i + 1]) {
        final lo = keys[i], hi = keys[i + 1];
        final r = (dk - lo) / (hi - lo);
        return _chiKritis[lo]! + r * (_chiKritis[hi]! - _chiKritis[lo]!);
      }
    }
    return _chiKritis[keys.last]!;
  }

  // ── Sturges: jumlah kelas ──────────────────────────────────────────────────
  static int _jumlahKelas(int n) {
    final k = (1 + 3.322 * log(n) / ln10).round();
    return k < 5 ? 5 : k;
  }

  // ── Helper statistik ───────────────────────────────────────────────────────
  static double _mean(List<double> d) => d.reduce((a, b) => a + b) / d.length;

  static double _sd(List<double> d) {
    final m = _mean(d);
    return sqrt(d.map((x) => pow(x - m, 2).toDouble()).reduce((a, b) => a + b) /
        (d.length - 1));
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

  // ── erf (Abramowitz & Stegun, error < 1.5×10⁻⁷) ──────────────────────────
  static double _erf(double x) {
    const a1 =  0.254829592;
    const a2 = -0.284496736;
    const a3 =  1.421413741;
    const a4 = -1.453152027;
    const a5 =  1.061405429;
    const p  =  0.3275911;
    final sign = x < 0 ? -1.0 : 1.0;
    final ax = x.abs();
    final t = 1.0 / (1.0 + p * ax);
    final y = 1.0 -
        (((((a5 * t + a4) * t) + a3) * t + a2) * t + a1) *
            t *
            exp(-ax * ax);
    return sign * y;
  }

  // ── CDF Normal ─────────────────────────────────────────────────────────────
  static double _cdfNormal(double x, double mean, double sd) {
    if (sd <= 0) return x >= mean ? 1.0 : 0.0;
    return 0.5 * (1.0 + _erf((x - mean) / (sd * sqrt(2))));
  }

  // ── CDF Gumbel Tipe I ──────────────────────────────────────────────────────
  static double _cdfGumbel(double x, double mean, double sd, int n) {
    final yn = _gumbelYn(n);
    final sn = _gumbelSn(n);
    final alpha = sd / sn;
    final u = mean - yn * alpha;
    return exp(-exp(-(x - u) / alpha));
  }

  // ── Log Gamma (Lanczos) ────────────────────────────────────────────────────
  static double _logGamma(double z) {
    if (z < 0.5) return log(pi / sin(pi * z)) - _logGamma(1 - z);
    final zz = z - 1;
    const c = [
      0.99999999999980993, 676.5203681218851, -1259.1392167224028,
      771.32342877765313, -176.61502916214059, 12.507343278686905,
      -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7,
    ];
    double x = c[0];
    for (int i = 1; i < 9; i++) x += c[i] / (zz + i);
    final t = zz + 7.5;
    return 0.5 * log(2 * pi) + (zz + 0.5) * log(t) - t + log(x);
  }

  // ── Regularized incomplete gamma P(a,x) ───────────────────────────────────
  static double _incGamma(double a, double x) {
    if (x <= 0) return 0;
    if (x < a + 1) return _gammaSeries(a, x);
    return 1 - _gammaCF(a, x);
  }

  static double _gammaSeries(double a, double x) {
    double term = 1.0 / a, sum = term;
    for (int n = 1; n <= 300; n++) {
      term *= x / (a + n);
      sum += term;
      if (term.abs() < 1e-12 * sum.abs()) break;
    }
    return sum * exp(-x + a * log(x) - _logGamma(a));
  }

  static double _gammaCF(double a, double x) {
    const fpmin = 1e-300;
    double b = x + 1 - a, c = 1 / fpmin, d = 1 / b, h = d;
    for (int i = 1; i <= 300; i++) {
      final an = -i * (i - a);
      b += 2;
      d = an * d + b;
      if (d.abs() < fpmin) d = fpmin;
      c = b + an / c;
      if (c.abs() < fpmin) c = fpmin;
      d = 1 / d;
      final del = d * c;
      h *= del;
      if ((del - 1).abs() < 1e-12) break;
    }
    return exp(-x + a * log(x) - _logGamma(a)) * h;
  }

  // ── CDF Log Pearson III ────────────────────────────────────────────────────
  // Y = log10(X) ~ Pearson III(μY, σY, CsY)
  // Pearson III → shifted Gamma:
  //   α (shape) = 4/Cs²,  β (scale) = σ·Cs/2,  ξ (lokasi) = μ − 2σ/Cs
  static double _cdfLP3(double x, double meanY, double sdY, double csY) {
    if (x <= 0) return 0;
    final y = log(x) / ln10;
    if (csY.abs() < 0.001) return _cdfNormal(y, meanY, sdY);

    final alpha = 4.0 / (csY * csY);
    final beta  = sdY * csY / 2.0;
    final xi    = meanY - 2.0 * sdY / csY;

    if (beta > 0) {
      // Cs > 0: distribusi berekor kanan, batas bawah = ξ
      final z = (y - xi) / beta;
      if (z <= 0) return 0;
      return _incGamma(alpha, z);
    } else {
      // Cs < 0: distribusi berekor kiri, batas atas = ξ
      final z = (xi - y) / (-beta);
      if (z <= 0) return 1;
      return 1 - _incGamma(alpha, z);
    }
  }

  // ── Tabel Gumbel Yn & Sn ──────────────────────────────────────────────────
  static double _gumbelYn(int n) {
    const t = <int, double>{
      10: 0.4952, 15: 0.5128, 20: 0.5236, 25: 0.5309, 30: 0.5362,
      35: 0.5403, 40: 0.5436, 45: 0.5463, 50: 0.5485, 55: 0.5504,
      60: 0.5521, 65: 0.5535, 70: 0.5548, 75: 0.5559, 80: 0.5569,
      85: 0.5578, 90: 0.5586, 95: 0.5593, 100: 0.5600,
    };
    return _interp(t, n, 0.5600);
  }

  static double _gumbelSn(int n) {
    const t = <int, double>{
      10: 0.9496, 15: 1.0206, 20: 1.0628, 25: 1.0915, 30: 1.1124,
      35: 1.1285, 40: 1.1413, 45: 1.1518, 50: 1.1607, 55: 1.1681,
      60: 1.1747, 65: 1.1803, 70: 1.1854, 75: 1.1898, 80: 1.1938,
      85: 1.1974, 90: 1.2007, 95: 1.2037, 100: 1.2065,
    };
    return _interp(t, n, 1.2065);
  }

  static double _interp(Map<int, double> t, int n, double fallback) {
    final keys = t.keys.toList()..sort();
    if (n <= keys.first) return t[keys.first]!;
    if (n >= keys.last) return fallback;
    for (int i = 0; i < keys.length - 1; i++) {
      if (n >= keys[i] && n <= keys[i + 1]) {
        final lo = keys[i], hi = keys[i + 1];
        return t[lo]! + (n - lo) / (hi - lo) * (t[hi]! - t[lo]!);
      }
    }
    return fallback;
  }

  // ── Method utama ───────────────────────────────────────────────────────────
  static HasilChiKuadrat uji(List<double> data, String namaDistribusi) {
    final n = data.length;
    final sorted = [...data]..sort();
    final xMin = sorted.first;
    final xMax = sorted.last;

    // Parameter distribusi
    final mean = _mean(data);
    final sd   = _sd(data);
    final logData = data.map((x) => log(x) / ln10).toList();
    final meanY = _mean(logData);
    final sdY   = _sd(logData);
    final csY   = _cs(logData);

    // Jumlah parameter yg diestimasi (p): LP3 = 3, lainnya = 2
    final p  = namaDistribusi == 'Log Pearson III' ? 3 : 2;
    int k    = _jumlahKelas(n);
    int dk   = k - p - 1;
    // Pastikan dk minimal 2
    if (dk < 2) {
      k  = p + 3;
      dk = 2;
    }

    // Batas kelas (K+1 nilai)
    final interval = (xMax - xMin) / k;
    final batas = List.generate(k + 1, (i) => xMin + i * interval);
    batas[k] = xMax + 1e-9; // sedikit melebihi xMax agar data terakhir masuk

    // Frekuensi observasi Oi
    final oi = List.filled(k, 0);
    for (final x in sorted) {
      for (int j = 0; j < k; j++) {
        if (x >= batas[j] && x < batas[j + 1]) {
          oi[j]++;
          break;
        }
      }
    }

    // Pilih CDF sesuai distribusi
    double Function(double) cdf;
    switch (namaDistribusi) {
      case 'Normal':
        cdf = (x) => _cdfNormal(x, mean, sd);
        break;
      case 'Log Normal':
        cdf = (x) => x <= 0 ? 0 : _cdfNormal(log(x) / ln10, meanY, sdY);
        break;
      case 'Gumbel (Tipe I)':
        cdf = (x) => _cdfGumbel(x, mean, sd, n);
        break;
      case 'Log Pearson III':
        cdf = (x) => _cdfLP3(x, meanY, sdY, csY);
        break;
      default:
        cdf = (x) => _cdfNormal(x, mean, sd);
    }

    // Hitung Ei dan χ² per kelas
    double chiHitung = 0;
    final kelas = <KelasChiKuadrat>[];

    for (int j = 0; j < k; j++) {
      final p1 = j == 0     ? 0.0 : cdf(batas[j]);
      final p2 = j == k - 1 ? 1.0 : cdf(batas[j + 1]);
      final ei = n * (p2 - p1).clamp(0.0, 1.0);
      final chiVal = ei > 0 ? pow(oi[j] - ei, 2) / ei : 0.0;
      chiHitung += chiVal;

      kelas.add(KelasChiKuadrat(
        no: j + 1,
        batasBawah: batas[j],
        batasAtas: batas[j + 1],
        oi: oi[j],
        ei: ei,
        chiNilai: chiVal.toDouble(),
      ));
    }

    final chiKritis = _getChiKritis(dk);
    return HasilChiKuadrat(
      namaDistribusi: namaDistribusi,
      n: n,
      k: k,
      dk: dk,
      chiHitung: chiHitung,
      chiKritis: chiKritis,
      diterima: chiHitung <= chiKritis,
      kelas: kelas,
    );
  }

  // Jalankan untuk 4 distribusi sekaligus
  static List<HasilChiKuadrat> ujiSemua(List<double> data) => [
    uji(data, 'Normal'),
    uji(data, 'Log Normal'),
    uji(data, 'Gumbel (Tipe I)'),
    uji(data, 'Log Pearson III'),
  ];
}