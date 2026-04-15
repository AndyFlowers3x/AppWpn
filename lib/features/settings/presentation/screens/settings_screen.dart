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

// Unit helpers (shared logic)
double _kgToLb(double kg) => kg * 2.20462;
double _lbToKg(double lb) => lb / 2.20462;
double _cmToFt(double cm) => cm / 30.48;



class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);
    final lang = settings.language;

    final useLb = settings.weightUnit == AppWeightUnit.lb;

    // Compute display values
    final weightDisplay = user != null
        ? (useLb ? '${_kgToLb(user.weight).toStringAsFixed(1)} lb' : '${user.weight.round()} kg')
        : '--';
    final heightDisplay = user != null
        ? (useLb ? '${_cmToFt(user.height).toStringAsFixed(1)} ft' : '${user.height.round()} cm')
        : '--';

    final imc = user != null ? NutritionCalculator.getIMC(user) : 0.0;
    final imcClass = NutritionCalculator.getIMCClassification(imc);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.settings.title(lang), style: TextStyle(color: theme.colorScheme.onSurface)),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // ==========================================
          // PROFILE SECTION
          // ==========================================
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
          : FileImage(File(user!.photoPath!)) as ImageProvider)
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
    user?.name ?? 'Usuario',
    style: theme.textTheme.titleMedium?.copyWith(
      color: theme.colorScheme.onSurface,
    ),
  ),
  subtitle: Text(
    user?.email ?? 'usuario@correo.com',
    style: theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurface.withOpacity(0.6),
    ),
  ),
  trailing: IconButton(
    icon: Icon(Icons.edit, color: theme.colorScheme.primary),
    onPressed: () async {
  if (user == null) return;

  final picker = ImagePicker();
  final image = await picker.pickImage(source: ImageSource.gallery);

  if (image != null) {
    print("RUTA: ${image.path}"); // 👈 AGREGA ESTO

    final updated = user.copyWith(photoPath: image.path);
    ref.read(authProvider.notifier).completeQuestionnaire(updated);
  }
},
  ),
),
                if (user != null) ...[
                  const Divider(height: 1),
                  // IMC Display
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildProfileStat(context, AppStrings.profile.weight(lang), weightDisplay),
                        Container(height: 32, width: 1, color: theme.colorScheme.onSurface.withOpacity(0.1)),
                        _buildProfileStat(context, AppStrings.profile.height(lang), heightDisplay),
                        Container(height: 32, width: 1, color: theme.colorScheme.onSurface.withOpacity(0.1)),
                        Column(
                          children: [
                            Text('IMC', style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.6),
                            )),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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

          // ==========================================
          // GOALS SECTION
          // ==========================================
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
                  onTap: () => _showGoalDialog(context, ref),
                ),
                const Divider(height: 1, indent: 56),
                _buildSettingsTile(
                  context,
                  icon: Icons.monitor_weight_outlined,
                  title: AppStrings.goals.updateWeight(lang),
                  subtitle: useLb ? '${_kgToLb(user?.weight ?? 0).toStringAsFixed(1)} lb' : '${user?.weight.round() ?? 0} kg',
                  onTap: () => _showWeightDialog(context, ref, useLb),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ==========================================
          // PREFERENCES SECTION
          // ==========================================
          _buildSectionHeader(context, AppStrings.settings.preferences(lang)),
          _buildSettingsCard(
            context,
            child: Column(
              children: [
                // Language Selector
                _buildSettingsTile(
                  context,
                  icon: Icons.language,
                  title: AppStrings.settings.language(lang),
                  subtitle: _getLanguageName(settings.language),
                  onTap: () => _showLanguageDialog(context, ref, settings.language),
                ),
                const Divider(height: 1, indent: 56),
                
                // Theme Selector
                _buildSettingsTile(
                  context,
                  icon: Icons.palette_outlined,
                  title: AppStrings.settings.appearance(lang),
                  subtitle: _getThemeName(settings.themeMode),
                  onTap: () => _showThemeDialog(context, ref, settings.themeMode),
                ),
                const Divider(height: 1, indent: 56),

                // Units Selector
                _buildSettingsTile(
                  context,
                  icon: Icons.straighten,
                  title: AppStrings.settings.weightUnit(lang),
                  subtitle: settings.weightUnit == AppWeightUnit.kg ? AppStrings.settings.kilograms(lang) : AppStrings.settings.pounds(lang),
                  onTap: () => _showUnitDialog(context, ref, settings.weightUnit),
                ),
                const Divider(height: 1, indent: 56),

                // Notifications Toggle
                SwitchListTile(
                   secondary: Icon(Icons.notifications_none, color: theme.colorScheme.primary),
                   title: Text(AppStrings.settings.notifications(lang), style: theme.textTheme.bodyLarge?.copyWith(
                     color: theme.colorScheme.onSurface,
                   )),
                   subtitle: Text(AppStrings.settings.alerts(lang), style: TextStyle(
                     color: theme.colorScheme.onSurface.withOpacity(0.6),
                   )),
                   value: settings.notificationsEnabled,
                   onChanged: (value) => ref.read(settingsProvider.notifier).setNotificationsEnabled(value),
                   contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ==========================================
          // PREMIUM SECTION
          // ==========================================
          _buildSectionHeader(context, 'PREMIUM'),
          _buildSettingsCard(
            context,
            child: ListTile(
              leading: const Icon(Icons.workspace_premium_rounded, color: Colors.amber),
              title: Text(AppStrings.settings.premium(lang), style: TextStyle(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              )),
              subtitle: Text(AppStrings.settings.unlock(lang), style: TextStyle(
                color: theme.colorScheme.onSurface.withOpacity(0.5),
                fontSize: 12,
              )),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)]),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('PRO', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
              ),
              onTap: () => context.push('/premium'),
            ),
          ),

          const SizedBox(height: 24),

          // ==========================================
          // LOGOUT
          // ==========================================
          _buildSettingsCard(
            context,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.blueAccent),
                  title: Text(AppStrings.settings.logout(lang), style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w600)),
                  onTap: () => _showLogoutDialog(context, ref),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.redAccent),
                  title: const Text('Eliminar Cuenta', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600)),
                  onTap: () => _showDeleteAccountDialog(context, ref),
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
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Versión 2.0.0 • 2026',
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

  Widget _buildProfileStat(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(label, style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurface.withOpacity(0.6),
        )),
        const SizedBox(height: 4),
        Text(value, style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface,
        )),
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: child,
      ),
    );
  }

  Widget _buildSettingsTile(BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(title, style: TextStyle(
        fontWeight: FontWeight.w500,
        color: theme.colorScheme.onSurface,
      )),
      subtitle: Text(subtitle, style: TextStyle(
        color: theme.colorScheme.onSurface.withOpacity(0.6),
      )),
      trailing: Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.onSurface.withOpacity(0.3)),
      onTap: onTap,
    );
  }

  String _getLanguageName(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.es: return 'Español';
      case AppLanguage.en: return 'Inglés';
      case AppLanguage.fr: return 'Francés';
      case AppLanguage.it: return 'Italiano';
    }
  }

  String _getThemeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system: return 'Sistema';
      case ThemeMode.light: return 'Claro';
      case ThemeMode.dark: return 'Oscuro';
    }
  }

  // ==========================================
  // DIALOGS
  // ==========================================

  void _showEditProfileDialog(BuildContext context, WidgetRef ref) {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    
    final nameController = TextEditingController(text: user.name);
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Editar Perfil', style: TextStyle(color: theme.colorScheme.onSurface)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Nombre',
                filled: true,
                fillColor: theme.colorScheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final updated = user.copyWith(name: nameController.text.trim());
              ref.read(authProvider.notifier).completeQuestionnaire(updated);
              Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _showGoalDialog(BuildContext context, WidgetRef ref) {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    final goals = ['Perder peso', 'Mantener peso', 'Ganar músculo'];

    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Seleccionar Objetivo'),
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

  void _showWeightDialog(BuildContext context, WidgetRef ref, [bool useLb = false]) {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    final displayWeight = useLb ? _kgToLb(user.weight).toStringAsFixed(1) : user.weight.toString();
    final weightController = TextEditingController(text: displayWeight);
    final unitLabel = useLb ? 'lb' : 'kg';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Actualizar Peso'),
        content: TextField(
          controller: weightController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Peso ($unitLabel)',
            suffixText: unitLabel,
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final inputVal = double.tryParse(weightController.text);
              if (inputVal != null && inputVal > 0) {
                // Always store internally as kg
                final kgValue = useLb ? _lbToKg(inputVal) : inputVal;
                final updated = user.copyWith(weight: kgValue);
                ref.read(authProvider.notifier).completeQuestionnaire(updated);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que deseas salir de tu cuenta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authProvider.notifier).signOut();
            },
            child: const Text('Cerrar Sesión', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Cuenta'),
        content: const Text('¿Estás seguro de que deseas eliminar tu cuenta permanentemente? Todos tus datos se perderán y no podrán ser recuperados.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authProvider.notifier).deleteAccount();
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, WidgetRef ref, AppLanguage current) {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Seleccionar Idioma'),
        children: AppLanguage.values.map((lang) {
          return RadioListTile<AppLanguage>(
            title: Text(_getLanguageName(lang)),
            value: lang,
            groupValue: current,
            onChanged: (value) {
              if (value != null) ref.read(settingsProvider.notifier).setLanguage(value);
              Navigator.pop(context);
            },
          );
        }).toList(),
      ),
    );
  }

  void _showThemeDialog(BuildContext context, WidgetRef ref, ThemeMode current) {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Apariencia'),
        children: ThemeMode.values.map((mode) {
          return RadioListTile<ThemeMode>(
            title: Text(_getThemeName(mode)),
            value: mode,
            groupValue: current,
            onChanged: (value) {
              if (value != null) ref.read(settingsProvider.notifier).setThemeMode(value);
              Navigator.pop(context);
            },
          );
        }).toList(),
      ),
    );
  }

  void _showUnitDialog(BuildContext context, WidgetRef ref, AppWeightUnit current) {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Unidades de Peso'),
        children: AppWeightUnit.values.map((unit) {
          return RadioListTile<AppWeightUnit>(
            title: Text(unit == AppWeightUnit.kg ? 'Kilogramos (kg)' : 'Libras (lb)'),
            value: unit,
            groupValue: current,
            onChanged: (value) {
              if (value != null) ref.read(settingsProvider.notifier).setWeightUnit(value);
              Navigator.pop(context);
            },
          );
        }).toList(),
      ),
    );
  }
}
