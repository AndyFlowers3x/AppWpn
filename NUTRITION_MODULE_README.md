# Sistema de Seguimiento Nutricional con Asistente IA

Una implementación completa y moderna de un módulo de seguimiento nutricional para Flutter con análisis inteligente, persistencia de datos y un asistente IA.

## 📋 Características

### 1. **Arquitectura de Datos**
- ✅ Modelo completo de alimentos (`FoodItem`) con información nutricional
- ✅ Sistema de consumo de alimentos (`FoodConsumption`) con cantidad y unidad
- ✅ Datos nutricionales diarios (`DailyNutritionData`) con agregación de macronutrientes
- ✅ Objetivos nutricionales configurables (`NutritionGoals`)
- ✅ Historial de progreso (`HistoricalProgress`) con análisis temporal

### 2. **Macronutrientes Inteligentes**
```dart
// Cálculo automático de calorías y operaciones
final macros = Macronutrients.calculate(
  protein: 30,
  carbs: 50,
  fat: 15,
);

// Operaciones algebraicas
final difference = targetMacros - consumedMacros;
final scaled = macros.scale(0.5); // Para porciones
```

### 3. **Servicios de Lógica**

#### `NutritionCalculationService`
- Cálculo de IMC (Índice de Masa Corporal)
- Cálculo de TMB (Tasa Metabólica Basal) - Fórmula Harris-Benedict
- Cálculo de TDEE (Gasto Energético Total Diario)
- Distribución de macronutrientes según objetivo
- Recomendaciones de déficit/superávit calórico

#### `ProgressAnalysisService`
- Análisis de progreso semanal y mensual
- Detección de patrones nutricionales
- Comparación entre períodos
- Cálculo de adherencia a objetivos
- Identificación de tendencias

#### `InsightGenerationService`
- Generación automática de insights contextuales
- Análisis de consumo vs objetivos
- Detección de logros
- Recomendaciones personalizadas
- Advertencias sobre desbalances

### 4. **Persistencia con Hive**
Base de datos local altamente eficiente:
```dart
// Automático - persistencia transparente
await repository.saveDailyNutritionData(dailyData);
final history = await repository.getHistoricalProgress();
```

### 5. **Estado con Riverpod**
Manejo robusto del estado:
```dart
// Providers para datos, objetivos, insights
final dailyData = ref.watch(dailyNutritionProvider);
final insights = ref.watch(insightsProvider(currentDate));
final summary = ref.watch(progressSummaryProvider);
```

### 6. **UI Moderna y Responsiva**

#### Dashboard Principal
- **Tarjeta de Calorías**: Consumidas vs Objetivo con barra de progreso
- **Tarjetas de Macronutrientes**: Proteína, Carbohidratos, Grasas, Agua
- **Asistente IA**: Widget dinámico con insights contextuales
- **Notas de Rendimiento**: Análisis automático del día
- **Historial de Comidas**: Lista optimizada con opciones

#### Pantalla de Análisis
- Resumen semanal con 7 métricas
- Tendencia calórica con comparativa
- Detección de patrones
- Resumen mensual
- Adherencia a objetivos

#### Configuración de Objetivos
- Entrada manual o cálculo automático (TMB/TDEE)
- Soporte para múltiples niveles de actividad
- Validación completa de datos
- Distribución automática de macronutrientes

### 7. **Asistente IA Inteligente**

El bot proporciona:
- ✨ **Insights Positivos**: Celebra logros ("¡Vas muy bien!")
- ⚠️ **Advertencias**: Identifica problemas ("Estás bajo en proteína")
- 💡 **Sugerencias**: Recomendaciones actionables
- 🏆 **Logros**: Reconoce hitos importantes
- 📊 **Estadísticas Semanales**: Cambios porcentuales

**Ejemplos de Insights:**
```
✨ "¡Excelente ingesta de proteína! 135g / 150g"
⚠️ "Estás consumiendo 450 calorías menos que tu objetivo"
💡 "Considera aumentar tu ingesta nutricional"
🏆 "¡Redujiste azúcares en 15% esta semana!"
📈 "Tu consumo de proteína aumentó en 10%"
```

