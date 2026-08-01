import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nutri_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:nutri_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:nutri_app/features/settings/domain/models/settings_model.dart';
import 'package:nutri_app/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:nutri_app/core/constants/app_strings.dart';
import 'package:nutri_app/core/utils/nutrition_logic.dart';
import 'package:nutri_app/features/progress/presentation/providers/weekly_summary_provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';


class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);
    final lang = settings.language;

    final weightDisplay = user != null
        ? '${user.weight.toStringAsFixed(1)} lb'
        : '--';
    final heightDisplay = user != null ? user.heightDisplay : '--';

    final imc = user != null ? NutritionLogic.getIMC(user) : 0.0;
    final imcClass = NutritionLogic.getIMCClassification(imc, lang);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.settings.title(lang),
          style: TextStyle(color: theme.colorScheme.onSurface),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _buildSectionHeader(context, AppStrings.profile.title(lang)),
          _buildSettingsCard(
            context,
            child: Column(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    radius: 30,
                    backgroundColor: theme.colorScheme.primary,
                    backgroundImage: user?.photoPath != null
                        ? (kIsWeb
                              ? NetworkImage(user!.photoPath!)
                              : (user!.photoPath!.startsWith('http')
                                    ? NetworkImage(user!.photoPath!)
                                    : FileImage(File(user!.photoPath!))
                                          as ImageProvider))
                        : null,
                    child: user?.photoPath == null
                        ? Text(
                            user?.name.isNotEmpty == true
                                ? user!.name[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              fontSize: 24,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  title: Text(
                    user?.name ?? 'User',
                    style: theme.textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    user?.email ?? 'user@email.com',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                  trailing: IconButton(
                    icon: Icon(Icons.edit, color: theme.colorScheme.primary),
                    onPressed: () => _showEditProfileDialog(context, ref, lang),
                  ),
                ),
                if (user != null) ...[
                  const Divider(height: 1),
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildProfileStat(
                          context,
                          AppStrings.profile.weight(lang),
                          weightDisplay,
                        ),
                        Container(
                          height: 32,
                          width: 1,
                          color: theme.colorScheme.onSurface.withOpacity(0.1),
                        ),
                        _buildProfileStat(
                          context,
                          AppStrings.profile.height(lang),
                          heightDisplay,
                        ),
                        Container(
                          height: 32,
                          width: 1,
                          color: theme.colorScheme.onSurface.withOpacity(0.1),
                        ),
                        Column(
                          children: [
                            Text(
                              'IMC',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withOpacity(
                                  0.6,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _getIMCColor(imc).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${imc.toStringAsFixed(1)} ($imcClass)',
                                style: TextStyle(
                                  color: _getIMCColor(imc),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(context, AppStrings.goals.title(lang)),
          _buildSettingsCard(
            context,
            child: Column(
              children: [
                _buildSettingsTile(
                  context,
                  icon: Icons.flag_rounded,
                  title: AppStrings.goals.currentGoal(lang),
                  subtitle: user?.goal ?? AppStrings.general.notDefined(lang),
                  onTap: () => _showGoalDialog(context, ref, lang),
                ),
                const Divider(height: 1, indent: 56),
                _buildSettingsTile(
                  context,
                  icon: Icons.monitor_weight_outlined,
                  title: AppStrings.goals.updateWeight(lang),
                  subtitle: '${user?.weight.toStringAsFixed(1) ?? '0.0'} lb',
                  onTap: () => _showWeightDialog(context, ref),
                ),
                const Divider(height: 1, indent: 56),
                _buildSettingsTile(
                  context,
                  icon: Icons.height,
                  title: AppStrings.settings.updateHeight(lang),
                  subtitle: user?.heightDisplay ?? '--',
                  onTap: () => _showHeightDialog(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(context, "Weekly Summary"),
          _buildSettingsCard(
            context,
            child: _buildWeeklySummary(context, ref),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(context, AppStrings.settings.preferences(lang)),
          _buildSettingsCard(
            context,
            child: Column(
              children: [

                _buildSettingsTile(
                  context,
                  icon: Icons.palette_outlined,
                  title: AppStrings.settings.appearance(lang),
                  subtitle: _getThemeName(settings.themeMode, lang),
                  onTap: () =>
                      _showThemeDialog(context, ref, settings.themeMode),
                ),
                const Divider(height: 1, indent: 56),
                SwitchListTile(
                  secondary: Icon(
                    Icons.notifications_none,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    AppStrings.settings.notifications(lang),
                    style: theme.textTheme.bodyLarge,
                  ),
                  subtitle: Text(
                    AppStrings.settings.alerts(lang),
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                  value: settings.notificationsEnabled,
                  onChanged: (value) => ref
                      .read(settingsProvider.notifier)
                      .setNotificationsEnabled(value),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSettingsCard(
            context,
            child: Column(
              children: [
                 ListTile(
                   leading: const Icon(Icons.logout, color: Colors.blueAccent),
                   title: Text(
                     AppStrings.settings.logout(lang),
                     style: const TextStyle(
                       color: Colors.blueAccent,
                       fontWeight: FontWeight.w600,
                     ),
                   ),
                   onTap: () => _showLogoutDialog(context, ref, lang),
                 ),

                 const Divider(height: 1, indent: 56),
                 ListTile(
                   leading: Icon(Icons.language, color: theme.colorScheme.primary),
                   title: const Text(
                     'Visitar Sitio Web',
                     style: TextStyle(fontWeight: FontWeight.w600),
                   ),
                   subtitle: const Text('weightlossprofessionalnutrition.com'),
                   trailing: const Icon(Icons.open_in_new, size: 18),
                   onTap: () async {
                     final url = Uri.parse('https://weightlossprofessionalnutrition.com/');
                     try {
                       await launchUrl(url, mode: LaunchMode.externalApplication);
                     } catch (e) {
                       debugPrint('Could not launch \$url: \$e');
                     }
                   },
                 ),
               ],
             ),
           ),

          const SizedBox(height: 40),
          Center(
            child: Column(
              children: [
                Text(
                  'Weightloss Professional Nutrition',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Version 2.0.0 • 2026',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Color _getIMCColor(double imc) {
    if (imc < 18.5) return Colors.blue;
    if (imc < 25) return Colors.green;
    if (imc < 30) return Colors.orange;
    return Colors.red;
  }

  Widget _buildWeeklySummary(BuildContext context, WidgetRef ref) {
    final weeklyData = ref.watch(weeklySummaryProvider.notifier).getLast7Days();
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        children: [
          ...weeklyData.entries.map((entry) {
            final dateStr = entry.key; // format: yyyy-mm-dd
            DateTime date = DateTime.now();
            try {
               date = DateTime.parse(dateStr);
            } catch (_) {}
            
            final dayName = DateFormat('EEEE').format(date); // e.g. "Monday"
            final percentage = (entry.value * 100).round();
            
            Color color = theme.colorScheme.primary;
            if (percentage >= 100) color = Colors.green;
            else if (percentage < 50) color = Colors.orange;
            
            return ListTile(
              leading: Icon(Icons.calendar_today, color: color, size: 20),
              title: Text(dayName, style: const TextStyle(fontWeight: FontWeight.w500)),
              trailing: Text(
                '$percentage%', 
                style: TextStyle(
                  fontWeight: FontWeight.bold, 
                  color: color,
                  fontSize: 16
                )
              ),
            );
          }).toList(),
          const Divider(),
          ListTile(
            leading: Icon(Icons.picture_as_pdf, color: theme.colorScheme.primary),
            title: const Text('Descargar Reporte Semanal (PDF)'),
            onTap: () => _generateAndDownloadPDF(context, ref, weeklyData),
          ),
        ],
      ),
    );
  }

  Future<void> _generateAndDownloadPDF(BuildContext context, WidgetRef ref, Map<String, double> weeklyData) async {
    final pdf = pw.Document();
    final user = ref.read(authProvider).user;
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(level: 0, text: 'Weekly Nutrition Report'),
              pw.Text('User: ${user?.name ?? "Unknown"} (${user?.email ?? ""})'),
              pw.SizedBox(height: 20),
              pw.Text('Daily Completion:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                context: ctx,
                data: <List<String>>[
                  <String>['Date', 'Completion %', 'Notes'],
                  ...weeklyData.entries.map((e) {
                    final p = (e.value * 100).round();
                    String note = p >= 100 ? 'Excellent, met goal!' : 'Missed goal. Tip: Increase protein/hydration.';
                    return [e.key, '$p%', note];
                  })
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Text('Recommendations:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
              pw.Bullet(text: 'Try to consistently reach 100% to maintain streaks.'),
              pw.Bullet(text: 'Ensure all macros are logged correctly including hydration.'),
              pw.Bullet(text: 'For missing days, plan meals in advance using the Plan feature.'),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Weekly_Report.pdf',
    );
  }

  Widget _buildProfileStat(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          color: theme.colorScheme.onSurface.withOpacity(0.4),
        ),
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context, {required Widget child}) {
    return Card(
      child: ClipRRect(borderRadius: BorderRadius.circular(16), child: child),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6)),
      ),
      trailing: Icon(
        Icons.chevron_right,
        size: 20,
        color: theme.colorScheme.onSurface.withOpacity(0.3),
      ),
      onTap: onTap,
    );
  }

  String _getLanguageName(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es:
        return 'Español';
      case AppLanguage.en:
        return 'English';
      case AppLanguage.fr:
        return 'Français';
      case AppLanguage.it:
        return 'Italiano';
    }
  }

  String _getThemeName(ThemeMode mode, AppLanguage lang) {
    switch (mode) {
      case ThemeMode.system:
        return AppStrings.settings.themeSystem(lang);
      case ThemeMode.light:
        return AppStrings.settings.themeLight(lang);
      case ThemeMode.dark:
        return AppStrings.settings.themeDark(lang);
    }
  }

  void _showEditProfileDialog(
    BuildContext context,
    WidgetRef ref,
    AppLanguage lang,
  ) {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    final nameController = TextEditingController(text: user.name);
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppStrings.settings.editProfile(lang)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CircleAvatar(
                backgroundImage: user.photoPath != null
                    ? (user.photoPath!.startsWith('http') || kIsWeb
                          ? NetworkImage(user.photoPath!)
                          : FileImage(File(user.photoPath!)) as ImageProvider)
                    : null,
              ),
              title: Text('Change photo'),
              onTap: () async {
                final picker = ImagePicker();
                final image = await picker.pickImage(
                  source: ImageSource.gallery,
                );
                if (image != null) {
                  final updated = user.copyWith(photoPath: image.path);
                  ref
                      .read(authProvider.notifier)
                      .completeQuestionnaire(updated);
                }
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Name',
                filled: true,
                fillColor: theme.colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.settings.cancel(lang)),
          ),
          ElevatedButton(
            onPressed: () {
              final updated = user.copyWith(name: nameController.text.trim());
              ref.read(authProvider.notifier).completeQuestionnaire(updated);
              Navigator.pop(ctx);
            },
            child: Text(AppStrings.settings.save(lang)),
          ),
        ],
      ),
    );
  }

  void _showGoalDialog(BuildContext context, WidgetRef ref, AppLanguage lang) {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    final goals = ['Weight Loss', 'Maintenance', 'Muscle Gain'];
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(AppStrings.settings.selectGoal(lang)),
        children: goals.map((goal) {
          return RadioListTile<String>(
            title: Text(goal),
            value: goal,
            groupValue: user.goal,
            onChanged: (value) {
              if (value != null) {
                final updated = user.copyWith(goal: value);
                ref.read(authProvider.notifier).completeQuestionnaire(updated);
              }
              Navigator.pop(ctx);
            },
          );
        }).toList(),
      ),
    );
  }

  void _showWeightDialog(BuildContext context, WidgetRef ref) {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    final lang = ref.read(settingsProvider).language;
    final weightController = TextEditingController(
      text: user.weight.toStringAsFixed(1),
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.goals.updateWeight(lang)),
        content: TextField(
          controller: weightController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: '${AppStrings.profile.weight(lang)} (lb)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.settings.cancel(lang)),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(weightController.text);
              if (val != null) {
                ref
                    .read(authProvider.notifier)
                    .completeQuestionnaire(user.copyWith(weight: val));
              }
              Navigator.pop(ctx);
            },
            child: Text(AppStrings.settings.save(lang)),
          ),
        ],
      ),
    );
  }

  void _showHeightDialog(BuildContext context, WidgetRef ref) {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    final lang = ref.read(settingsProvider).language;
    final ftController = TextEditingController(text: user.heightFt.toString());
    final inController = TextEditingController(text: user.heightIn.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.settings.updateHeight(lang)),
        content: Row(
          children: [
            Expanded(
              child: TextField(
                controller: ftController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: AppStrings.settings.feet(lang),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: inController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: AppStrings.settings.inches(lang),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.settings.cancel(lang)),
          ),
          ElevatedButton(
            onPressed: () {
              final ft = int.tryParse(ftController.text) ?? 0;
              final inc = int.tryParse(inController.text) ?? 0;
              final totalInches = (ft * 12 + inc).toDouble();
              ref
                  .read(authProvider.notifier)
                  .completeQuestionnaire(user.copyWith(height: totalInches));
              Navigator.pop(ctx);
            },
            child: Text(AppStrings.settings.save(lang)),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(
    BuildContext context,
    WidgetRef ref,
    AppLanguage lang,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.settings.logout(lang)),
        content: Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.settings.cancel(lang)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authProvider.notifier).signOut();
            },
            child: Text(
              AppStrings.settings.logout(lang),
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(
    BuildContext context,
    WidgetRef ref,
    AppLanguage lang,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.settings.deleteAccount(lang)),
        content: Text(AppStrings.settings.deleteAccountConfirm(lang)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.settings.cancel(lang)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ref.read(authProvider.notifier).deleteAccount();
                if (context.mounted) {
                   ScaffoldMessenger.of(context).showSnackBar(
                     const SnackBar(content: Text('Cuenta eliminada correctamente / Account deleted successfully')),
                   );
                }
              } catch (e) {
                if (context.mounted) {
                   ScaffoldMessenger.of(context).showSnackBar(
                     SnackBar(content: Text('Error: $e')),
                   );
                }
              }
            },
            child: Text(
              AppStrings.settings.delete(lang),
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }



  void _showLanguageDialog(
    BuildContext context,
    WidgetRef ref,
    AppLanguage current,
  ) {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(AppStrings.settings.selectLanguage(current)),
        children: AppLanguage.values.map((lang) {
          return RadioListTile<AppLanguage>(
            title: Text(_getLanguageName(lang)),
            value: lang,
            groupValue: current,
            onChanged: (value) {
              if (value != null)
                ref.read(settingsProvider.notifier).setLanguage(value);
              Navigator.pop(context);
            },
          );
        }).toList(),
      ),
    );
  }

  void _showThemeDialog(
    BuildContext context,
    WidgetRef ref,
    ThemeMode current,
  ) {
    final lang = ref.read(settingsProvider).language;
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(AppStrings.settings.appearance(lang)),
        children: ThemeMode.values.map((mode) {
          return RadioListTile<ThemeMode>(
            title: Text(_getThemeName(mode, lang)),
            value: mode,
            groupValue: current,
            onChanged: (value) {
              if (value != null)
                ref.read(settingsProvider.notifier).setThemeMode(value);
              Navigator.pop(context);
            },
          );
        }).toList(),
      ),
    );
  }
}
