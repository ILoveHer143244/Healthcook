import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../services/admin_dummy_data.dart';
import '../../widgets/selection_card.dart';
import 'admin_widgets.dart';

/// Figma "Admin Logs": count cards per level, search + level filter, and the log table (5 per page).
/// Later: GET /api/admin/logs (from the system_logs table).
class AdminLogsScreen extends StatefulWidget {
  const AdminLogsScreen({super.key});

  @override
  State<AdminLogsScreen> createState() => _AdminLogsScreenState();
}

/// Icon and colors of each level: (icon, text color, fill, border).
const _levelStyle = {
  LogLevel.info: (Icons.info_outline, Color(0xFF3550DC), Color(0xFFD9DDFB), Color(0xFF8E9BEE)),
  LogLevel.success: (Icons.check_circle_outline, Color(0xFF2E9E4F), Color(0xFFCDEFD9), Color(0xFF7FCF9B)),
  LogLevel.warning: (Icons.warning_amber_rounded, Color(0xFFE8630A), Color(0xFFFDE3CC), Color(0xFFF3B07A)),
};

String _levelName(LogLevel l) => switch (l) {
      LogLevel.info => 'Info',
      LogLevel.success => 'Success',
      LogLevel.warning => 'Warning',
    };

class _AdminLogsScreenState extends State<AdminLogsScreen> {
  static const _perPage = 5;

  LogLevel? _level; // null = ALL
  String _query = '';
  int _page = 1;

  List<AdminLog> get _shown {
    final q = _query.toLowerCase();
    return AdminDummyData.logs
        .where((l) => _level == null || l.level == _level)
        .where((l) =>
            l.event.toLowerCase().contains(q) || l.user.toLowerCase().contains(q) || l.source.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final logs = AdminDummyData.logs;
    final shown = _shown;
    final pageCount = (shown.length / _perPage).ceil().clamp(1, 999);
    final page = _page.clamp(1, pageCount);
    final pageItems = shown.skip((page - 1) * _perPage).take(_perPage).toList();

    return AdminShell(
      page: AdminPage.logs,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminPageHeader(
            title: 'SYSTEM LOGS',
            subtitle: 'Real-time platform activity — ${logs.length} entries today',
            actions: [
              OutlinedButton.icon(
                onPressed: () => showAdminMessage(context, 'Logs refreshed.'),
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Refresh', style: TextStyle(fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kTextGrey,
                  backgroundColor: const Color(0xFFE6E6E6),
                  side: const BorderSide(color: Color(0xFFBDBDBD)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => showAdminMessage(context, 'Export will download a CSV once the backend is connected.'),
                icon: const Icon(Icons.file_upload_outlined, size: 16),
                label: const Text('Export', style: TextStyle(fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2E9E4F),
                  backgroundColor: const Color(0xFF9DEBB8),
                  side: const BorderSide(color: Color(0xFF5CC77E)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
          ResponsiveRow(
            minWidth: 160,
            spacing: 40,
            children: [
              for (final level in LogLevel.values)
                _CountCard(level: level, count: logs.where((l) => l.level == level).length),
            ],
          ),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
              child: AdminSearchField(
                hint: 'Search events and user',
                onChanged: (q) => setState(() {
                  _query = q;
                  _page = 1;
                }),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: kAdminBorder),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<LogLevel?>(
                  value: _level,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  style: const TextStyle(fontSize: 12, color: kTextGrey),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('ALL')),
                    for (final l in LogLevel.values) DropdownMenuItem(value: l, child: Text(_levelName(l))),
                  ],
                  onChanged: (l) => setState(() {
                    _level = l;
                    _page = 1;
                  }),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          AdminCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              _LogTable(logs: pageItems),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: PageNumbers(page: page, pageCount: pageCount, onPageTap: (p) => setState(() => _page = p)),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({required this.level, required this.count});

  final LogLevel level;
  final int count;

  @override
  Widget build(BuildContext context) {
    final (icon, color, _, _) = _levelStyle[level]!;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kTextGrey),
      ),
      child: Column(children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 4),
        Text(_levelName(level), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        const SizedBox(height: 6),
        Text('$count', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

class _LogTable extends StatelessWidget {
  const _LogTable({required this.logs});
  final List<AdminLog> logs;

  static const _flex = [2, 2, 4, 2, 3];
  static const _heads = ['Timestamp', 'Level', 'Event', 'Source', 'User'];

  Widget _row(List<Widget> cells) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(children: [
          for (int i = 0; i < cells.length; i++)
            Expanded(
              flex: _flex[i],
              child: Align(alignment: i == 3 ? Alignment.center : Alignment.centerLeft, child: cells[i]),
            ),
        ]),
      );

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(fontSize: 11);
    final table = Column(children: [
      _row([for (final h in _heads) Text(h, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))]),
      if (logs.isEmpty)
        const Padding(padding: EdgeInsets.all(32), child: Text('No log entries found.', style: TextStyle(color: kTextGrey))),
      for (final l in logs) ...[
        const Divider(height: 1, color: kAdminBorder),
        _row([
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${l.time.year}-${_two(l.time.month)}-${_two(l.time.day)}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            Text('${_two(l.time.hour)}:${_two(l.time.minute)}:${_two(l.time.second)}', style: small),
          ]),
          _LevelBadge(l.level),
          Text(l.event, style: small),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kTextGrey),
            ),
            child: Text(l.source, style: const TextStyle(fontSize: 10)),
          ),
          Text(l.user, overflow: TextOverflow.ellipsis, style: small),
        ]),
      ],
    ]);

    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth >= 720) return table;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(width: 720, child: table),
      );
    });
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge(this.level);
  final LogLevel level;

  @override
  Widget build(BuildContext context) {
    final (icon, color, fill, border) = _levelStyle[level]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 11, color: color),
        const SizedBox(width: 3),
        Text(_levelName(level), style: TextStyle(fontSize: 9, color: color)),
      ]),
    );
  }
}
