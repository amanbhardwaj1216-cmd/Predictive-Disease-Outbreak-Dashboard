import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:outbreak_dashboard/providers/data_provider.dart';
import 'package:outbreak_dashboard/theme/app_theme.dart';
import 'package:outbreak_dashboard/widgets/glass_card.dart';

class DataInputScreen extends StatefulWidget {
  const DataInputScreen({super.key});

  @override
  State<DataInputScreen> createState() => _DataInputScreenState();
}

class _DataInputScreenState extends State<DataInputScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Hospital form controllers
  final _hospFormKey = GlobalKey<FormState>();
  final _casesCtrl = TextEditingController();
  final _symptomsCtrl = TextEditingController();
  final _hospLatCtrl = TextEditingController();
  final _hospLngCtrl = TextEditingController();
  final _hospLocCtrl = TextEditingController();

  // Water form controllers
  final _waterFormKey = GlobalKey<FormState>();
  final _phCtrl = TextEditingController();
  final _turbidityCtrl = TextEditingController();
  final _bacteriaCtrl = TextEditingController();
  final _waterLatCtrl = TextEditingController();
  final _waterLngCtrl = TextEditingController();
  final _waterLocCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _casesCtrl.dispose();
    _symptomsCtrl.dispose();
    _hospLatCtrl.dispose();
    _hospLngCtrl.dispose();
    _hospLocCtrl.dispose();
    _phCtrl.dispose();
    _turbidityCtrl.dispose();
    _bacteriaCtrl.dispose();
    _waterLatCtrl.dispose();
    _waterLngCtrl.dispose();
    _waterLocCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Tab Bar ─────────────────────────────────────────────────────
        Container(
          margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(14),
          ),
          child: TabBar(
            controller: _tabCtrl,
            indicator: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            labelColor: Colors.white,
            unselectedLabelColor: AppTheme.textSecondary,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            tabs: const [
              Tab(text: '🏥  Hospital Data'),
              Tab(text: '💧  Water Quality'),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // ── Tab Views ───────────────────────────────────────────────────
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              _buildHospitalForm(),
              _buildWaterForm(),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Hospital Form ──────────────────────────────────────────────────────

  Widget _buildHospitalForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _hospFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Report Hospital Cases',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 6),
            const Text(
              'Submit daily case reports for disease tracking',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _casesCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Number of Cases',
                prefixIcon: Icon(Icons.people, color: AppTheme.textSecondary),
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _symptomsCtrl,
              decoration: const InputDecoration(
                labelText: 'Symptoms (comma-separated)',
                prefixIcon:
                    Icon(Icons.medical_services, color: AppTheme.textSecondary),
                hintText: 'e.g. fever, diarrhea, vomiting',
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _hospLocCtrl,
              decoration: const InputDecoration(
                labelText: 'Location Name',
                prefixIcon:
                    Icon(Icons.location_city, color: AppTheme.textSecondary),
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _hospLatCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Latitude'),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _hospLngCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Longitude'),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            _submitButton(isHospital: true),
          ],
        ),
      ),
    );
  }

  // ─── Water Form ─────────────────────────────────────────────────────────

  Widget _buildWaterForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _waterFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Report Water Quality',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 6),
            const Text(
              'Submit water sampling results for contamination analysis',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _phCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'pH Level (0-14)',
                prefixIcon: Icon(Icons.science, color: AppTheme.textSecondary),
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _turbidityCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Turbidity (NTU)',
                prefixIcon:
                    Icon(Icons.water_drop, color: AppTheme.textSecondary),
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _bacteriaCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Bacteria Level (CFU/mL)',
                prefixIcon: Icon(Icons.bug_report, color: AppTheme.textSecondary),
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _waterLocCtrl,
              decoration: const InputDecoration(
                labelText: 'Sampling Location',
                prefixIcon:
                    Icon(Icons.location_city, color: AppTheme.textSecondary),
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _waterLatCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Latitude'),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _waterLngCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Longitude'),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            _submitButton(isHospital: false),
          ],
        ),
      ),
    );
  }

  Widget _submitButton({required bool isHospital}) {
    return Consumer<DataProvider>(
      builder: (context, dataProv, _) {
        // Show success message
        if (dataProv.successMessage != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(dataProv.successMessage!),
                backgroundColor: AppTheme.success,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            );
            dataProv.clearMessages();
          });
        }

        return SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: dataProv.isLoading
                ? null
                : () async {
                    if (isHospital) {
                      if (!_hospFormKey.currentState!.validate()) return;
                      await dataProv.submitHospitalData(
                        casesCount: int.tryParse(_casesCtrl.text) ?? 0,
                        symptoms: _symptomsCtrl.text,
                        lat: double.tryParse(_hospLatCtrl.text) ?? 0,
                        lng: double.tryParse(_hospLngCtrl.text) ?? 0,
                        locationName: _hospLocCtrl.text,
                      );
                    } else {
                      if (!_waterFormKey.currentState!.validate()) return;
                      await dataProv.submitWaterData(
                        ph: double.tryParse(_phCtrl.text) ?? 7,
                        turbidity: double.tryParse(_turbidityCtrl.text) ?? 0,
                        bacteriaLevel:
                            double.tryParse(_bacteriaCtrl.text) ?? 0,
                        lat: double.tryParse(_waterLatCtrl.text) ?? 0,
                        lng: double.tryParse(_waterLngCtrl.text) ?? 0,
                        locationName: _waterLocCtrl.text,
                      );
                    }
                  },
            icon: dataProv.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.send_rounded, color: Colors.white),
            label: Text(
              dataProv.isLoading ? 'Submitting...' : 'Submit Report',
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isHospital ? AppTheme.primary : AppTheme.secondary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        );
      },
    );
  }
}
