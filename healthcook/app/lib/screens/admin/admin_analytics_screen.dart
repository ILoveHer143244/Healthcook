import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../services/admin_dummy_data.dart';
import 'admin_charts.dart';
import 'admin_widgets.dart';

/// Figma "Admin Analytics": number cards, growth line, feature-usage ring, retention,
/// peak hours and the top recipes. Aggregated numbers only, never anyone's health data.
/// Later: GET /api/admin/stats?range=...
class AdminAnalyticsScreen extends StatelessWidget {
  const AdminAnalyticsScreen({super.key});

  static const _usageColors = [
    kChartGreen,
    Color(0xFFB04FE0), // Food Scanner
    Color(0xFFF2D94E), // Meal Planner
    Color(0xFF3550DC), // Wellness
    Color(0xFFB5B5B5), // Profile
  ];

  static const _retentionColors = [Color(0xFFF2D94E), kChartGreen, Color(0xFF7B2FBE)];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const monthNames = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];

    return AdminShell(
      page: AdminPage.analytics,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminPageHeader(
            title: 'ANALYTICS',
            subtitle: 'Platform performance — ${monthNames[now.month - 1]} ${now.year}',
          ),
          const StatCardRow(
            stats: AdminDummyData.analyticsStats,
            icons: [
              Icons.visibility_outlined,
              Icons.timer_outlined,
              Icons.camera_alt_outlined,
              Icons.calendar_month_outlined,
            ],
          ),
          const SizedBox(height: 28),
          const ResponsiveRow(
            minWidth: 260,
            flex: [2, 1],
            children: [
              ChartCard(
                title: 'Growth Overview',
                subtitle: 'Users & sessions Jan–Jul',
                child: LineChart(
                  lines: [ChartLine(AdminDummyData.monthlySessions)],
                  labels: AdminDummyData.months,
                  maxY: 6000,
                  height: 240,
                ),
              ),
              ChartCard(
                title: 'Feature Usage',
                subtitle: '% of total interactions',
                child: DonutChart(parts: AdminDummyData.featureUsage, colors: _usageColors, size: 140),
              ),
            ],
          ),
          const SizedBox(height: 28),
          ResponsiveRow(
            minWidth: 300,
            children: [
              ChartCard(
                title: 'User Retention',
                subtitle: 'Day 1 / Day 7 / Day 30 retention by cohort',
                child: Column(children: [
                  LineChart(
                    lines: [
                      for (int i = 0; i < AdminDummyData.retention.length; i++)
                        ChartLine(AdminDummyData.retention[i].$2, color: _retentionColors[i]),
                    ],
                    labels: AdminDummyData.weeks,
                    maxY: 100,
                    yFormat: (v) => '${v.round()}%',
                    height: 180,
                  ),
                  const SizedBox(height: 8),
                  ChartLegend(items: [
                    for (int i = 0; i < AdminDummyData.retention.length; i++)
                      (AdminDummyData.retention[i].$1, _retentionColors[i]),
                  ]),
                ]),
              ),
              const ChartCard(
                title: 'Peak Activity Hours',
                subtitle: 'Average active users by time of day',
                child: BarChart(
                  values: AdminDummyData.activeByHour,
                  labels: AdminDummyData.hours,
                  maxY: 1400,
                  height: 200,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const _TopRecipes(),
        ],
      ),
    );
  }
}

class _TopRecipes extends StatelessWidget {
  const _TopRecipes();

  @override
  Widget build(BuildContext context) {
    const recipes = AdminDummyData.topRecipes;
    final maxViews = recipes.map((r) => r.views).reduce((a, b) => a > b ? a : b);
    const grey = TextStyle(fontSize: 11, color: kTextGrey);

    return AdminCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Top Performing Recipes', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Ranked by views this month', style: grey),
              ],
            ),
          ),
          for (int i = 0; i < recipes.length; i++) ...[
            const Divider(height: 1, color: kAdminBorder),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: LayoutBuilder(builder: (context, constraints) {
                final wide = constraints.maxWidth >= 600;
                final r = recipes[i];
                return Row(children: [
                  SizedBox(width: 22, child: Text('${i + 1}', style: grey)),
                  Expanded(
                    child: Text(r.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  ),
                  const Icon(Icons.visibility_outlined, size: 15, color: kTextGrey),
                  const SizedBox(width: 4),
                  SizedBox(width: 46, child: Text(formatCount(r.views), style: grey)),
                  if (wide) SizedBox(width: 80, child: Text('${formatCount(r.saves)} saves', style: grey)),
                  const Icon(Icons.star, size: 14, color: Color(0xFFF2C53D)),
                  const SizedBox(width: 2),
                  SizedBox(
                    width: 30,
                    child: Text('${r.rating}', style: const TextStyle(fontSize: 11, color: Color(0xFFC9A100))),
                  ),
                  if (wide)
                    SizedBox(
                      width: 80,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: r.views / maxViews,
                          minHeight: 7,
                          color: kChartGreen,
                          backgroundColor: const Color(0xFFBDBDBD),
                        ),
                      ),
                    ),
                ]);
              }),
            ),
          ],
        ],
      ),
    );
  }
}
