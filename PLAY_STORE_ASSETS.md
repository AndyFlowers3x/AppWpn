# 🚀 Guía de Activos para Google Play Store - WPN

Esta guía contiene toda la información y especificaciones técnicas necesarias para subir **Weightloss Professional Nutrition (WPN)** a la Google Play Store.

---

## 📝 Ficha de la Tienda (Metadata)

### 1. Título de la App (Máx. 30 caracteres)
`WPN: Nutrición con IA` o `Weightloss Pro Nutrition`

### 2. Descripción Corta (Máx. 80 caracteres)
`Tu asistente de nutrición inteligente con IA, planes de 7 días y control de macros.`

### 3. Descripción Larga (Máx. 4000 caracteres)
**¡Transforma tu salud con el poder de la Inteligencia Artificial!**

**Weightloss Professional Nutrition (WPN)** no es solo otra aplicación de dietas; es tu ecosistema personal de salud diseñado para ofrecerte precisión, motivación y resultados reales.

**¿Qué hace única a WPN?**
*   **🧠 Inteligencia Artificial Gemini:** Consulta a nuestro asistente virtual cualquier duda nutricional en tiempo real. Obtén consejos personalizados y basados en ciencia.
*   **🍎 Planes de Comidas Deterministas:** Generamos planes de 7 días equilibrados y realistas, adaptados a tus necesidades biométricas.
*   **📊 Seguimiento de Macros y Energía:** Visualiza de forma clara tus proteínas, grasas y carbohidratos. ¡Sin complicaciones!
*   **💧 Hidratación Inteligente:** No olvides beber agua. Registra tu consumo diario con un toque.
*   **🔥 Sistema de Rachas (Streaks):** Mantente motivado. Nuestro sistema de gamificación te premia por la consistencia.
*   **⚖️ Cálculos Biométricos Avanzados:** Monitorea tu IMC (BMI) y progreso físico con precisión quirúrgica.

**Privacidad y Seguridad:**
Tus datos son tuyos. Utilizamos tecnología de vanguardia para asegurar que tu información esté protegida en todo momento.

**¡Empieza hoy tu camino hacia una vida más saludable con WPN!**

---

## 🎨 Activos Gráficos (Requerimientos)

| Activo | Especificación | Uso |
| :--- | :--- | :--- |
| **Icono de la App** | 512 x 512 px, PNG (32-bit) | Icono principal en la tienda. |
| **Gráfico de Funciones** | 1024 x 500 px, JPG o PNG | Banner principal en la parte superior. |
| **Capturas de Pantalla** | Mín. 2 (Recomendado 4-8) | Vista previa de la interfaz. |
| **Video Promocional** | Enlace de YouTube | Opcional pero recomendado. |

### 📸 Sugerencias de Capturas de Pantalla (Screenshots)
1.  **Dashboard Principal:** Mostrando el progreso diario y las gráficas.
2.  **Plan de Comidas:** Vista de la receta y los macros del día.
3.  **Chat con IA:** Una interacción con Gemini respondiendo una duda.
4.  **Registro de Agua:** La interfaz limpia de hidratación.
5.  **Perfil Biométrico:** Mostrando el cálculo de IMC y progreso.

---

## 🛠️ Preparación Técnica Final

1.  **Versión del App:** Asegúrate de incrementar el `versionCode` en `pubspec.yaml` antes de cada subida.
2.  **App Bundle:** Genera el archivo `.aab` ejecutando:
    ```bash
    flutter build appbundle
    ```
3.  **Iconos del Sistema:** Verifica que `flutter_launcher_icons` haya generado correctamente los iconos adaptativos.

---

© 2026 MobilePro Solution
