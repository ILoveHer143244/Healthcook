import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../services/admin_dummy_data.dart';
import '../../widgets/app_image.dart';

/// Shared pieces of the admin pages (Figma "Admin Dashboard", "Admin User", ...).

enum AdminPage { dashboard, users, recipes, analytics, logs, settings }

const kAdminBorder = Color(0xFFD6D6D6);
const kAdminFieldFill = Color(0xFFF2F2F2);

/// Opens an admin page without the slide animation, so the sidebar feels like tabs.
void openAdminPage(BuildContext context, String route) {
  Navigator.of(context).pushReplacement(PageRouteBuilder(
    settings: RouteSettings(name: route),
    pageBuilder: (context, _, __) => Routes.table[route]!(context),
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
  ));
}

/// Asks "Log out?" and goes back to the admin Sign in page.
Future<void> adminLogOut(BuildContext context) async {
  final ok = await showConfirmDialog(context,
      title: 'Log out?', message: 'You will need to sign in again.', action: 'Log out');
  if (ok && context.mounted) {
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.adminLogin, (_) => false);
  }
}

Future<bool> showConfirmDialog(BuildContext context,
    {required String title, required String message, required String action}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: kRed),
          child: Text(action),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Short message at the bottom. A new message replaces the one still showing.
/// On a wide window it is a narrow box in the middle, so it never covers the sidebar.
void showAdminMessage(BuildContext context, String text) {
  final wide = MediaQuery.sizeOf(context).width >= 700;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating, width: wide ? 420 : null));
}

/// Sidebar on the left + the page on the right.
/// On a narrow window the sidebar moves into a menu (top-left button).
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.page, required this.child});

  final AdminPage page;
  final Widget child;

  static const sidebarBreakpoint = 900.0;

  @override
  Widget build(BuildContext context) {
    final body = Container(
      decoration: const BoxDecoration(gradient: kPageGradient),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 40),
        child: child,
      ),
    );

    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth >= sidebarBreakpoint) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Sidebar(page: page),
              const VerticalDivider(width: 1, color: kAdminBorder),
              Expanded(child: body),
            ],
          ),
        );
      }
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          title: const AdminLogo(),
          shape: const Border(bottom: BorderSide(color: kAdminBorder)),
        ),
        drawer: Drawer(backgroundColor: Colors.white, child: _Sidebar(page: page, inDrawer: true)),
        body: body,
      );
    });
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.page, this.inDrawer = false});

  final AdminPage page;
  final bool inDrawer;

  static const _items = [
    (AdminPage.dashboard, 'Dashboard', Icons.home_outlined, Routes.adminDashboard),
    (AdminPage.users, 'Users', Icons.group_outlined, Routes.adminUsers),
    (AdminPage.recipes, 'Recipe', Icons.menu_book_outlined, Routes.adminRecipes),
    (AdminPage.analytics, 'Analytics', Icons.insights_outlined, Routes.adminAnalytics),
    (AdminPage.logs, 'Logs', Icons.description_outlined, Routes.adminLogs),
    (AdminPage.settings, 'Settings', Icons.settings_outlined, Routes.adminSettings),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: inDrawer ? null : 210,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(padding: EdgeInsets.fromLTRB(20, 18, 12, 18), child: AdminLogo()),
            const Divider(height: 1, color: kAdminBorder),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  for (final (p, label, icon, route) in _items)
                    _SidebarItem(
                      label: label,
                      icon: icon,
                      selected: p == page,
                      onTap: () {
                        if (inDrawer) Navigator.pop(context);
                        if (p != page) openAdminPage(context, route);
                      },
                    ),
                ],
              ),
            ),
            const Divider(height: 1, color: kAdminBorder),
            _SidebarItem(
              label: 'Log out',
              icon: Icons.logout,
              color: kRed,
              onTap: () => adminLogOut(context),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.selected = false,
    this.color = kTextDark,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Material(
        color: selected ? const Color(0xFFE3F5EC) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(children: [
              Icon(icon, size: 20, color: selected ? kGreenText : color),
              const SizedBox(width: 12),
              Expanded(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      color: selected ? kGreenText : color,
                      fontWeight: selected || color == kRed ? FontWeight.w600 : FontWeight.w400,
                    )),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Small logo + "HEALTH COOK" (sidebar). Picture: app/assets/images/logo.png
class AdminLogo extends StatelessWidget {
  const AdminLogo({super.key, this.size = 44});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      AppImage('assets/images/logo.png', width: size, height: size, fit: BoxFit.contain),
      const SizedBox(width: 6),
      const Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('HEALTH COOK',
              style: TextStyle(fontFamily: kBrandFont, fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black)),
        ),
      ),
    ]);
  }
}

