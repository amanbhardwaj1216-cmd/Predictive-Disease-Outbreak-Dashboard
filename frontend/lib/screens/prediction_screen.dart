import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:outbreak_dashboard/providers/prediction_provider.dart';
import 'package:outbreak_dashboard/theme/app_theme.dart';
import 'package:outbreak_dashboard/widgets/glass_card.dart';
import 'package:outbreak_dashboard/widgets/risk_badge.dart';

class PredictionScreen extends StatefulWidget {
  const PredictionScreen({super.key});

  @override
  State<PredictionScreen> createState() => _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PredictionProvider>(context, listen: false).fetchPredictions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PredictionProvider>(
      builder: (context, predProv, _) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Run New Prediction ──────────────────────────────────────
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.auto_awesome,
                              color: AppTheme.primary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          '48-Hour Prediction',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Analyze current data to predict disease outbreak probability for the next 48 hours.',
                      style:
                          TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: predProv.isLoading
                            ? null
                            : () => predProv.runPrediction(),
                        icon: predProv.isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.play_arrow_rounded,
                                color: Colors.white),
                        label: Text(
                          predProv.isLoading
                              ? 'Analyzing...'
                              : 'Run Prediction',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Latest Prediction Result ────────────────────────────────
            if (predProv.latestPrediction != null) ...[
              _buildResultCard(predProv.latestPrediction!),
              const SizedBox(height: 24),
            ],

            // ── Prediction History ──────────────────────────────────────
            if (predProv.predictions.isNotEmpty) ...[
              const Text(
                'Prediction History',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ...predProv.predictions.skip(1).take(10).map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildHistoryTile(p),
                    ),
                  ),
            ],

            if (predProv.predictions.isEmpty && !predProv.isLoading)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Column(
                    children: [
                      Icon(Icons.analytics_outlined,
                          size: 60, color: AppTheme.textSecondary.withOpacity(0.4)),
                      const SizedBox(height: 12),
                      const Text(
                        'No predictions yet',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Run your first prediction above',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildResultCard(Map<String, dynamic> pred) {
    final risk = pred['risk_level'] ?? 'Low';
    final probability = (pred['probability'] ?? 0).toDouble();
    final predictedCases = pred['predicted_cases'] ?? 0;
    final factors = List<String>.from(pred['factors'] ?? []);
    final location = pred['location_name'] ?? 'All Regions';

    return GlassCard(
      gradient: _gradientForRisk(risk),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Latest Result',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                RiskBadge(level: risk, large: true),
              ],
            ),
            const SizedBox(height: 20),

            // Probability circle
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: CircularProgressIndicator(
                      value: probability,
                      strokeWidth: 8,
                      backgroundColor: Colors.white24,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(probability * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Text(
                        'Probability',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Stats row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _resultStat('Predicted Cases', '$predictedCases'),
                _resultStat('Location', location),
              ],
            ),
            const SizedBox(height: 16),

            // Factors
            if (factors.isNotEmpty) ...[
              const Text('Contributing Factors',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  )),
              const SizedBox(height: 8),
              ...factors.map((f) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.arrow_right, color: Colors.white60, size: 16),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(f,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 13)),
                        ),
                      ],
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _resultStat(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ],
    );
  }

  Widget _buildHistoryTile(Map<String, dynamic> pred) {
    final risk = pred['risk_level'] ?? 'Low';
    final probability = (pred['probability'] ?? 0).toDouble();
    final location = pred['location_name'] ?? '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.riskColor(risk).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.analytics, color: AppTheme.riskColor(risk), size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(location,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 2),
                Text(
                  '${(probability * 100).toStringAsFixed(0)}% probability',
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          RiskBadge(level: risk),
        ],
      ),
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
}
