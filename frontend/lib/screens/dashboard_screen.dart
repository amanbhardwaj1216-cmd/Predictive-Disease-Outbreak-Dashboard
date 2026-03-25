import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:outbreak_dashboard/providers/dashboard_provider.dart';
import 'package:outbreak_dashboard/theme/app_theme.dart';
import 'package:outbreak_dashboard/widgets/stat_card.dart';
import 'package:outbreak_dashboard/widgets/risk_badge.dart';
import 'package:outbreak_dashboard/widgets/glass_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DashboardProvider>(context, listen: false).fetchDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, dash, _) {
        if (dash.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primary),
          );
        }

        return RefreshIndicator(
          color: AppTheme.primary,
          onRefresh: () => dash.fetchDashboard(),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // ── Risk Level Hero Card ──────────────────────────────────
              GlassCard(
                gradient: _gradientForRisk(dash.riskLevel),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _iconForRisk(dash.riskLevel),
                            color: Colors.white,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Current Risk Level',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            dash.riskLevel.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                          const Spacer(),
                          RiskBadge(level: dash.riskLevel, large: true),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Stats Grid ────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Total Cases',
                      value: '${dash.totalCases}',
                      icon: Icons.local_hospital_rounded,
                      color: AppTheme.accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Hotspots',
                      value: '${dash.hotspotCount}',
                      icon: Icons.location_on_rounded,
                      color: AppTheme.warning,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Growth Rate',
                      value: '${(dash.caseGrowthRate * 100).toStringAsFixed(1)}%',
                      icon: Icons.trending_up_rounded,
                      color: dash.caseGrowthRate > 0.3
                          ? AppTheme.danger
                          : AppTheme.success,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Alerts',
                      value: '${dash.recentAlerts}',
                      icon: Icons.notification_important_rounded,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Water Quality Section ─────────────────────────────────
              Text(
                'Water Quality',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _waterRow(
                          'Status', dash.waterStatus, _waterStatusColor(dash.waterStatus)),
                      const Divider(color: AppTheme.divider, height: 24),
                      _waterRow('Avg pH', dash.avgPh.toStringAsFixed(2), null),
                      const Divider(color: AppTheme.divider, height: 24),
                      _waterRow(
                          'Avg Turbidity', '${dash.avgTurbidity.toStringAsFixed(1)} NTU', null),
                      const Divider(color: AppTheme.divider, height: 24),
                      _waterRow(
                          'Avg Bacteria', '${dash.avgBacteria.toStringAsFixed(0)} CFU/mL', null),
                      const Divider(color: AppTheme.divider, height: 24),
                      _waterRow(
                        'Contamination Index',
                        dash.contaminationIndex.toStringAsFixed(3),
                        dash.contaminationIndex > 0.6
                            ? AppTheme.danger
                            : dash.contaminationIndex > 0.3
                                ? AppTheme.warning
                                : AppTheme.success,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _waterRow(String label, String value, Color? valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppTheme.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  LinearGradient _gradientForRisk(String level) {
    switch (level.toLowerCase()) {
      case 'high':
        return AppTheme.dangerGradient;
      case 'medium':
        return const LinearGradient(
            colors: [Color(0xFFFFB347), Color(0xFFFF8C00)]);
      default:
        return AppTheme.successGradient;
    }
  }

  IconData _iconForRisk(String level) {
    switch (level.toLowerCase()) {
      case 'high':
        return Icons.dangerous_rounded;
      case 'medium':
        return Icons.warning_rounded;
      default:
        return Icons.verified_rounded;
    }
  }

  Color _waterStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'poor':
        return AppTheme.danger;
      case 'moderate':
        return AppTheme.warning;
      default:
        return AppTheme.success;
    }
  }
}