/// Page title, subtitle under it, and optional buttons on the right.
class AdminPageHeader extends StatelessWidget {
  const AdminPageHeader({super.key, required this.title, required this.subtitle, this.actions = const []});

  final String title;
  final String subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 10,
        spacing: 16,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kTextDark)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: kTextGrey)),
            ],
          ),
          if (actions.isNotEmpty) Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      ),
    );
  }
}

/// Puts [children] side by side; fewer per row on a narrow window.
/// [minWidth]: the smallest width one child may get before it moves to the next row.
class ResponsiveRow extends StatelessWidget {
  const ResponsiveRow({super.key, required this.children, this.minWidth = 200, this.spacing = 20, this.flex});

  final List<Widget> children;
  final double minWidth;
  final double spacing;

  /// Width share of each child when they all fit in one row (e.g. [3, 2]).
  final List<int>? flex;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final perRow = ((constraints.maxWidth + spacing) / (minWidth + spacing)).floor().clamp(1, children.length);
      final oneRow = perRow == children.length;
      final rows = <Widget>[];
      for (int start = 0; start < children.length; start += perRow) {
        final part = children.sublist(start, (start + perRow).clamp(0, children.length));
        rows.add(IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < perRow; i++) ...[
                if (i > 0) SizedBox(width: spacing),
                Expanded(
                  flex: oneRow && flex != null ? flex![i] : 1,
                  child: i < part.length ? part[i] : const SizedBox(),
                ),
              ],
            ],
          ),
        ));
      }
      return Column(children: [
        for (int i = 0; i < rows.length; i++) ...[if (i > 0) SizedBox(height: spacing), rows[i]],
      ]);
    });
  }
}

/// White box with a grey border and rounded corners.
class AdminCard extends StatelessWidget {
  const AdminCard({super.key, required this.child, this.padding = const EdgeInsets.all(20)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kAdminBorder),
      ),
      child: child,
    );
  }
}

/// Chart card: title + small grey subtitle, then the chart.
class ChartCard extends StatelessWidget {
  const ChartCard({super.key, required this.title, required this.subtitle, required this.child, this.badge});

  final String title;
  final String subtitle;
  final Widget child;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF9ADFC4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF5CC79E)),
                ),
                child: Text(badge!, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
              ),
          ]),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: kTextGrey)),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

/// Colors of the four number cards, left to right: mint, blue, purple, orange.
const kStatColors = [
  (Color(0xFFDDF3E8), Color(0xFFB4E3CB), Color(0xFF7DD3A8)),
  (Color(0xFFD8E9F4), Color(0xFFB3D3EA), Color(0xFF86BDE6)),
  (Color(0xFFE2DCEB), Color(0xFFB99BD6), Color(0xFFC38BE0)),
  (Color(0xFFF5E6D0), Color(0xFFEFCB93), Color(0xFFF0B465)),
];

/// The row of four number cards at the top of Dashboard and Analytics.
class StatCardRow extends StatelessWidget {
  const StatCardRow({super.key, required this.stats, required this.icons});

  final List<AdminStat> stats;
  final List<IconData> icons;

