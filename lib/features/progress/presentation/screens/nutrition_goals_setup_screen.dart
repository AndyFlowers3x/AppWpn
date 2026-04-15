import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/nutrition_exports.dart';

/// Pantalla para establecer y editar objetivos nutricionales
class NutritionGoalsSetupScreen extends ConsumerWidget {
  const NutritionGoalsSetupScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(nutritionGoalsProvider);
    final calculationService = ref.watch(nutritionCalculationServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Establecer Objetivos'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
      ),
      body: goalsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, st) => Center(
          child: Text('Error: $error'),
        ),
        data: (goals) => _GoalsForm(
          initialGoals: goals,
          calculationService: calculationService,
        ),
      ),
    );
  }
}

class _GoalsForm extends ConsumerStatefulWidget {
  final NutritionGoals? initialGoals;
  final NutritionCalculationService calculationService;

  const _GoalsForm({
    required this.initialGoals,
    required this.calculationService,
  });

  @override
  ConsumerState<_GoalsForm> createState() => _GoalsFormState();
}

class _GoalsFormState extends ConsumerState<_GoalsForm> {
  late TextEditingController _caloriesController;
  late TextEditingController _proteinController;
  late TextEditingController _carbsController;
  late TextEditingController _fatController;
  late TextEditingController _mealsPerDayController;
  late TextEditingController _waterGlassesController;

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final goals = widget.initialGoals;

