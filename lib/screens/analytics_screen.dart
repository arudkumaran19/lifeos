import 'package:material_ui/material_ui.dart';

import '../core/state/life_store.dart';
import '../core/theme/app_theme.dart';
import '../widgets/charts.dart';
import '../widgets/common_widgets.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key, required this.store});
  final LifeStore store;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _rangeDays = 30;

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    final store = widget.store;
    final (curr, prev) = store.trendSeries(_rangeDays);
    final allocation = store.categoryAllocation;
    final totalHours = (allocation.values.fold<double>(0, (s, v) => s + v) / 60).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics & Insights')),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            children: [
              ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Range selector
                    Row(
                      children: [7, 30, 90].map((d) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('${d}d'),
                            selected: _rangeDays == d,
                            onSelected: (_) => setState(() => _rangeDays = d),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Radar chart
                    SurfaceCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(
                            title: 'Productivity Radar',
                            subtitle: 'Balance across 6 personal dimensions',
                          ),
                          const SizedBox(height: 8),
                          RadarChartView(dimensions: store.radarDimensions, height: 245),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Trend line chart
                    SurfaceCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionHeader(
                            title: 'Momentum Trend ($_rangeDays days)',
                            subtitle: 'Solid: current · Dashed: previous period',
                          ),
                          const SizedBox(height: 8),
                          TrendLineChart(current: curr, previous: prev, height: 170),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Bar chart
                    SurfaceCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: SectionHeader(
                                  title: 'Weekly Completions vs Deferred',
                                  subtitle: 'Last 7 days activity breakdown',
                                ),
                              ),
                              StatusPill(label: 'Done', color: c.cobalt),
                              const SizedBox(width: 6),
                              StatusPill(label: 'Defer', color: c.amber),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ActivityBarChart(metrics: store.weeklyBarMetrics),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Donut chart
                    SurfaceCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(
                            title: 'Time Allocation',
                            subtitle: 'Distribution by life category (30 days)',
                          ),
                          const SizedBox(height: 14),
                          DonutChartView(
                            data: allocation,
                            centerValue: '${totalHours}h',
                            centerLabel: 'LOGGED',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Heatmap
                    SurfaceCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(
                            title: 'Consistency Heatmap',
                            subtitle: 'Combined task + habit density (12 weeks)',
                          ),
                          const SizedBox(height: 12),
                          ContributionHeatmap(values: store.heatmap84Days, accent: c.emerald),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    const SectionHeader(
                      title: 'Personalized Insights',
                      subtitle: 'Derived live from your activity event stream',
                    ),
                    const SizedBox(height: 10),
                    ...store.insights.map((ins) {
                      final col = switch (ins.accentKey) {
                        'emerald' => c.emerald,
                        'cobalt' => c.cobalt,
                        'amber' => c.amber,
                        'coral' => c.coral,
                        _ => c.teal,
                      };
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SurfaceCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  StatusPill(label: ins.title, color: col),
                                  const Spacer(),
                                  Text(
                                    ins.metricBadge,
                                    style: TextStyle(
                                      color: c.inkMuted,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                ins.summary,
                                style: TextStyle(color: c.ink, fontSize: 13.5, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Recommendation: ${ins.recommendation}',
                                style: TextStyle(color: c.inkMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
