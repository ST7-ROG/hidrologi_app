import 'package:flutter/material.dart';
import '../logic/history_manager.dart';
import '../main.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<HistoryEntry> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final entries = await HistoryManager.getAll();
    if (mounted) setState(() { _entries = entries; _loading = false; });
  }

  Future<void> _delete(String id) async {
    await HistoryManager.delete(id);
    _load();
  }

  Future<void> _clearAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus semua riwayat?',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Semua riwayat akan dihapus permanen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus Semua'),
          ),
        ],
      ),
    );
    if (ok == true) { await HistoryManager.clear(); _load(); }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = themeManager.isDark;

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLowest,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.history_edu, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 10),
            const Text('Riwayat',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        actions: [
          // Theme toggle
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const SizedBox(width: 8),
                Icon(isDark ? Icons.dark_mode : Icons.light_mode,
                    size: 16, color: Colors.white),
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
          if (_entries.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: _clearAll,
              tooltip: 'Hapus semua',
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _entries.isEmpty
              ? _buildEmpty(scheme)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    itemCount: _entries.length,
                    itemBuilder: (_, i) => _HistoryCard(
                      entry: _entries[i],
                      isDark: isDark,
                      onDelete: () => _delete(_entries[i].id),
                    ),
                  ),
                ),
    );
  }

  Widget _buildEmpty(ColorScheme scheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90, height: 90,
            decoration: BoxDecoration(
              color: scheme.primary.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.history_edu_outlined,
                size: 44, color: scheme.primary),
          ),
          const SizedBox(height: 20),
          Text('Belum ada riwayat',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: scheme.onSurface)),
          const SizedBox(height: 8),
          Text('Hasil perhitungan tersimpan otomatis',
              style: TextStyle(fontSize: 13, color: scheme.outline)),
        ],
      ),
    );
  }
}

// ── History card ──────────────────────────────────────────────────────────────
class _HistoryCard extends StatefulWidget {
  final HistoryEntry entry;
  final bool isDark;
  final VoidCallback onDelete;

  const _HistoryCard(
      {required this.entry, required this.isDark, required this.onDelete});

  @override
  State<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<_HistoryCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final scheme = Theme.of(context).colorScheme;

    final dateStr =
        '${_pad(e.waktu.day)}/${_pad(e.waktu.month)}/${e.waktu.year}  '
        '${_pad(e.waktu.hour)}:${_pad(e.waktu.minute)}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF1A2233) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.isDark
              ? const Color(0xFF2A3A50)
              : const Color(0xFFE0E8F5),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _open = !_open),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: scheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.water_drop_rounded,
                        size: 18, color: scheme.primary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('n = ${e.n} data',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: scheme.onSurface)),
                        Text(dateStr,
                            style: TextStyle(
                                fontSize: 11, color: scheme.outline)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline,
                        size: 17, color: scheme.error.withOpacity(0.7)),
                    onPressed: widget.onDelete,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                        minWidth: 32, minHeight: 32),
                    tooltip: 'Hapus',
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(Icons.keyboard_arrow_down,
                        color: scheme.outline, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Mini stats
              Row(
                children: [
                  _Mini('X̄', e.mean.toStringAsFixed(2), scheme),
                  _Mini('Sd', e.sd.toStringAsFixed(3), scheme),
                  _Mini('Cv', e.cv.toStringAsFixed(3), scheme),
                  _Mini('Cs', e.cs.toStringAsFixed(3), scheme),
                  _Mini('Ck', e.ck.toStringAsFixed(3), scheme),
                ],
              ),

              // Expandable detail
              AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeInOut,
                child: _open
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Divider(
                                height: 1,
                                color: scheme.outlineVariant.withOpacity(0.4)),
                            const SizedBox(height: 12),
                            _Label('Data input', scheme),
                            const SizedBox(height: 4),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHighest
                                    .withOpacity(0.5),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                e.dataRaw.length > 150
                                    ? '${e.dataRaw.substring(0, 150)}...'
                                    : e.dataRaw,
                                style: TextStyle(
                                    fontSize: 11.5,
                                    color: scheme.onSurfaceVariant,
                                    fontFamily: 'monospace'),
                              ),
                            ),
                            if (e.distribusiMemenuhi.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              _Label('Memenuhi syarat sebaran', scheme),
                              const SizedBox(height: 6),
                              _Chips(
                                  items: e.distribusiMemenuhi,
                                  bg: const Color(0xFFE3F2FD),
                                  tc: const Color(0xFF1565C0)),
                            ],
                            if (e.distribusiDiterima.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              _Label('Lolos uji Chi-Kuadrat', scheme),
                              const SizedBox(height: 6),
                              _Chips(
                                  items: e.distribusiDiterima,
                                  bg: const Color(0xFFE8F5E9),
                                  tc: const Color(0xFF2E7D32)),
                            ],
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}

class _Mini extends StatelessWidget {
  final String label, value;
  final ColorScheme scheme;
  const _Mini(this.label, this.value, this.scheme);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 4),
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withOpacity(0.6),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: scheme.onSurface)),
            Text(label,
                style: TextStyle(fontSize: 9, color: scheme.outline)),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final ColorScheme scheme;
  const _Label(this.text, this.scheme);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 3, height: 12,
            decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 6),
        Text(text,
            style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: scheme.primary)),
      ],
    );
  }
}

class _Chips extends StatelessWidget {
  final List<String> items;
  final Color bg, tc;
  const _Chips({required this.items, required this.bg, required this.tc});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6, runSpacing: 4,
      children: items.map((d) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: bg, borderRadius: BorderRadius.circular(20)),
            child: Text(d,
                style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: tc)),
          )).toList(),
    );
  }
}