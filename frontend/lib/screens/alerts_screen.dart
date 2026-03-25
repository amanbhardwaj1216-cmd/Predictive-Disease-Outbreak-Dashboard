import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:outbreak_dashboard/providers/alert_provider.dart';
import 'package:outbreak_dashboard/theme/app_theme.dart';
import 'package:outbreak_dashboard/widgets/risk_badge.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AlertProvider>(context, listen: false).fetchAlerts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AlertProvider>(
      builder: (context, alertProv, _) {
        if (alertProv.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primary),
          );
        }

        if (alertProv.alerts.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.notifications_none_rounded,
                    size: 72, color: AppTheme.textSecondary.withOpacity(0.3)),
                const SizedBox(height: 16),
                const Text(
                  'No alerts yet',
                  style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Alerts will appear here when risk levels\nare elevated',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            // ── Header bar ───────────────────────────────────────────────
            if (alertProv.unreadCount > 0)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Text(
                      '${alertProv.unreadCount} unread alert${alertProv.unreadCount > 1 ? "s" : ""}',
                      style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => alertProv.markAllRead(),
                      child: const Text(
                        'Mark all read',
                        style: TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

            // ── Alert List ───────────────────────────────────────────────
            Expanded(
              child: RefreshIndicator(
                color: AppTheme.primary,
                onRefresh: () => alertProv.fetchAlerts(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: alertProv.alerts.length,
                  itemBuilder: (context, index) {
                    final alert = alertProv.alerts[index];
                    return _buildAlertTile(alert, alertProv);
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAlertTile(Map<String, dynamic> alert, AlertProvider provider) {
    final severity = alert['severity'] ?? 'Low';
    final isRead = alert['is_read'] == true;
    final message = alert['message'] ?? '';
    final alertType = alert['alert_type'] ?? 'system';
    final location = alert['location_name'] ?? '';
    final createdAt = alert['created_at'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isRead ? AppTheme.card : AppTheme.card.withOpacity(0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isRead
              ? AppTheme.divider.withOpacity(0.3)
              : AppTheme.riskColor(severity).withOpacity(0.3),
          width: isRead ? 1 : 1.5,
        ),
        boxShadow: isRead
            ? []
            : [
                BoxShadow(
                  color: AppTheme.riskColor(severity).withOpacity(0.08),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            if (!isRead) {
              provider.markAsRead(alert['id']);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Icon
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppTheme.riskColor(severity).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _alertIcon(alertType),
                        color: AppTheme.riskColor(severity),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Type & location
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _alertTitle(alertType),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: isRead
                                  ? AppTheme.textSecondary
                                  : AppTheme.textPrimary,
                            ),
                          ),
                          if (location.isNotEmpty)
                            Text(
                              location,
                              style: const TextStyle(
                                  color: AppTheme.textSecondary, fontSize: 12),
                            ),
                        ],
                      ),
                    ),
                    RiskBadge(level: severity),
                    if (!isRead) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppTheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  style: TextStyle(
                    color: isRead ? AppTheme.textSecondary : AppTheme.textPrimary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                if (createdAt.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    _formatTime(createdAt),
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _alertIcon(String type) {
    switch (type) {
      case 'outbreak_prediction':
        return Icons.warning_amber_rounded;
      case 'water_quality':
        return Icons.water_drop;
      default:
        return Icons.info_outline;
    }
  }

  String _alertTitle(String type) {
    switch (type) {
      case 'outbreak_prediction':
        return 'Outbreak Prediction Alert';
      case 'water_quality':
        return 'Water Quality Alert';
      default:
        return 'System Alert';
    }
  }

  String _formatTime(String iso) {
    try {
      final dt = DateTime.parse(iso);
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return iso;
    }
  }
}
