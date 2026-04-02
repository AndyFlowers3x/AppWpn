import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/core/constants/app_constants.dart';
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
  final _nameController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _ageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  String _selectedActivity = '';
  final List<String> _selectedDiet = [];

  void _nextPage() {
    // Validate Step 1
    if (_currentPage == 0 && _selectedGoal.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor selecciona un objetivo')));
      return;
    }
    // Validate Step 2
    if (_currentPage == 1 && !_formKey.currentState!.validate()) {
      return;
    }
    // Validate Step 3
    if (_currentPage == 2 && _selectedActivity.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor selecciona tu nivel de actividad')));
      return;
    }

    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      _finishQuestionnaire();
    }
  }

  void _finishQuestionnaire() {
  final weight = double.tryParse(_weightController.text) ?? 70.0;
  final height = double.tryParse(_heightController.text) ?? 170.0;

  final name = _nameController.text.trim().isEmpty
      ? 'Usuario'
      : _nameController.text.trim();

  final email = _emailController.text.trim();

  // 🔥 VALIDACIÓN
  if (email.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ingresa tu correo')),
    );
    return;
  }

  final profile = UserProfile(
    id: DateTime.now().toString(), // 🔥 mejor id dinámico
    name: name,
    email: email, // ✅ CORREGIDO
    weight: weight,
    height: height,
    age: int.tryParse(_ageController.text) ?? 25,
    activityLevel: _selectedActivity,
    goal: _selectedGoal,
    dietaryPreferences: _selectedDiet,
  );

  ref.read(authProvider.notifier).completeQuestionnaire(profile);
}

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Progress Indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Row(
                children: [
                  Expanded(
                    child: FadeInWidget(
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
                  ),
                  const SizedBox(width: 16),
                  FadeInWidget(
                    child: Text(
                      '${_currentPage + 1}/$_totalPages',
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (int page) {
                  setState(() => _currentPage = page);
                },
                children: [
                  FadeInWidget(child: _buildStep1Goal()),
                  FadeInWidget(child: _buildStep2Physical()),
                  FadeInWidget(child: _buildStep3Activity()),
                  FadeInWidget(child: _buildStep4Diet()),
                ],
              ),
            ),
            // Bottom Action Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: () {
                        _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                      },
                      child: Text('Atrás', style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey)),
                    ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        _currentPage == _totalPages - 1 ? 'Finalizar' : 'Siguiente',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

  // == STEP 1: GOAL ==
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
            Text('¿Cuál es tu objetivo principal?', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Text('Esto nos ayudará a personalizar tu plan nutricional.', style: theme.textTheme.bodyMedium),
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

  // == STEP 2: PHYSICAL DATA ==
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
              const SizedBox(height: 20),
              Text('Datos Personales', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              Text('Calcularemos tu metabolismo basal con estos datos.', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 32),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Tu nombre',
                  prefixIcon: Icon(Icons.person_rounded, color: theme.colorScheme.primary, size: 20),
                  filled: true,
                  fillColor: theme.colorScheme.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Ingresa tu nombre';
                  return null;
                },
              ),
              const SizedBox(height: 16),

TextFormField(
  controller: _emailController,
  decoration: InputDecoration(
    labelText: 'Correo electrónico',
    prefixIcon: Icon(
  Icons.email_rounded,
  color: theme.colorScheme.primary,
  size: 20,
),
    filled: true,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  ),
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'Ingresa tu correo';
    }
    return null;
  },
),
              const SizedBox(height: 16),
              _buildInputField(
                controller: _weightController,
                label: 'Peso (kg)',
                icon: Icons.scale_rounded,
                isDecimal: true,
              ),
              const SizedBox(height: 16),
              _buildInputField(
                controller: _heightController,
                label: 'Altura (cm)',
                icon: Icons.height_rounded,
                isDecimal: true,
              ),
              const SizedBox(height: 16),
              _buildInputField(
                controller: _ageController,
                label: 'Edad',
                icon: Icons.cake_rounded,
                isDecimal: false,
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // == STEP 3: ACTIVITY LEVEL ==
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
            Text('Selecciona tu nivel de actividad física diaria.', style: theme.textTheme.bodyMedium),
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

  // == STEP 4: DIET ==
  Widget _buildStep4Diet() {
    final theme = Theme.of(context);
    final diets = [
      {'title': 'Sin restricciones', 'emoji': '🍞'},
      {'title': 'Vegetariano', 'emoji': '🥦'},
      {'title': 'Vegano', 'emoji': '🌱'},
      {'title': 'Alto en proteína', 'emoji': '🥩'},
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
            Text('Puedes seleccionar múltiples opciones.', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 32),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: diets.map((d) {
                final isSelected = _selectedDiet.contains(d['title']);
                return FilterChip(
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Text('${d['emoji']} ${d['title']}', style: TextStyle(color: isSelected ? Colors.white : theme.colorScheme.onBackground, fontWeight: FontWeight.w600)),
                  ),
                  selected: isSelected,
                  selectedColor: theme.colorScheme.primary,
                  checkmarkColor: Colors.white,
                  backgroundColor: theme.colorScheme.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isSelected ? Colors.transparent : Colors.grey.withOpacity(0.1))),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedDiet.add(d['title']!);
                      } else {
                        _selectedDiet.remove(d['title']!);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // == HELPERS ==

  Widget _buildSelectionCard({required String title, String? subtitle, required String emoji, required bool isSelected, required VoidCallback onTap}) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? primary.withOpacity(0.05) : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primary : Colors.grey.withOpacity(0.1),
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
                      color: isSelected ? primary : theme.colorScheme.onBackground,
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
              Icon(Icons.circle_outlined, color: Colors.grey.withOpacity(0.2), size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDecimal,
  }) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: isDecimal),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: theme.colorScheme.primary, size: 20),
        filled: true,
        fillColor: theme.colorScheme.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Este campo es requerido';
        if (double.tryParse(value) == null) return 'Ingresa un número válido';
        return null;
      },
    );
  }
}