    _caloriesController = TextEditingController(
      text: goals?.dailyCalories.toString() ?? '2000',
    );
    _proteinController = TextEditingController(
      text: goals?.proteinGrams.toStringAsFixed(1) ?? '150',
    );
    _carbsController = TextEditingController(
      text: goals?.carbsGrams.toStringAsFixed(1) ?? '200',
    );
    _fatController = TextEditingController(
      text: goals?.fatGrams.toStringAsFixed(1) ?? '65',
    );
    _mealsPerDayController = TextEditingController(
      text: goals?.targetMealsPerDay.toString() ?? '3',
    );
    _waterGlassesController = TextEditingController(
      text: goals?.waterGlassesPerDay.toString() ?? '8',
    );
  }

  @override
  void dispose() {
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _mealsPerDayController.dispose();
    _waterGlassesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tarjeta de información
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.blue.withOpacity(0.1),
                      Colors.cyan.withOpacity(0.05),
                    ],
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, color: Colors.blue),
                    const SizedBox(height: 12),
                    Text(
                      'Establece tus Metas Nutricionales',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Estos objetivos te ayudarán a registrar tu progreso '
                      'y recibir recomendaciones personalizadas.',
                      style: TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Sección de Calorías
            _buildSectionTitle('Calorías Diarias'),
            const SizedBox(height: 12),
            _buildInputField(
              controller: _caloriesController,
              label: 'Objetivo de calorías (kcal)',
              hint: '2000',
              icon: Icons.local_fire_department,
              suffix: 'kcal',
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value?.isEmpty ?? true) return 'Requerido';
                if (int.tryParse(value!) == null) return 'Debe ser un número';
                if (int.parse(value) < 1000) return 'Mínimo 1000 kcal';
                if (int.parse(value) > 10000) return 'Máximo 10000 kcal';
                return null;
              },
            ),

            const SizedBox(height: 24),

            // Sección de Macronutrientes
            _buildSectionTitle('Macronutrientes'),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildInputField(
                    controller: _proteinController,
                    label: 'Proteína',
                    hint: '150',
                    icon: Icons.fitness_center,
                    suffix: 'g',
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInputField(
                    controller: _carbsController,
                    label: 'Carbohidratos',
                    hint: '200',
                    icon: Icons.grain,
                    suffix: 'g',
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildInputField(
                    controller: _fatController,
                    label: 'Grasas',
                    hint: '65',
                    icon: Icons.opacity,
                    suffix: 'g',
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Otros objetivos
            _buildSectionTitle('Otros Objetivos'),
            const SizedBox(height: 12),

            _buildInputField(
              controller: _mealsPerDayController,
              label: 'Comidas por día',
              hint: '3',
              icon: Icons.restaurant,
              suffix: 'comidas',
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 12),

            _buildInputField(
              controller: _waterGlassesController,
              label: 'Vasos de agua por día',
              hint: '8',
              icon: Icons.local_drink,
              suffix: 'vasos',
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 32),

            // Botones de acción
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveGoals,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Guardar Objetivos'),
              ),
            ),

            const SizedBox(height: 12),

            if (widget.initialGoals != null)
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
              ),

            const SizedBox(height: 40),

            // Atajos de cálculo
            _buildQuickCalculators(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context)
          .textTheme
          .titleMedium
          ?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String suffix,
    required TextInputType keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixText: suffix,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildQuickCalculators() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.withOpacity(0.1),
              Colors.purple.withOpacity(0.05),
            ],
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: ExpansionTile(
          title: const Text(
            'Calculadora Rápida (TMB)',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: const Text('Calcula automáticamente tus necesidades'),
          children: [
            const SizedBox(height: 16),
            _BuildQuickCalculatorForm(
              onCalculate: (calories) {
                setState(() {
                  _caloriesController.text = calories.toString();
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveGoals() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final goals = NutritionGoals(
        dailyCalories: int.parse(_caloriesController.text),
        proteinGrams: double.parse(_proteinController.text),
        carbsGrams: double.parse(_carbsController.text),
        fatGrams: double.parse(_fatController.text),
        targetMealsPerDay: int.parse(_mealsPerDayController.text),
        waterGlassesPerDay: int.parse(_waterGlassesController.text),
      );

      await ref.read(nutritionGoalsProvider.notifier).setGoals(goals);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Objetivos guardados exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }
}

class _BuildQuickCalculatorForm extends ConsumerStatefulWidget {
  final Function(int) onCalculate;

  const _BuildQuickCalculatorForm({required this.onCalculate});

  @override
  ConsumerState<_BuildQuickCalculatorForm> createState() =>
      _BuildQuickCalculatorFormState();
}

class _BuildQuickCalculatorFormState extends ConsumerState<_BuildQuickCalculatorForm> {
  final weightController = TextEditingController();
  final heightController = TextEditingController();
  final ageController = TextEditingController();
  String selectedGender = 'M';
  String selectedActivity = 'moderadamente_activa';

  @override
  Widget build(BuildContext context) {
    final calculationService = ref.watch(nutritionCalculationServiceProvider);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: weightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Peso (lb)',
                  hintText: 'Ej: 165',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: heightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Altura (ft)',
                  hintText: 'Ej: 5.8',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Edad (años)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: selectedGender,
                decoration: InputDecoration(
                  labelText: 'Género',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'M', child: Text('Masculino')),
                  DropdownMenuItem(value: 'F', child: Text('Femenino')),
                ],
                onChanged: (value) {
                  setState(() => selectedGender = value ?? 'M');
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: selectedActivity,
          decoration: InputDecoration(
            labelText: 'Nivel de actividad',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          items: [
            const DropdownMenuItem(
              value: 'sedentaria',
              child: Text('Sedentaria (poco ejercicio)'),
            ),
            const DropdownMenuItem(
              value: 'ligeramente_activa',
              child: Text('Ligeramente activa (1-3 días/semana)'),
            ),
            const DropdownMenuItem(
              value: 'moderadamente_activa',
              child: Text('Moderadamente activa (3-5 días/semana)'),
            ),
            const DropdownMenuItem(
              value: 'muy_activa',
              child: Text('Muy activa (6-7 días/semana)'),
            ),
            const DropdownMenuItem(
              value: 'extremadamente_activa',
              child: Text('Extremadamente activa (entrenamiento intenso)'),
            ),
          ],
          onChanged: (value) {
            setState(() => selectedActivity = value ?? 'moderadamente_activa');
          },
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            final weightLb = double.tryParse(weightController.text);
            final heightFt = double.tryParse(heightController.text);
            final age = int.tryParse(ageController.text);

            if (weightLb != null && heightFt != null && age != null) {
              // Convertir ft'inches format (e.g., 5.8 = 5'8") -> total inches
              final feet = heightFt.truncate();
              final inches = ((heightFt - feet) * 10).round();
              final hInches = (feet * 12 + inches).toDouble();
              
              // Mifflin-St Jeor US Imperial:
              // RMR = 4.54 * W(lb) + 15.88 * H(in) - 4.92 * age + (Gender focus)
              final genderBonus = (selectedGender == 'M') ? 5 : -161;
              final bmr = (4.54 * weightLb) + (15.88 * hInches) - (4.92 * age) + genderBonus;

              final multiplier = switch (selectedActivity) {
                'sedentaria' => 1.2,
                'ligeramente_activa' => 1.375,
                'moderadamente_activa' => 1.55,
                'muy_activa' => 1.725,
                'extremadamente_activa' => 1.9,
                _ => 1.55,
              };

              final tdee = (bmr * multiplier).round();

              widget.onCalculate(tdee);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('TDEE calculado: $tdee kcal/día'),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Por favor completa todos los campos')),
              );
            }
          },
          child: const Text('Calcular TDEE'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    weightController.dispose();
    heightController.dispose();
    ageController.dispose();
    super.dispose();
  }
}
