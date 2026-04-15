import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:nutri_app/shared/models/user_profile.dart';
import 'package:nutri_app/shared/widgets/animations/fade_in_widget.dart';

class QuestionnaireScreen extends ConsumerStatefulWidget {
  const QuestionnaireScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends ConsumerState<QuestionnaireScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final int _totalPages = 4;

  // Form Data
  String _selectedGoal = '';
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _ageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _selectedActivity = '';
  final List<String> _selectedDiet = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Pre-llenar con datos del usuario de Google si existen
    final user = ref.read(authProvider).user;
    if (user != null) {
      if (user.weight > 0) _weightController.text = user.weight.toString();
      if (user.height > 0) _heightController.text = user.height.toString();
      if (user.age > 0) _ageController.text = user.age.toString();
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage == 0 && _selectedGoal.isEmpty) {
      _showSnack('Por favor selecciona un objetivo');
      return;
    }
    if (_currentPage == 1 && !_formKey.currentState!.validate()) return;
    if (_currentPage == 2 && _selectedActivity.isEmpty) {
      _showSnack('Por favor selecciona tu nivel de actividad');
      return;
    }
    if (_currentPage == 3 && _selectedDiet.isEmpty) {
      _showSnack('Por favor selecciona al menos una preferencia alimenticia');
      return;
    }

    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      _finishQuestionnaire();
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _finishQuestionnaire() async {
    setState(() => _isSaving = true);

    // Usar el ID real del usuario autenticado (no un timestamp)
    final authState = ref.read(authProvider);
    final userId = authState.user?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final googleName = authState.user?.name ?? 'Usuario';
    final googleEmail = authState.user?.email ?? '';
    final googleAvatar = authState.user?.photoPath;

    // Calcular BMI usando formula de EEUU: 703 * (lb / in^2)
    final weightLb = double.tryParse(_weightController.text) ?? 150.0;
    final heightInput = double.tryParse(_heightController.text) ?? 5.8;
    
    // Convertir ft'inches format (e.g., 5.8 = 5'8") -> total inches (68)
    final feet = heightInput.truncate();
    final inches = ((heightInput - feet) * 10).round();
    final heightTotalInches = (feet * 12 + inches).toDouble();
    final bmi = (heightTotalInches > 0) ? (703 * weightLb) / (heightTotalInches * heightTotalInches) : 0.0;

    final profile = UserProfile(
      id: userId,
      name: googleName,
      email: googleEmail,
      photoPath: googleAvatar,
      weight: weightLb, // Guardado en lb
      height: heightTotalInches, // Guardado en total inches
      age: int.tryParse(_ageController.text) ?? 25,
      activityLevel: _selectedActivity,
      goal: _selectedGoal,
      dietaryPreferences: _selectedDiet,
    );

    try {
      await ref.read(authProvider.notifier).completeQuestionnaire(profile);
    } catch (e) {
      if (mounted) {
        _showSnack('Error al guardar. Inténtalo de nuevo.');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (_currentPage + 1) / _totalPages,
                        backgroundColor: theme.colorScheme.surface,
                        color: theme.colorScheme.primary,
                        minHeight: 8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${_currentPage + 1}/$_totalPages',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (p) => setState(() => _currentPage = p),
                children: [
                  FadeInWidget(child: _buildStep1Goal()),
                  FadeInWidget(child: _buildStep2Physical()),
                  FadeInWidget(child: _buildStep3Activity()),
                  FadeInWidget(child: _buildStep4Diet()),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: () => _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut),
                      child: Text('Atrás',
                          style: theme.textTheme.bodyLarge
                              ?.copyWith(color: Colors.grey)),
                    ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _nextPage,
                      style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : Text(
                              _currentPage == _totalPages - 1
                                  ? 'Finalizar'
                                  : 'Siguiente',
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // STEP 1: GOAL
  // =========================================================
  Widget _buildStep1Goal() {
    final theme = Theme.of(context);
    final goals = [
      {'title': 'Perder peso', 'emoji': '🔥', 'value': 'Pérdida de peso'},
      {'title': 'Ganar músculo', 'emoji': '💪', 'value': 'Aumento muscular'},
      {'title': 'Mantener peso', 'emoji': '⚖️', 'value': 'Mantenimiento'},
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Text('¿Cuál es tu objetivo principal?',
                style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Text('Esto nos ayudará a personalizar tu plan nutricional.',
                style: theme.textTheme.bodyMedium),
            const SizedBox(height: 32),
            ...goals.map((g) => _buildSelectionCard(
                  title: g['title']!,
                  emoji: g['emoji']!,
                  isSelected: _selectedGoal == g['value'],
                  onTap: () => setState(() => _selectedGoal = g['value']!),
                )),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // STEP 2: PHYSICAL DATA
  // =========================================================
  Widget _buildStep2Physical() {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text('Datos Físicos (Sistema USA)', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text('Esto es vital para calcular tu IMC y metabolismo basal de forma precisa.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
              const SizedBox(height: 32),
              _buildInputField(
                  controller: _weightController,
                  label: 'Peso (lb)',
                  hint: 'Ej: 165',
                  icon: Icons.scale_rounded,
                  isDecimal: true),
              const SizedBox(height: 20),
              _buildInputField(
                  controller: _heightController,
                  label: 'Altura (ft)',
                  hint: 'Ej: 5.8',
                  icon: Icons.height_rounded,
                  isDecimal: true),
              const SizedBox(height: 20),
              _buildInputField(
                  controller: _ageController,
                  label: 'Edad',
                  hint: 'Ej: 28',
                  icon: Icons.cake_rounded,
                  isDecimal: false),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // STEP 3: ACTIVITY LEVEL
  // =========================================================
  Widget _buildStep3Activity() {
    final theme = Theme.of(context);
    final activities = [
      {'title': 'Bajo', 'desc': 'Poco o nada de ejercicio', 'emoji': '🛋️', 'value': 'Bajo'},
      {'title': 'Medio', 'desc': 'Ejercicio moderado 3-5 días/sem', 'emoji': '🚶', 'value': 'Medio'},
      {'title': 'Alto', 'desc': 'Ejercicio intenso 6-7 días/sem', 'emoji': '🏃', 'value': 'Alto'},
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Text('Nivel de actividad', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Text('Selecciona tu nivel de actividad física diaria.',
                style: theme.textTheme.bodyMedium),
            const SizedBox(height: 32),
            ...activities.map((a) => _buildSelectionCard(
                  title: a['title']!,
                  subtitle: a['desc'],
                  emoji: a['emoji']!,
                  isSelected: _selectedActivity == a['value'],
                  onTap: () => setState(() => _selectedActivity = a['value']!),
                )),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // STEP 4: DIET PREFERENCES
  // =========================================================
  Widget _buildStep4Diet() {
    final theme = Theme.of(context);
    final diets = [
      {'title': 'Sin restricciones', 'emoji': '🍞', 'value': 'Sin restricciones'},
      {'title': 'Vegetariano', 'emoji': '🥦', 'value': 'Vegetariano'},
      {'title': 'Vegano', 'emoji': '🌱', 'value': 'Vegano'},
      {'title': 'Alto en proteína', 'emoji': '🥩', 'value': 'Alto en proteína'},
      {'title': 'Sin gluten', 'emoji': '🌾', 'value': 'Sin gluten'},
      {'title': 'Keto / Bajo en carbohidratos', 'emoji': '🥑', 'value': 'Keto'},
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Text('Preferencias Alimenticias', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Text('Selecciona las que apliquen a ti.',
                style: theme.textTheme.bodyMedium),
            const SizedBox(height: 32),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: diets.map((d) {
                final isSelected = _selectedDiet.contains(d['value']);
                return FilterChip(
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Text(
                      '${d['emoji']} ${d['title']}',
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: theme.colorScheme.primary,
                  checkmarkColor: Colors.white,
                  backgroundColor: theme.colorScheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isSelected
                          ? Colors.transparent
                          : Colors.grey.withOpacity(0.2),
                    ),
                  ),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        // "Sin restricciones" es excluyente
                        if (d['value'] == 'Sin restricciones') {
                          _selectedDiet.clear();
                        } else {
                          _selectedDiet.remove('Sin restricciones');
                        }
                        _selectedDiet.add(d['value']!);
                      } else {
                        _selectedDiet.remove(d['value']!);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // HELPERS
  // =========================================================
  Widget _buildSelectionCard({
    required String title,
    String? subtitle,
    required String emoji,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? primary.withOpacity(0.07) : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primary : Colors.grey.withOpacity(0.15),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected ? primary : theme.colorScheme.onSurface,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ]
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: primary, size: 24)
            else
              Icon(Icons.circle_outlined,
                  color: Colors.grey.withOpacity(0.3), size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required bool isDecimal,
  }) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: isDecimal),
      style: const TextStyle(fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: theme.colorScheme.primary, size: 22),
        filled: true,
        fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16), 
            borderSide: BorderSide(color: theme.colorScheme.primary, width: 2)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Este campo es requerido';
        final parsed = double.tryParse(value);
        if (parsed == null || parsed <= 0) return 'Ingresa un número válido';
        return null;
      },
    );
  }
}
