  import 'package:flutter/material.dart';
  import '../logic/distribusi_calc.dart';

  class PerhitunganCard extends StatelessWidget {
    final HasilPerhitunganDistribusi hasil;

    const PerhitunganCard({super.key, required this.hasil});

    @override
    Widget build(BuildContext context) {
      final scheme = Theme.of(context).colorScheme;

      return Card(
        elevation: 3,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: scheme.primary.withOpacity(0.3),
            width: 1.2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header ──────────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.functions, color: scheme.onPrimary, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Perhitungan ${hasil.namaDistribusi}',
                      style: TextStyle(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ── Parameter ────────────────────────────────────────────────
              _SectionLabel(label: 'Parameter', scheme: scheme),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: hasil.parameter.entries.map((e) {
                  return _ParamChip(
                    name: e.key,
                    value: e.value.toStringAsFixed(4),
                    scheme: scheme,
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              // ── Rumus ────────────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.calculate_outlined,
                        size: 15, color: scheme.secondary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        hasil.rumus,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12.5,
                          color: scheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ── Langkah ───────────────────────────────────────────────────
              _SectionLabel(label: 'Langkah perhitungan', scheme: scheme),
              const SizedBox(height: 6),
              ...hasil.langkah.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${e.key + 1}. ',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: scheme.primary)),
                      Expanded(
                        child: Text(
                          e.value,
                          style: TextStyle(
                              fontSize: 12, color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // ── Tabel hasil ───────────────────────────────────────────────
              _SectionLabel(label: 'Curah hujan/debit rancangan', scheme: scheme),
              const SizedBox(height: 8),
              _TabelHasil(tabel: hasil.tabel, scheme: scheme),
            ],
          ),
        ),
      );
    }
  }

  // ── Tabel hasil per kala ulang ─────────────────────────────────────────────────
  class _TabelHasil extends StatelessWidget {
    final List<NilaiReturnPeriod> tabel;
    final ColorScheme scheme;

    const _TabelHasil({required this.tabel, required this.scheme});

    @override
    Widget build(BuildContext context) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Table(
          border: TableBorder.all(
            color: scheme.outlineVariant,
            width: 0.8,
            borderRadius: BorderRadius.circular(10),
          ),
          columnWidths: const {
            0: FlexColumnWidth(1.2),
            1: FlexColumnWidth(1.8),
            2: FlexColumnWidth(2.0),
          },
          children: [
            // Header
            TableRow(
              decoration: BoxDecoration(color: scheme.primaryContainer),
              children: [
                _Cell('T (tahun)', isHeader: true, scheme: scheme),
                _Cell('k', isHeader: true, scheme: scheme),
                _Cell('Xᴛ', isHeader: true, scheme: scheme),
              ],
            ),
            // Rows
            ...tabel.map(
              (row) => TableRow(
                decoration: BoxDecoration(
                  color: tabel.indexOf(row).isEven
                      ? scheme.surface
                      : scheme.surfaceContainerHighest.withOpacity(0.4),
                ),
                children: [
                  _Cell(row.t.toString(), scheme: scheme,
                      bold: true, center: true),
                  _Cell(row.k.toStringAsFixed(4), scheme: scheme, center: true),
                  _Cell(
                    row.xT >= 1000
                        ? row.xT.toStringAsFixed(2)
                        : row.xT.toStringAsFixed(4),
                    scheme: scheme,
                    center: true,
                    highlight: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }

  // ── Cell helper ───────────────────────────────────────────────────────────────
  class _Cell extends StatelessWidget {
    final String text;
    final bool isHeader;
    final bool bold;
    final bool center;
    final bool highlight;
    final ColorScheme scheme;

    const _Cell(
      this.text, {
      required this.scheme,
      this.isHeader = false,
      this.bold = false,
      this.center = false,
      this.highlight = false,
    });

    @override
    Widget build(BuildContext context) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        child: Text(
          text,
          textAlign: center ? TextAlign.center : TextAlign.left,
          style: TextStyle(
            fontSize: isHeader ? 12 : 12.5,
            fontWeight:
                isHeader || bold ? FontWeight.bold : FontWeight.normal,
            color: highlight
                ? scheme.primary
                : isHeader
                    ? scheme.onPrimaryContainer
                    : scheme.onSurface,
          ),
        ),
      );
    }
  }

  // ── Chip parameter ────────────────────────────────────────────────────────────
  class _ParamChip extends StatelessWidget {
    final String name;
    final String value;
    final ColorScheme scheme;

    const _ParamChip(
        {required this.name, required this.value, required this.scheme});

    @override
    Widget build(BuildContext context) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: scheme.outlineVariant, width: 0.8),
        ),
        child: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '$name = ',
                style: TextStyle(
                    fontSize: 12,
                    color: scheme.outline,
                    fontWeight: FontWeight.w500),
              ),
              TextSpan(
                text: value,
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: scheme.onSurface),
              ),
            ],
          ),
        ),
      );
    }
  }

  // ── Label seksi ───────────────────────────────────────────────────────────────
  class _SectionLabel extends StatelessWidget {
    final String label;
    final ColorScheme scheme;
    const _SectionLabel({required this.label, required this.scheme});

    @override
    Widget build(BuildContext context) {
      return Row(
        children: [
          Container(
              width: 3,
              height: 14,
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(2),
              )),
          const SizedBox(width: 7),
          Text(label,
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: scheme.primary)),
        ],
      );
    }
  }