import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../services/admin_dummy_data.dart';
import 'admin_charts.dart';
import 'admin_widgets.dart';

/// Figma "Admin Dashboard": number cards, two growth charts and Recent Signups.
/// Later: GET /api/admin/stats and GET /api/admin/users?sort=newest
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final recent = [...AdminDummyData.users]..sort((a, b) => b.joined.compareTo(a.joined));

    return AdminShell(
      page: AdminPage.dashboard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AdminPageHeader(title: 'Dashboard', subtitle: 'Overview of HealthCook System'),
          const StatCardRow(
            stats: AdminDummyData.dashboardStats,
            icons: [Icons.group_outlined, Icons.menu_book_outlined, Icons.camera_alt_outlined, Icons.calendar_month_outlined],
          ),
          const SizedBox(height: 28),
          const ResponsiveRow(
            minWidth: 320,
            children: [
              ChartCard(
                title: 'User Growth',
                subtitle: 'New signups per month',
                badge: '+211% YTD',
                child: LineChart(
                  lines: [ChartLine(AdminDummyData.monthlySignups, color: kTextDark, width: 1.2)],
                  labels: AdminDummyData.months,
                  maxY: 1400,
                ),
              ),
              ChartCard(
                title: 'Signups This Week',
                subtitle: 'New signups per day',
                child: BarChart(
                  values: AdminDummyData.dailySignups,
                  labels: AdminDummyData.weekdays,
                  maxY: 1400,
                  showYAxis: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          AdminCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Row(children: [
                    Icon(Icons.trending_up, size: 20),
                    SizedBox(width: 10),
                    Text('Recent Signups', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  ]),
                ),
                for (final u in recent.take(5)) ...[
                  const Divider(height: 1, color: kAdminBorder),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(children: [
                      const AdminAvatar(size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(u.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                            Text(u.email,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, color: kTextGrey)),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 90,
                        child: Text(formatDate(u.joined),
                            textAlign: TextAlign.right, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                      ),
                      SizedBox(
                        width: 70,
                        child: Text(u.statusLabel,
                            textAlign: TextAlign.right, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                      ),
                    ]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
