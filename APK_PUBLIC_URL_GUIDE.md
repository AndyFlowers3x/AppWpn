# 📦 Guía para Generar URLs Públicas de tu APK

Para proporcionar las URLs que te solicitan (probablemente en una consola de revisión o prueba externa), el archivo debe estar alojado en un servidor público. Como el archivo está actualmente en tu computadora, debes subirlo a internet.

Aquí tienes los pasos recomendados usando **GitHub**, que es lo más sencillo para tu proyecto:

---

## 1. Generar el APK Final (Ya lo tienes, pero por si acaso)
Ejecuta este comando en tu terminal para asegurar que tienes la última versión:
```bash
flutter build apk --release
```
El archivo se encuentra en: `build/app/outputs/flutter-apk/app-release.apk`

---

## 2. Cómo obtener la URL Pública (Vía GitHub)

La forma más profesional y fácil es crear una **"Release"** en tu repositorio de GitHub:

1. Ve a tu repositorio en GitHub: `https://github.com/XavierHM-coder/AppWPN`
2. En la columna de la derecha, busca **"Releases"** y haz clic en **"Create a new release"**.
3. Pon un número de versión (ej: `v1.0.0`).
4. Arrastra y suelta el archivo `app-release.apk` en la caja de archivos (binarios).
5. Haz clic en **"Publish release"**.
6. Una vez publicada, haz clic derecho sobre el botón de descarga del APK y selecciona **"Copiar dirección de enlace"**.

Esa es la **URL base del APK** que debes pegar.

---

## 3. ¿Qué pongo en los otros campos?

Para una aplicación Flutter estándar como **WPN**, no necesitas OBB ni parches:

*   **URL base del APK:** (La URL de GitHub que copiaste en el paso anterior).
*   **OBB (Principal):** Déjalo vacío (No aplica para Flutter a menos que pesara más de 150MB y usaras assets externos).
*   **Parche de OBB:** Déjalo vacío.
*   **Divisiones:** Déjalo vacío (Flutter usa App Bundles `.aab` para esto en la Play Store, pero si te piden URL de APK, usa la base).

---

## 💡 Alternativa rápida: Firebase App Distribution
Si tienes configurado Firebase, puedes subirlo ahí y generar un enlace de prueba pública, pero GitHub es más directo para una URL estática de descarga.

---
© 2026 MobilePro Solution