### 8. **Generación de Recetas y Alternativas con IA**
Nueva integración con Gemini AI para asistencia culinaria:
- ✨ **Recetas Personalizadas**: Genera instrucciones paso a paso basadas en los ingredientes de cada comida.
- 🔄 **Sugerencia de Alternativas**: Propone variaciones saludables si el usuario no tiene un ingrediente o desea cambiar el platillo.
- 💾 **Persistencia de Recetas**: Las instrucciones generadas se guardan junto al plan para acceso offline.

### 9. **Exportación de Reportes PDF Profesionales**
Generación de documentos listos para imprimir:
- 📊 **Reporte de 7 Días**: Resumen completo de la semana con desglose diario.
- 🌐 **Multi-idioma Nativo**: El PDF se genera automáticamente en el idioma del usuario (ES, EN, FR, IT).
- 👨‍🍳 **Inclusión de Recetas**: Todas las recetas generadas por IA se incluyen en el documento.
- 👤 **Header Personalizado**: Incluye datos físicos del usuario y metas calóricas para seguimiento profesional.

### 10. **Seguridad y Restricciones de Progreso**
- 🔒 **Bloqueo Secuencial**: No se permite acceder o modificar días futuros hasta que el día actual sea marcado como completado.
- 📏 **Normalización de Unidades**: Sistema inteligente que distingue entre sólidos (g) y líquidos (ml/L) con conversión automática.

## 🏗️ Estructura de Archivos

```
lib/
├── shared/
│   ├── models/
│   │   ├── macronutrients.dart          # Clase de macronutrientes
│   │   ├── food_item.dart               # Alimentos
│   │   ├── food_consumption.dart        # Consumo registrado
│   │   ├── daily_nutrition_data.dart    # Datos diarios
│   │   ├── historical_progress.dart     # Historial
│   │   ├── nutrition_goals.dart         # Objetivos
│   │   └── bot_insight.dart             # Insights del bot
│   ├── services/
│   │   └── nutrition/
│   │       ├── nutrition_calculation_service.dart    # Cálculos
│   │       ├── progress_analysis_service.dart        # Análisis
│   │       ├── insight_generation_service.dart       # Insights
│   │       ├── nutrition_repository.dart              # Persistencia
│   │       └── nutrition_providers.dart               # Riverpod
│   └── nutrition_exports.dart           # Barrel file
│
├── features/
│   └── progress/
│       └── presentation/
│           ├── screens/
│           │   ├── progress_dashboard_screen.dart     # Dashboard principal
│           │   ├── progress_analytics_screen.dart     # Análisis
│           │   └── nutrition_goals_setup_screen.dart  # Configuración
│           ├── widgets/
│           │   ├── status_cards.dart                  # Tarjetas de estado
│           │   └── bot_and_notes.dart                 # Bot e insights
│           └── progress_exports.dart                  # Barrel file
```

## 🚀 Uso Básico

### 1. **Inicializar la Persistencia**
```dart
final repository = ref.watch(nutritionRepositoryProvider);
await repository.init();
```

### 2. **Establecer Objetivos**
```dart
final goals = NutritionGoals.fromCalories(
  dailyCalories: 2000,
  proteinPercentage: 0.30,
  carbsPercentage: 0.45,
  fatPercentage: 0.25,
);

await ref.read(nutritionGoalsProvider.notifier).setGoals(goals);
```

### 3. **Registrar Alimento**
```dart
final food = FoodItem(
  id: '1',
  name: 'Pollo a la parrilla',
  calories: 165,
  protein: 31,
  carbs: 0,
  fat: 3.6,
);

await dailyNotifier.addFoodConsumption(food, 150, 'g', MealType.lunch);
```

### 4. **Obtener Insights**
```dart
final insights = ref.watch(insightsProvider(DateTime.now()));

insights.when(
  data: (insightsList) {
    // Mostrar insights en la UI
  },
  loading: () => CircularProgressIndicator(),
  error: (error, _) => Text('Error: $error'),
);
```

## 📊 Ejemplos de Datos Generados

### Macronutrientes
```
Consumidas:  135g proteína, 180g carbs, 45g grasas = 1845 kcal
Objetivo:    150g proteína, 225g carbs, 65g grasas = 2000 kcal
Restante:     15g proteína,  45g carbs, 20g grasas =  155 kcal
```

### Análisis Semanal
```
Días registrados: 6/7
Promedio diario: 1950 kcal
Adherencia: 87% (Excelente)
Tendencia: -2.5% (Déficit controlado)
```

