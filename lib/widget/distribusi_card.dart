import 'package:flutter/material.dart';
import '../logic/hidrologi.dart';

class DistribusiCard extends StatelessWidget {
  final HasilIdentifikasi hasil;

  const DistribusiCard({super.key, required this.hasil});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final Color warnaBadge =
        hasil.memenuhi ? const Color(0xFF2E7D32) : scheme.error;
    final Color warnaBadgeBg = hasil.memenuhi
        ? const Color(0xFFE8F5E9)
        : scheme.errorContainer;

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: hasil.memenuhi
              ? const Color(0xFF2E7D32).withOpacity(0.35)
              : scheme.error.withOpacity(0.25),
          width: 1.2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header: nama + badge ───────────────────────────────────────
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.water_drop_outlined,
                      size: 18, color: scheme.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    hasil.nama,
                    style: const TextStyle(
                        fontSize: 14.5, fontWeight: FontWeight.bold),
                  ),
                ),
                _StatusBadge(
                  memenuhi: hasil.memenuhi,
                  warna: warnaBadge,
                  warnaBg: warnaBadgeBg,
                ),
              ],
            ),

            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),

            // ── Baris syarat ──────────────────────────────────────────────
            _SyaratRow(
              param: 'Cs',
              syarat: hasil.syaratCs,
              aktual: hasil.csAktual,
              teori: hasil.csTeori,
              scheme: scheme,
            ),
            const SizedBox(height: 5),
            _SyaratRow(
              param: 'Ck',
              syarat: hasil.syaratCk,
              aktual: hasil.ckAktual,
              teori: hasil.ckTeori,
              scheme: scheme,
            ),

            // ── Catatan ───────────────────────────────────────────────────
            if (hasil.catatan.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 13, color: scheme.outline),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      hasil.catatan,
                      style: TextStyle(
                          fontSize: 11.5,
                          color: scheme.outline,
                          fontStyle: FontStyle.italic),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Sub-widget: badge status ──────────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final bool memenuhi;
  final Color warna;
  final Color warnaBg;

  const _StatusBadge(
      {required this.memenuhi, required this.warna, required this.warnaBg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: warnaBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            memenuhi ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 14,
            color: warna,
          ),
          const SizedBox(width: 4),
          Text(
            memenuhi ? 'Memenuhi' : 'Tidak Memenuhi',
            style: TextStyle(
                fontSize: 11.5, fontWeight: FontWeight.bold, color: warna),
          ),
        ],
      ),
    );
  }
}

// ── Sub-widget: baris syarat ─────────────────────────────────────────────────
class _SyaratRow extends StatelessWidget {
  final String param;
  final String syarat;
  final double aktual;
  final double? teori;
  final ColorScheme scheme;

  const _SyaratRow({
    required this.param,
    required this.syarat,
    required this.aktual,
    required this.teori,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          alignment: Alignment.centerLeft,
          child: Text(
            param,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: scheme.primary),
          ),
        ),
        Expanded(
          child: Text(
            syarat,
            style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
          ),
        ),
        Text(
          'aktual: ${aktual.toStringAsFixed(4)}',
          style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface),
        ),
      ],
    );
  }
}