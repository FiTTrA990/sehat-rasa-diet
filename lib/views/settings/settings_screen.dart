import 'package:flutter/material.dart';
import '../../models/user_profile.dart';
import '../../presenters/settings_presenter.dart';
import '../../theme/app_theme.dart';
import '../../widgets/luxury_effects.dart';

class SettingsScreen extends StatefulWidget {
  final SettingsPresenter presenter;
  final void Function(UserProfile updated) onProfileSaved;
  final VoidCallback onResetOnboarding;

  const SettingsScreen({
    super.key,
    required this.presenter,
    required this.onProfileSaved,
    required this.onResetOnboarding,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Gender _gender;
  late TextEditingController _weightCtrl;
  late TextEditingController _heightCtrl;
  late TextEditingController _ageCtrl;

  @override
  void initState() {
    super.initState();
    final p = widget.presenter.profile;
    _gender = p.gender;
    _weightCtrl = TextEditingController(text: p.weightKg.toStringAsFixed(1));
    _heightCtrl = TextEditingController(text: p.heightCm.toStringAsFixed(1));
    _ageCtrl = TextEditingController(text: p.ageYears.toString());
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    final weight = double.tryParse(_weightCtrl.text.replaceAll(',', '.'));
    final height = double.tryParse(_heightCtrl.text.replaceAll(',', '.'));
    final age = int.tryParse(_ageCtrl.text);

    if (weight == null ||
        weight < 25 ||
        weight > 250 ||
        height == null ||
        height < 100 ||
        height > 240 ||
        age == null ||
        age < 10 ||
        age > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Pastikan berat, tinggi, dan usia berada pada rentang valid.'),
        ),
      );
      return;
    }

    final updated = UserProfile(
      gender: _gender,
      weightKg: weight,
      heightCm: height,
      ageYears: age,
    );
    await widget.presenter.updateProfile(updated);
    widget.onProfileSaved(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profil & catatan berat badan berhasil diperbarui!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.presenter,
      builder: (context, _) {
        final logs = widget.presenter.weightLogs;
        final reminders = widget.presenter.reminders;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Setting Profil Diet'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              // 1. Grafik Progres Berat Badan
              LuxuryTapCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'PROGRES BERAT BADAN',
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryOrange,
                          ),
                        ),
                        Text(
                          '${logs.length} catatan',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    WeightTrendChart(logs: logs),
                    const SizedBox(height: 6),
                    const Text(
                      'Setiap kali kamu memperbarui berat badan di bawah, grafik progres akan tercatat otomatis.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 2. Atur Ulang Data Awal
              LuxuryTapCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'ATUR ULANG DATA AWAL',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryOrange,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Perubahan data langsung memperbarui perhitungan berat badan ideal, saran diet, dan olahraga.',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13.5,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Gender',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<Gender>(
                      style: ButtonStyle(
                        backgroundColor:
                            WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) {
                            return AppTheme.softPeach;
                          }
                          return AppTheme.surface;
                        }),
                        foregroundColor:
                            WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) {
                            return AppTheme.primaryOrange;
                          }
                          return AppTheme.textPrimary;
                        }),
                      ),
                      segments: Gender.values
                          .map(
                            (g) => ButtonSegment<Gender>(
                              value: g,
                              label: Text(g.label),
                            ),
                          )
                          .toList(),
                      selected: {_gender},
                      onSelectionChanged: (set) {
                        setState(() => _gender = set.first);
                      },
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _weightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Berat Badan (kg)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _heightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Tinggi Badan (cm)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _ageCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Umur (tahun)',
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: _saveChanges,
                      child: const Text('Simpan Perubahan'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 3. Jadwal Pengingat Diet
              LuxuryTapCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PENGINGAT DIET HARIAN',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryOrange,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppTheme.primaryOrange,
                      title: const Text('Pengingat Makan Sehat',
                          style: TextStyle(fontSize: 14)),
                      subtitle: Text('Jadwal: ${reminders.mealTimeLabel}',
                          style: const TextStyle(fontSize: 12)),
                      value: reminders.mealReminderEnabled,
                      onChanged: (v) => widget.presenter.updateReminders(
                        reminders.copyWith(mealReminderEnabled: v),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppTheme.primaryOrange,
                      title: const Text('Pengingat Minum Air (8 Gelas)',
                          style: TextStyle(fontSize: 14)),
                      subtitle: const Text('Setiap 2 jam saat aktif',
                          style: TextStyle(fontSize: 12)),
                      value: reminders.waterReminderEnabled,
                      onChanged: (v) => widget.presenter.updateReminders(
                        reminders.copyWith(waterReminderEnabled: v),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppTheme.primaryOrange,
                      title: const Text('Pengingat Olahraga',
                          style: TextStyle(fontSize: 14)),
                      subtitle: Text('Jadwal: ${reminders.exerciseTimeLabel}',
                          style: const TextStyle(fontSize: 12)),
                      value: reminders.exerciseReminderEnabled,
                      onChanged: (v) => widget.presenter.updateReminders(
                        reminders.copyWith(exerciseReminderEnabled: v),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              OutlinedButton.icon(
                onPressed: () async {
                  await widget.presenter.resetOnboarding();
                  widget.onResetOnboarding();
                },
                icon: const Icon(Icons.restart_alt),
                label: const Text('Ulangi Pemilihan Awal (Onboarding)'),
              ),
            ],
          ),
        );
      },
    );
  }
}