  @override
  Widget build(BuildContext context) {
    return ResponsiveRow(
      minWidth: 170,
      children: [
        for (int i = 0; i < stats.length; i++) _StatCard(stat: stats[i], icon: icons[i], colors: kStatColors[i % 4]),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat, required this.icon, required this.colors});

  final AdminStat stat;
  final IconData icon;
  final (Color, Color, Color) colors;

  @override
  Widget build(BuildContext context) {
    final (bg, border, iconBg) = colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Text(stat.change,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: stat.isDown ? kRed : const Color(0xFF2E9E4F),
                )),
          ),
          CircleAvatar(radius: 16, backgroundColor: iconBg, child: Icon(icon, size: 18, color: Colors.white)),
          const SizedBox(height: 8),
          Text(stat.value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(stat.label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: kTextGrey)),
        ],
      ),
    );
  }
}

/// White rounded search box ("Search by name or email..").
class AdminSearchField extends StatelessWidget {
  const AdminSearchField({super.key, required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: kHint, fontSize: 14),
        prefixIcon: const Icon(Icons.search, color: kTextGrey),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kAdminBorder)),
        focusedBorder:
            OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kGreen)),
      ),
    );
  }
}

/// Rounded filter chip ("ALL (8)", "Healthy Bowl"). Selected = mint.
class AdminChip extends StatelessWidget {
  const AdminChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFA8E8CF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? const Color(0xFF6FD0AA) : kAdminBorder),
        ),
        child: Text(label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? const Color(0xFF14724F) : kTextGrey,
            )),
      ),
    );
  }
}

/// Mint pill button with an icon ("+ ADD RECIPE", "Export").
class AdminMintButton extends StatelessWidget {
  const AdminMintButton({super.key, required this.label, required this.icon, required this.onPressed});

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF4CD4A3),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

/// Round user picture. Picture: app/assets/images/user_avatar.png
class AdminAvatar extends StatelessWidget {
  const AdminAvatar({super.key, this.size = 30});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(child: AppImage('assets/images/user_avatar.png', width: size, height: size));
  }
}

/// Label + rounded text field used on the admin Sign in, Add Staff and Settings pages.
class AdminField extends StatelessWidget {
  const AdminField({
    super.key,
    required this.label,
    this.hint,
    this.helper,
    this.controller,
    this.obscureText = false,
    this.readOnly = false,
    this.filled = false,
  });

  final String label;
  final String? hint;

  /// Small grey line under the label ("This is how your name appears...").
  final String? helper;
  final TextEditingController? controller;
  final bool obscureText;
  final bool readOnly;

  /// Grey filled field (Settings) instead of a white one with a border.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: color));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontSize: filled ? 14 : 12, fontWeight: filled ? FontWeight.w700 : FontWeight.w600)),
        if (helper != null) ...[
          const SizedBox(height: 4),
          Text(helper!, style: const TextStyle(fontSize: 11, color: kTextGrey)),
        ],
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          readOnly: readOnly,
          style: TextStyle(fontSize: 13, color: readOnly ? kTextGrey : kTextDark),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: kHint, fontSize: 12),
            isDense: true,
            filled: filled,
            fillColor: kAdminFieldFill,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            enabledBorder: border(kAdminBorder),
            focusedBorder: border(readOnly ? kAdminBorder : kGreen),
          ),
        ),
      ],
    );
  }
}

/// Food photo on the left half, form on the right half (admin Sign in, Add Staff).
/// On a narrow window only the form is shown. Picture: app/assets/images/admin_login.jpg
class AdminSplitPage extends StatelessWidget {
  const AdminSplitPage({super.key, required this.child, this.formWidth = 420});

  final Widget child;
  final double formWidth;

  @override
  Widget build(BuildContext context) {
    final form = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: formWidth), child: child),
      ),
    );
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(builder: (context, constraints) {
        if (constraints.maxWidth < 800) return form;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(fit: StackFit.expand, children: [
                const AppImage('assets/images/admin_login.jpg'),
                Container(color: const Color(0x5535C995)), // green tint over the photo
              ]),
            ),
            Expanded(child: form),
          ],
        );
      }),
    );
  }
}

/// "Jul 1, 2026"
String formatDate(DateTime d) {
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${m[d.month - 1]} ${d.day}, ${d.year}';
}

/// "1,203"
String formatCount(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
