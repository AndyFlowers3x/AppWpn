# 🥗 Weightloss Professional Nutrition (WPN)

hola

![Plataforma Premium](https://img.shields.io/badge/Status-Production--Ready-brightgreen)
![Flutter](https://img.shields.io/badge/Framework-Flutter-02569B?logo=flutter)
![Supabase](https://img.shields.io/badge/Backend-Supabase-3ECF8E?logo=supabase)
![Gemini AI](https://img.shields.io/badge/AI-Gemini-4285F4?logo=google-gemini)

**Weightloss Professional Nutrition (WPN)** es una ecosistema móvil de vanguardia diseñado para transformar la gestión de la salud y la nutrición a través de inteligencia artificial avanzada y un motor de seguimiento determinista.

---

## 🌟 Características Principales

### 🧠 Core de Inteligencia Artificial
- **Asistente Virtual Gemini**: Integración nativa con Google Generative AI para consultas nutricionales personalizadas.
- **Contexto Multilingüe**: El asistente adapta su respuesta dinámicamente al idioma del usuario (ES, EN, FR, IT).

### 🍎 Motor de Nutrición Determinista
- **Planes de Comidas de 7 Días**: Generación de menús equilibrados sin dependencia de APIs externas para la lógica base.
- **Seguimiento de Macros**: Visualización clara de carbohidratos, proteínas y grasas.
- **Sistema de Bloqueo Pro**: Registro inmutable de comidas una vez completadas para asegurar la integridad de los datos históricos.

### 💧 Hidratación y Salud
- **Rastreador de Agua**: Gestión intuitiva del consumo diario de agua.
- **Cálculos Biométricos**: Motor de cálculo de IMC (BMI) y rangos de salud optimizados para unidades imperiales (lb/ft).

### 🚀 Experiencia de Usuario Premium
- **Dashboard Dinámico**: Indicadores de progreso diario basados en porcentajes de éxito en lugar de simples contadores calóricos.
- **Gamificación**: Sistema de rachas (streaks) para fomentar la adherencia al plan nutritivo.
- **Diseño Ultra-Moderno**: Uso de gradientes, glassmorphism y micro-animaciones para una sensación de aplicación "High-End".

---

## 🛠️ Stack Tecnológico

| Capa | Tecnología |
|---|---|
| **Frontend** | Flutter (Dart) |
| **Estado** | Riverpod |
| **Base de Datos Cloud** | Supabase |
| **Persistencia Local** | Hive & SharedPreferences |
| **IA** | Google Gemini |
| **Navegación** | Go Router |

---

## 📄 Documentación Adicional

Para una revisión detallada de la arquitectura y el estado de la entrega, consulte:
- [Auditoría para Cliente (PRO)](./AUDIT_CLIENT_PRO.md)
- [Guía de Migración de Base de Datos](./SUPABASE_MIGRATION.sql)
- [Módulo de Nutrición](./NUTRITION_MODULE_README.md)

---

## 🚀 Despliegue y Lanzamiento

Para facilitar el proceso de publicación en la Google Play Store, se han creado los siguientes recursos:

*   **[Política de Privacidad](./PRIVACY_POLICY.md)**: Requisito indispensable para Google Play.
*   **[Guía de Activos (Play Store)](./PLAY_STORE_ASSETS.md)**: Títulos, descripciones y especificaciones técnicas.


---

## 🚀 Instalación y Desarrollo

1.  **Requisitos**: Flutter SDK (Latest Stable).
2.  **Configuración**:
    - Clonar el repositorio.
    - Copiar `.env.template` a `.env` y configurar las claves de Supabase y Gemini.
    - Ejecutar `flutter pub get`.
3.  **Ejecución**:
    ```bash
    flutter run
    ```

---

© 2026 MobilePro Solution - Todos los derechos reservados.
