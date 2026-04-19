import 'package:flutter/material.dart';
import '../logic/hidrologi.dart';
import '../logic/distribusi_calc.dart';
import '../logic/uji_kecocokan.dart';
import '../logic/history_manager.dart';
import '../main.dart';
import '../widget/chi_kuadrat_card.dart';
import '../widget/distribusi_card.dart';
import '../widget/perhitungan_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final TextEditingController _ctrl = TextEditingController();
  Map<String, double>? _hasil;
  String? _errorMsg;
  List<double> _dataList = [];
  int _dataCount = 0;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onInput);
  }

  void _onInput() {
    final count = _ctrl.text
        .trim()
        .split(RegExp(r'[,;\s]+'))
        .where((e) => e.isNotEmpty && double.tryParse(e.replaceAll(',', '.')) != null)
        .length;
    if (count != _dataCount) setState(() => _dataCount = count);
  }

  Future<void> _hitung() async {
    final raw = _ctrl.text.trim();
    if (raw.isEmpty) {
      setState(() => _errorMsg = 'Masukkan data terlebih dahulu.');
      return;
    }
    setState(() { _loading = true; _errorMsg = null; });

    try {
      await Future.delayed(const Duration(milliseconds: 80));
      final parts = raw
          .split(RegExp(r'[,;\s]+'))
          .where((e) => e.isNotEmpty)
          .map((e) => double.parse(e.replaceAll(',', '.')))
          .toList();

      if (parts.length < 3) throw ArgumentError('Data minimal 3 nilai.');

      final hasil = Hidrologi.hitungSemua(parts);
      setState(() { _dataList = parts; _hasil = hasil; });

      // auto-save
      final identifikasi = Hidrologi.identifikasiSebaran(parts);
      final chi = UjiChiKuadrat.ujiSemua(parts);
      await HistoryManager.save(HistoryEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        waktu: DateTime.now(),
        dataRaw: parts.join(', '),
        n: parts.length,
        mean: hasil['mean']!,
        sd: hasil['sd']!,
        cv: hasil['cv']!,
        cs: hasil['cs']!,
        ck: hasil['ck']!,
        distribusiMemenuhi: identifikasi.where((h) => h.memenuhi).map((h) => h.nama).toList(),
        distribusiDiterima: chi.where((h) => h.diterima).map((h) => h.namaDistribusi).toList(),
      ));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Row(children: [
            Icon(Icons.check_circle, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Text('Perhitungan selesai & tersimpan'),
          ]),
          backgroundColor: const Color(0xFF2E7D32),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          duration: const Duration(seconds: 2),
        ));
      }
    } on FormatException {
      setState(() => _errorMsg = 'Format tidak valid. Gunakan angka.');
    } catch (e) {
      setState(() => _errorMsg = e.toString().replaceFirst('Invalid argument(s): ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _reset() {
    setState(() {
      _ctrl.clear();
      _hasil = null;
      _errorMsg = null;
      _dataList = [];
      _dataCount = 0;
    });
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onInput);
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = themeManager.isDark;

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLowest,
      appBar: _buildAppBar(scheme, isDark),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildInputCard(scheme, isDark),
            if (_hasil != null) ...[
              const SizedBox(height: 16),
              _buildRingkasan(scheme),
              const SizedBox(height: 8),
              _Section(
                step: 1, title: 'Parameter Statistik',
                subtitle: '${_dataList.length} data',
                icon: Icons.analytics_outlined,
                child: _buildGrid(scheme),
              ),
              _Section(
                step: 2, title: 'Identifikasi Sebaran',
                subtitle: 'Syarat Cs & Ck',
                icon: Icons.compare_arrows_rounded,
                child: _buildIdentifikasi(scheme),
              ),
              _Section(
                step: 3, title: 'Perhitungan Distribusi',
                subtitle: 'T = 2, 5, 10, 25, 50, 100 tahun',
                icon: Icons.functions_rounded,
                child: _buildPerhitungan(scheme),
              ),
              _Section(
                step: 4, title: 'Uji Chi-Kuadrat',
                subtitle: 'α = 5%',
                icon: Icons.bar_chart_rounded,
                child: _buildChi(scheme),
              ),
            ],
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(ColorScheme scheme, bool isDark) {
    return AppBar(
      title: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.water_drop, size: 18, color: Colors.white),
          ),
          const SizedBox(width: 10),
          const Text('HidroCalc',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
      actions: [
        // Toggle dark/light mode
        Container(
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const SizedBox(width: 8),
              Icon(
                isDark ? Icons.dark_mode : Icons.light_mode,
                size: 16,
                color: Colors.white,
              ),
              const SizedBox(width: 4),
              SizedBox(
                height: 24,
                child: Switch(
                  value: isDark,
                  onChanged: (_) => themeManager.toggle(),
                  activeColor: const Color(0xFF90CAF9),
                  activeTrackColor: Colors.white.withOpacity(0.3),
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: Colors.white.withOpacity(0.2),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInputCard(ColorScheme scheme, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A2233) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? const Color(0xFF2A3A50)
              : const Color(0xFFE0E8F5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withOpacity(isDark ? 0.08 : 0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Label
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: scheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.input_rounded,
                      size: 16, color: scheme.primary),
                ),
                const SizedBox(width: 8),
                Text('Input Data',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: scheme.onSurface)),
                const Spacer(),
                if (_dataCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: scheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle,
                            size: 12, color: scheme.primary),
                        const SizedBox(width: 4),
                        Text('$_dataCount data',
                            style: TextStyle(
                                fontSize: 11.5,
                                color: scheme.primary,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // TextField
            TextField(
              controller: _ctrl,
              keyboardType: TextInputType.multiline,
              maxLines: 4,
              style: TextStyle(
                  fontSize: 14,
                  color: scheme.onSurface,
                  fontFamily: 'monospace'),
              decoration: InputDecoration(
                hintText:
                    'Contoh: 120, 85, 200, 95, 150\natau 120 85 200 95 150',
                hintStyle:
                    TextStyle(color: scheme.outline, fontSize: 13),
                errorText: _errorMsg,
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 12),

            // Tombol
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _loading ? null : _hitung,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      backgroundColor: scheme.primary,
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 20, height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.calculate_rounded,
                                  size: 18, color: Colors.white),
                              SizedBox(width: 8),
                              Text('Hitung',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: _reset,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 18),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    side: BorderSide(color: scheme.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.refresh, size: 16, color: scheme.primary),
                      const SizedBox(width: 6),
                      Text('Reset',
                          style: TextStyle(color: scheme.primary)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRingkasan(ColorScheme scheme) {
    final items = [
      ('n', '${_dataList.length}'),
      ('X̄', _hasil!['mean']!.toStringAsFixed(2)),
      ('Sd', _hasil!['sd']!.toStringAsFixed(3)),
      ('Cv', _hasil!['cv']!.toStringAsFixed(3)),
      ('Cs', _hasil!['cs']!.toStringAsFixed(3)),
      ('Ck', _hasil!['ck']!.toStringAsFixed(3)),
    ];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.primary.withBlue(220)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.asMap().entries.map((e) {
          final last = e.key == items.length - 1;
          return Row(
            children: [
              Column(
                children: [
                  Text(e.value.$2,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5)),
                  Text(e.value.$1,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 10)),
                ],
              ),
              if (!last)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  width: 1, height: 28,
                  color: Colors.white.withOpacity(0.25),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGrid(ColorScheme scheme) {
    final items = [
      ('n', _hasil!['n']!.toInt().toString(), Icons.numbers),
      ('X̄ (Rata-rata)', _hasil!['mean']!.toStringAsFixed(3), Icons.horizontal_rule),
      ('Sd (Std. Deviasi)', _hasil!['sd']!.toStringAsFixed(4), Icons.show_chart),
      ('Cv (Koef. Variasi)', _hasil!['cv']!.toStringAsFixed(4), Icons.percent),
      ('Cs (Skewness)', _hasil!['cs']!.toStringAsFixed(4), Icons.trending_up),
      ('Ck (Kurtosis)', _hasil!['ck']!.toStringAsFixed(4), Icons.bar_chart),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 8,
        mainAxisSpacing: 8, childAspectRatio: 1.65,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final item = items[i];
        return _StatCard(
            label: item.$1, value: item.$2, icon: item.$3, scheme: scheme);
      },
    );
  }

  Widget _buildIdentifikasi(ColorScheme scheme) {
    final list = Hidrologi.identifikasiSebaran(_dataList);
    final rek = list.where((h) => h.memenuhi).map((h) => h.nama).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...list.map((h) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: DistribusiCard(hasil: h),
            )),
        const SizedBox(height: 4),
        _ResultBox(
          items: rek,
          emptyText: 'Tidak ada distribusi yang memenuhi syarat',
          filledText: 'Distribusi yang memenuhi syarat',
          isGreen: false,
          scheme: scheme,
        ),
      ],
    );
  }

  Widget _buildPerhitungan(ColorScheme scheme) {
    final list = Hidrologi.identifikasiSebaran(_dataList)
        .where((h) => h.memenuhi)
        .toList();
    if (list.isEmpty) {
      return _EmptyBox(
          text: 'Tidak ada distribusi yang memenuhi syarat.', scheme: scheme);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: list.map((id) {
        final h = DistribusiCalc.hitungUntuk(id.nama, _dataList);
        if (h == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: PerhitunganCard(hasil: h),
        );
      }).toList(),
    );
  }

  Widget _buildChi(ColorScheme scheme) {
    final list = UjiChiKuadrat.ujiSemua(_dataList);
    final diterima =
        list.where((h) => h.diterima).map((h) => h.namaDistribusi).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...list.map((h) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ChiKuadratCard(hasil: h),
            )),
        const SizedBox(height: 4),
        _ResultBox(
          items: diterima,
          emptyText: 'Semua distribusi ditolak uji chi-kuadrat',
          filledText: 'Lolos uji Chi-Kuadrat (α = 5%)',
          isGreen: true,
          scheme: scheme,
        ),
      ],
    );
  }
}

// ── Section collapsible ───────────────────────────────────────────────────────
class _Section extends StatefulWidget {
  final int step;
  final String title, subtitle;
  final IconData icon;
  final Widget child;

  const _Section({
    required this.step, required this.title, required this.subtitle,
    required this.icon, required this.child,
  });

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = themeManager.isDark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A2233) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? const Color(0xFF2A3A50)
                : const Color(0xFFE0E8F5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              borderRadius: _open
                  ? const BorderRadius.vertical(top: Radius.circular(16))
                  : BorderRadius.circular(16),
              onTap: () => setState(() => _open = !_open),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: [
                    Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                          color: scheme.primary, shape: BoxShape.circle),
                      child: Center(
                        child: Text('${widget.step}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: scheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(widget.icon, size: 15, color: scheme.primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.title,
                              style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: scheme.onSurface)),
                          Text(widget.subtitle,
                              style: TextStyle(
                                  fontSize: 11, color: scheme.outline)),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: _open ? 0 : -0.5,
                      duration: const Duration(milliseconds: 250),
                      child: Icon(Icons.keyboard_arrow_down,
                          color: scheme.primary, size: 20),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: _open
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Divider(
                              height: 16,
                              color: scheme.outlineVariant.withOpacity(0.5)),
                          widget.child,
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Stat card ─────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final ColorScheme scheme;

  const _StatCard({
    required this.label, required this.value,
    required this.icon, required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = themeManager.isDark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E2D42)
            : scheme.primary.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? const Color(0xFF2A3A50)
              : scheme.primary.withOpacity(0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: scheme.primary),
              const SizedBox(width: 5),
              Expanded(
                child: Text(label,
                    style: TextStyle(
                        fontSize: 10.5, color: scheme.outline),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: scheme.onSurface)),
        ],
      ),
    );
  }
}

// ── Result box ────────────────────────────────────────────────────────────────
class _ResultBox extends StatelessWidget {
  final List<String> items;
  final String emptyText, filledText;
  final bool isGreen;
  final ColorScheme scheme;

  const _ResultBox({
    required this.items, required this.emptyText,
    required this.filledText, required this.isGreen,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    final ada = items.isNotEmpty;
    final Color bg = ada
        ? (isGreen ? const Color(0xFFE8F5E9) : const Color(0xFFE3F2FD))
        : scheme.errorContainer.withOpacity(0.3);
    final Color border = ada
        ? (isGreen ? const Color(0xFF81C784) : const Color(0xFF90CAF9))
        : scheme.error.withOpacity(0.3);
    final Color text = ada
        ? (isGreen ? const Color(0xFF1B5E20) : const Color(0xFF0D47A1))
        : scheme.error;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                ada
                    ? (isGreen
                        ? Icons.check_circle_rounded
                        : Icons.recommend_rounded)
                    : Icons.warning_amber_rounded,
                color: text, size: 16,
              ),
              const SizedBox(width: 6),
              Text(ada ? filledText : emptyText,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      color: text)),
            ],
          ),
          if (ada) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6, runSpacing: 4,
              children: items.map((d) => Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: border),
                    ),
                    child: Text(d,
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: text)),
                  )).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Empty box ─────────────────────────────────────────────────────────────────
class _EmptyBox extends StatelessWidget {
  final String text;
  final ColorScheme scheme;
  const _EmptyBox({required this.text, required this.scheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withOpacity(0.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 15, color: scheme.outline),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: TextStyle(
                    fontSize: 12, color: scheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}