import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../services/admin_dummy_data.dart';
import 'admin_widgets.dart';

/// Figma "Admin User": status chips, search, and the users table.
/// Later: GET /api/admin/users (never returns health conditions or allergies),
/// and PUT /api/admin/users/:id/status instead of deleting.
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

enum _Sort { newest, oldest, name }

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _users = [...AdminDummyData.users];
  UserStatus? _status; // null = ALL
  String _query = '';
  _Sort _sort = _Sort.newest;

  List<AdminUser> get _shown {
    final q = _query.toLowerCase();
    final list = _users
        .where((u) => _status == null || u.status == _status)
        .where((u) => u.name.toLowerCase().contains(q) || u.email.toLowerCase().contains(q))
        .toList();
    list.sort(switch (_sort) {
      _Sort.newest => (a, b) => b.joined.compareTo(a.joined),
      _Sort.oldest => (a, b) => a.joined.compareTo(b.joined),
      _Sort.name => (a, b) => a.name.compareTo(b.name),
    });
    return list;
  }

  Future<void> _delete(AdminUser u) async {
    final ok = await showConfirmDialog(context,
        title: 'Delete ${u.name}?', message: 'This removes the account and its data.', action: 'Delete');
    if (!ok || !mounted) return;
    setState(() => _users.remove(u));
    showAdminMessage(context, '${u.name} was deleted.');
  }

  @override
  Widget build(BuildContext context) {
    int count(UserStatus? s) => s == null ? _users.length : _users.where((u) => u.status == s).length;
    final shown = _shown;

    return AdminShell(
      page: AdminPage.users,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminPageHeader(
            title: 'Users',
            subtitle: 'Total Register Users',
            actions: [
              AdminMintButton(
                label: 'ADD STAFF',
                icon: Icons.add,
                onPressed: () => Navigator.pushNamed(context, Routes.adminAddStaff),
              ),
            ],
          ),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (label, status) in [
              ('ALL', null),
              ('ACTIVE', UserStatus.active),
              ('INACTIVE', UserStatus.inactive),
              ('BANNED', UserStatus.banned),
            ])
              AdminChip(
                label: '$label (${count(status)})',
                selected: _status == status,
                onTap: () => setState(() => _status = status),
              ),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
              child: AdminSearchField(hint: 'Search by name or email..', onChanged: (q) => setState(() => _query = q)),
            ),
            const SizedBox(width: 10),
            PopupMenuButton<_Sort>(
              tooltip: 'Sort users',
              initialValue: _sort,
              onSelected: (s) => setState(() => _sort = s),
              itemBuilder: (_) => const [
                PopupMenuItem(value: _Sort.newest, child: Text('Newest first')),
                PopupMenuItem(value: _Sort.oldest, child: Text('Oldest first')),
                PopupMenuItem(value: _Sort.name, child: Text('Name A-Z')),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: kAdminBorder),
                ),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.filter_alt_outlined, size: 18, color: kTextGrey),
                  SizedBox(width: 6),
                  Text('FILTER', style: TextStyle(fontSize: 12, color: kTextGrey)),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          AdminCard(
            padding: EdgeInsets.zero,
            child: _Table(users: shown, onDelete: _delete),
          ),
        ],
      ),
    );
  }
}

class _Table extends StatelessWidget {
  const _Table({required this.users, required this.onDelete});

  final List<AdminUser> users;
  final ValueChanged<AdminUser> onDelete;

  static const _flex = [4, 2, 2, 1, 1, 1];
  static const _heads = ['USER', 'STATUS', 'JOINED', 'RECIPE', 'SCAN', 'ACTION'];

  Widget _row(List<Widget> cells, {double vertical = 12}) => Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: vertical),
        child: Row(children: [
          for (int i = 0; i < cells.length; i++)
            Expanded(flex: _flex[i], child: i == 0 ? cells[i] : Center(child: cells[i])),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    const bold = TextStyle(fontSize: 11, fontWeight: FontWeight.w600);
    final table = Column(
      children: [
        _row([
          for (int i = 0; i < _heads.length; i++)
            Padding(
              padding: EdgeInsets.only(left: i == 0 ? 40 : 0),
              child: Text(_heads[i], style: bold.copyWith(fontSize: 10)),
            ),
        ], vertical: 14),
        if (users.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text('No users found.', style: TextStyle(color: kTextGrey)),
          ),
        for (final u in users) ...[
          const Divider(height: 1, color: kAdminBorder),
          _row([
            Row(children: [
              const AdminAvatar(),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(u.name, overflow: TextOverflow.ellipsis, style: bold.copyWith(fontSize: 13)),
                    Text(u.email,
                        overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: kTextGrey)),
                  ],
                ),
              ),
            ]),
            Text(u.statusLabel, style: bold.copyWith(color: u.status == UserStatus.banned ? kRed : kTextDark)),
            Text(formatDate(u.joined), style: bold),
            Text('${u.recipes}', style: bold),
            Text('${u.scans}', style: bold),
            IconButton(
              tooltip: 'Delete ${u.name}',
              onPressed: () => onDelete(u),
              icon: const Icon(Icons.delete_outline, color: kRed, size: 20),
            ),
          ], vertical: 6),
        ],
      ],
    );

    // Keep the columns readable on a narrow window: scroll the table sideways.
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth >= 720) return table;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(width: 720, child: table),
      );
    });
  }
}