### Patrones Detectados
```
✓ Consumo de proteína: Adecuado (35g/día promedio)
✓ Consistencia: Excelente (6 días de registro)
⚠ Ingesta de agua: Baja (3.8 vasos/día promedio)
```

## ⚙️ Configuración Avanzada

### Cálculo Automático de Necesidades Calóricas
```dart
final calculationService = ref.watch(nutritionCalculationServiceProvider);

// Fórmula Harris-Benedict
final bmr = calculationService.calculateBMR(
  gender: 'M',           // Masculino
  weight: 75.0,          // kg
  height: 180.0,         // cm
  age: 30,               // años
); // BMR = ~1800 kcal

// Con nivel de actividad
final tdee = calculationService.calculateTDEE(bmr, 1.55); // Moderadamente activo
// TDEE = ~2790 kcal

// Déficit para pérdida de peso (15%)
final dietCalories = calculationService.calculateDeficitCalories(tdee, 0.15);
// Diet = ~2371 kcal
```

### Detección de Patrones
```dart
final patterns = analysisService.detectPatterns(history);

if (patterns.hasCalorieDeficit) {
  // Mostrar alerta
}
if (patterns.isConsistent) {
  // Celebrar consistencia
}
if (patterns.hasProteinDeficiency) {
  // Recomendar más proteína
}
```

## 🎨 Personalización de Colores

```dart
// Tarjeta de nutrientes
MacroNutrientCard(
  label: 'Proteína',
  current: 135,
  target: 150,
  unit: 'g',
  color: Colors.red,      // Personalizable
  icon: Icons.fitness_center,
);

// Bot
NutritionBotWidget(
  insights: insightsList,
  // Usa gradientes dinámicos según tipo de insight
);
```

## 📱 Responsividad

Todos los widgets son responsive:
- ✅ Adaptados para pantallas pequeñas (móviles)
- ✅ Optimizados para tablets
- ✅ Scroll fluido sin errores de layout
- ✅ GridView dinámico que se ajusta

## 🔒 Validación y Manejo de Errores

```dart
// Validación automática
if (totalMacros.protein > target * 1.2) {
  // Advertencia: exceso de proteína
}

// Manejo de persistencia
try {
  await repository.saveDailyNutritionData(data);
} catch (e) {
  // Error handling amigable
}

// Operaciones seguras
final remaining = (targetMacros - consumed).clamp(0, infinity);
```

## 📈 Análisis Temporal

### Semanal
```dart
final weekData = history.getWeekData(DateTime.now());
final weeklyAvg = history.getWeeklyAverage(DateTime.now());
final trend = history.getCalorieTrend(DateTime.now());
```

### Mensual
```dart
final monthData = history.getMonthData(2026, 3);
final monthlyAvg = history.getMonthlyAverage(2026, 3);
```

## 🎯 Next Steps

Para integrar completamente:

1. **Conectar con Router**
   ```dart
   GoRoute(
     path: '/progress',
     builder: (context, state) => const ProgressDashboard(),
   ),
   ```

2. **Agregar Más Alimentos**
   - Integrar con API de nutrición (USDA, etc.)
   - Sincronizar con bases de datos

3. **Mejorar Insights**
   - Integrar ML para predicciones
   - Análisis de tendencias a largo plazo
   - Recomendaciones más personalizadas

4. **Sincronización Cloud**
   - Guardar datos en Firebase
   - Sincronizar entre dispositivos

## 🔗 Dependencias Utilizadas

flutter_riverpod: ^2.4.9      # State management
hive: ^2.2.3                   # Persistencia
hive_flutter: ^1.1.0          # Adaptador Hive
uuid: ^4.5.3                   # IDs únicos
intl: ^0.20.2                  # Internacionalización
google_fonts: ^8.0.2           # Tipografía
fl_chart: ^1.2.0               # Gráficas
pdf: ^3.12.0                   # Generación de PDF
printing: ^5.14.3              # Interacción con impresora y fuentes
google_generative_ai: ^0.4.7   # Motor de IA Gemini
```

## 📝 Licencia

Este módulo es parte del proyecto NutriApp y sigue las mismas licencias.

---

**Desarrollado con ❤️ para un seguimiento nutricional inteligente y accesible.**
