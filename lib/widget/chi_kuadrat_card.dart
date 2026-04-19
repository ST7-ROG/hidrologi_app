import 'package:flutter/material.dart';
import '../logic/uji_kecocokan.dart';

class ChiKuadratCard extends StatefulWidget {
  final HasilChiKuadrat hasil;

  const ChiKuadratCard({super.key, required this.hasil});

  @override
  State<ChiKuadratCard> createState() => _ChiKuadratCardState();
}

class _ChiKuadratCardState extends State<ChiKuadratCard> {
  bool _tampilTabel = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final h = widget.hasil;

    final Color warnaStatus = h.diterima
        ? const Color(0xFF2E7D32)
        : scheme.error;
    final Color warnaBg = h.diterima
        ? const Color(0xFFE8F5E9)
        : scheme.errorContainer.withOpacity(0.6);

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: h.diterima
              ? const Color(0xFF2E7D32).withOpacity(0.35)
              : scheme.error.withOpacity(0.3),
          width: 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header ──────────────────────────────────────────────────
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.bar_chart_rounded,
                      size: 17, color: scheme.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    h.namaDistribusi,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
                // Badge status
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: warnaBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        h.diterima
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        size: 13,
                        color: warnaStatus,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        h.diterima ? 'Diterima' : 'Ditolak',
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: warnaStatus),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // ── Statistik ringkas ─────────────────────────────────────
            Row(
              children: [
                _StatChip(
                    label: 'χ² hitung',
                    value: h.chiHitung.toStringAsFixed(4),
                    scheme: scheme,
                    warna: h.diterima ? null : scheme.error),
                const SizedBox(width: 8),
                _StatChip(
                    label: 'χ² kritis (α=5%)',
                    value: h.chiKritis.toStringAsFixed(3),
                    scheme: scheme),
                const SizedBox(width: 8),
                _StatChip(
                    label: 'dk',
                    value: '${h.dk}',
                    scheme: scheme),
                const SizedBox(width: 8),
                _StatChip(
                    label: 'k kelas',
                    value: '${h.k}',
                    scheme: scheme),
              ],
            ),

            const SizedBox(height: 10),

            // ── Kesimpulan ─────────────────────────────────────────────
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: warnaBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                h.diterima
                    ? 'χ² hitung (${h.chiHitung.toStringAsFixed(4)}) ≤ χ² kritis '
                      '(${h.chiKritis.toStringAsFixed(3)})  →  '
                      'Distribusi ${h.namaDistribusi} DITERIMA pada α = 5%'
                    : 'χ² hitung (${h.chiHitung.toStringAsFixed(4)}) > χ² kritis '
                      '(${h.chiKritis.toStringAsFixed(3)})  →  '
                      'Distribusi ${h.namaDistribusi} DITOLAK pada α = 5%',
                style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: warnaStatus),
              ),
            ),

            const SizedBox(height: 10),

            // ── Toggle tabel kelas ─────────────────────────────────────
            InkWell(
              onTap: () => setState(() => _tampilTabel = !_tampilTabel),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outlineVariant),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Lihat tabel kelas (${h.k} kelas)',
                      style: TextStyle(
                          fontSize: 12,
                          color: scheme.primary,
                          fontWeight: FontWeight.w500),
                    ),
                    Icon(
                      _tampilTabel
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 18,
                      color: scheme.primary,
                    ),
                  ],
                ),
              ),
            ),

            if (_tampilTabel) ...[
              const SizedBox(height: 10),
              _TabelKelas(kelas: h.kelas, scheme: scheme,
                  chiHitung: h.chiHitung),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Tabel kelas ───────────────────────────────────────────────────────────────
class _TabelKelas extends StatelessWidget {
  final List<KelasChiKuadrat> kelas;
  final ColorScheme scheme;
  final double chiHitung;

  const _TabelKelas(
      {required this.kelas,
      required this.scheme,
      required this.chiHitung});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Table(
          border: TableBorder.all(
              color: scheme.outlineVariant,
              width: 0.7,
              borderRadius: BorderRadius.circular(8)),
          columnWidths: const {
            0: FixedColumnWidth(28),
            1: FlexColumnWidth(1.8),
            2: FlexColumnWidth(1.8),
            3: FixedColumnWidth(36),
            4: FlexColumnWidth(1.6),
            5: FlexColumnWidth(1.6),
          },
          children: [
            // Header
            TableRow(
              decoration: BoxDecoration(color: scheme.primaryContainer),
              children: [
                _C('No',  h: true, scheme: scheme),
                _C('Batas Bawah', h: true, scheme: scheme),
                _C('Batas Atas',  h: true, scheme: scheme),
                _C('Oi',          h: true, scheme: scheme),
                _C('Ei',          h: true, scheme: scheme),
                _C('(Oi−Ei)²/Ei', h: true, scheme: scheme),
              ],
            ),
            // Data rows
            ...kelas.asMap().entries.map((entry) {
              final i = entry.key;
              final row = entry.value;
              return TableRow(
                decoration: BoxDecoration(
                  color: i.isEven
                      ? scheme.surface
                      : scheme.surfaceContainerHighest.withOpacity(0.35),
                ),
                children: [
                  _C('${row.no}', scheme: scheme, bold: true),
                  _C(row.batasBawah.toStringAsFixed(3), scheme: scheme),
                  _C(row.batasAtas.toStringAsFixed(3),  scheme: scheme),
                  _C('${row.oi}', scheme: scheme, bold: true),
                  _C(row.ei.toStringAsFixed(4), scheme: scheme),
                  _C(row.chiNilai.toStringAsFixed(4),
                      scheme: scheme, highlight: true),
                ],
              );
            }),
            // Total row
            TableRow(
              decoration: BoxDecoration(
                  color: scheme.primaryContainer.withOpacity(0.6)),
              children: [
                _C('', scheme: scheme),
                _C('Total', scheme: scheme, bold: true, span: true),
                _C('', scheme: scheme),
                _C(kelas.fold(0, (s, e) => s + e.oi).toString(),
                    scheme: scheme, bold: true),
                _C(kelas.fold(0.0, (s, e) => s + e.ei).toStringAsFixed(4),
                    scheme: scheme, bold: true),
                _C(chiHitung.toStringAsFixed(4),
                    scheme: scheme,
                    bold: true,
                    highlight: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Cell helper ───────────────────────────────────────────────────────────────
class _C extends StatelessWidget {
  final String text;
  final bool h;
  final bool bold;
  final bool highlight;
  final bool span;
  final ColorScheme scheme;

  const _C(
    this.text, {
    required this.scheme,
    this.h = false,
    this.bold = false,
    this.highlight = false,
    this.span = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: h ? 10.5 : 11.5,
          fontWeight: h || bold ? FontWeight.bold : FontWeight.normal,
          color: highlight
              ? scheme.primary
              : h
                  ? scheme.onPrimaryContainer
                  : scheme.onSurface,
        ),
      ),
    );
  }
}

// ── Stat chip ─────────────────────────────────────────────────────────────────
class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final ColorScheme scheme;
  final Color? warna;

  const _StatChip(
      {required this.label,
      required this.value,
      required this.scheme,
      this.warna});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withOpacity(0.6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: scheme.outlineVariant, width: 0.7),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: warna ?? scheme.onSurface)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 9.5, color: scheme.outline)),
          ],
        ),
      ),
    );
  }
}