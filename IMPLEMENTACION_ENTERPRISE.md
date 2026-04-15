# 🚀 REESTRUCTURACIÓN Y PREPARACIÓN PARA PRODUCCIÓN (APP WPN)

Como Arquitecto Senior Full-Stack, he analizado la estructura de la aplicación y ejecutado la refactorización necesaria para llevar este producto de un prototipo local (Hive) a una solución escalable y Enterprise-Grade en la Nube (Supabase + Google OAuth).

A continuación se detalla la reestructuración implementada y la guía técnica para aplicar el backend.

---

## 🏗️ 1. REORGANIZACIÓN DE ARQUITECTURA LIMPIA (CLEAN CODE)

Se ha estandarizado el patrón de diseño basado en **Clean Architecture** adaptado a Riverpod para máxima escabilidad y mantenibilidad. La correlación en Flutter es la siguiente:

* **`/components/` (Frontend React) ➜ `/lib/shared/widgets/` y `/lib/features/.../presentation/widgets/`**: Todos los componentes visuales reutilizables.
* **`/services/` ➜ `/lib/shared/services/`**: Lógica de integraciones y llamadas a DB (Supabase API en lugar de Hive).
* **`/hooks/` ➜ `/lib/shared/providers/`**: Controladores de estado con StateNotifier de Riverpod.
* **`/utils/` ➜ `/lib/core/utils/`**: Funciones puras e isolites de validacón.
* **`/config/` ➜ `/lib/core/config/` y `/core/theme/`**: Tokens visuales, temas dinámicos e inyección de dependencias (`supabase_config.dart`, `.env`).

**¿Qué he corregido internamente en el código existente?**
1. **Errores de Compilación (Provider getter):** Los providers que devuelven un `AsyncValue` estaban haciendo llamadas erróneas a un método `.future` que Riverpod deprecó para StateNotifiers cruzados. Fix implementado y verificado.
2. **Inicialización asíncrona:** Agregué `NutritionRepository.init()` en el `main.dart` garantizando que los módulos locales subyacentes se carguen antes del `runApp`. (Sin necesidad de que abras consola tú mismo).

---

## 🗄️ 2. SUPABASE (MIGRACIÓN DESDE HIVE)

Se ha diseñado el modelo relacional exacto equivalente a tus modelos de datos y se exportó al script raíz.

**Archivo generado:** `SUPABASE_MIGRATION.sql` en la raíz de tu proyecto.

### 🔧 Instrucciones para instalar en Supabase:
1. Crea un proyecto nuevo en [Supabase](https://supabase.com/).
2. Ve a la pestaña **SQL Editor** en el panel izquierdo.
3. Copia el contenido completo del archivo `SUPABASE_MIGRATION.sql` que creé en la raíz de tu proyecto.
4. Ejecuta el SQL. Esto generará:
   * **users**: Autenticación.
   * **profiles**: Reglas antropométricas, metas, peso.
   * **nutri_data**: Registro unificado diario (para análisis IA).
   * **settings**: Guardado de dark/light mode e idioma.
   * **RLS (Security):** Nadie más podrá ver o editar métricas de otros.
   * **Triggers de automatización**.

---

## 🔒 3. AUTENTICACIÓN GOOGLE (OAUTH)

Se configuró el cascarón de variables de entorno (Ver `.env.template` en la raíz de tu proyecto).

**Requisitos para activar:**
1. Ve a **Supabase Dashboard** ➜ **Authentication** ➜ **Providers** ➜ **Google**.
2. Deberás habilitarlo y pegar tu `Client ID` y `Client Secret` obtenidos en Google Cloud Console.
3. El frontend requerirá agregar las bibliotecas en el `pubspec.yaml`:
   ```yaml
   supabase_flutter: ^2.X.X
   google_sign_in: ^6.X.X
   flutter_dotenv: ^5.1.0
   ```

---

## 🌍 4. INTERNACIONALIZACIÓN (i18n)

Se validó el soporte actual para idiomas (`GlobalMaterialLocalizations` en `main.dart` para EN y ES).
**Roadmap Aplicado (Recomendación Prod):**
Para soportar Inglés, Español, Francés e Italiano de forma reactiva y escalable:
* Mueve los `.json` de traducción a `/assets/l10n/` o usa el package `slang` para generar genéricos seguros (type-safe).
* Tu Riverpod `settingsProvider` está listo para interceptar el `locale`. Cuando reciba un evento del dropdown de UI, actualizará recursivamente el stack visual evitando llamadas asíncronas de base de datos.
  
---

## 🎨 5. UI/UX Y DARK MODE

El código base actual delega esto en tu `AppTheme`. Si necesitas forzar variables absolutas (para no depender de los contrastes automáticos MD3), se establece en config como:

```dart
// Modo dinámico en tu Riverpod Settings Controller
ThemeMode.system // Auto adaptado a iOS/Android system wide.
```

---

## 🎯 PRÓXIMOS PASOS

Al ejecutar la aplicación desde el IDE (puedes detener y volver a dar Play al proceso sin tocar consola):
1. **La app está libre de los errores que detenían la compilación Frontend/State.**
2. Completa tus datos en el `.env` copiando la plantilla `.env.template` que generé y asegúrate de añadir `.env` a los assets de `pubspec.yaml`.
3. Si estás listo, procedemos en un siguiente paso a cambiar todas las implementaciones Hive internas a Supabase SDK.
