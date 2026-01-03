# MANIFIESTO DEL PROYECTO: GESTOR DE CHEQUES (ANDROID)

## 1. Misión y Visión
Construir una herramienta móvil robusta, segura y eficiente para la gestión de cheques diferidos, permitiendo al usuario (Arquitecto) mantener un control financiero estricto y prevenir olvidos o errores en los pagos.

## 2. Principios Fundamentales
*   **Robustez sobre Velocidad:** Preferimos un código testeado y sólido a una entrega rápida pero frágil.
*   **Claridad y Mantenibilidad:** El código debe ser auto-explicativo. La deuda técnica se paga al contado.
*   **Experiencia de Usuario (UX):** La interfaz debe ser intuitiva, minimalista (Material 3) y directa. Sin fricción.
*   **Integridad de Datos:** La persistencia local (`sqflite`) es crítica. No se pierden datos.

## 3. Estrategia Técnica
*   **Arquitectura:** MVC/MVVM simplificado con `Provider` para gestión de estado.
*   **Persistencia:** SQL directo vía `sqflite` para control total de las consultas.
*   **Flujo de Trabajo:** TDD (Test Driven Development) estricto.
    1.  Prueba (Falla).
    2.  Código (Pasa).
    3.  Refactorización.
*   **Control de Versiones:** Ramas por funcionalidad (`feature/nombre`), Pull Requests obligatorios, nunca commit directo a `main`.

## 4. Definición de Éxito
Una aplicación compilable en Android, libre de errores críticos, que permita el ciclo completo de vida de un cheque (creación, seguimiento, cambio de estado) con una persistencia de datos infalible.
