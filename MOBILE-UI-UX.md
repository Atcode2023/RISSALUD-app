# 📱 Guía de UI/UX y Sistema de Diseño: RISSALUD App (Mobile-First)

## 📝 Descripción
Este documento define las directrices de interfaz y experiencia de usuario (UX) específicamente adaptadas para la aplicación móvil de **RISSALUD** (desarrollada en Flutter). Basado en un enfoque **Mobile-First**, prioriza la legibilidad en pantallas pequeñas, la accesibilidad de las zonas táctiles (Thumb Zone), la navegación fluida y la optimización del espacio vertical mediante gestos y tarjetas compactas.

---

## 🎨 1. Colores, Contrastes y Tipografía (Adaptación Móvil)
*   **Identidad Visual**: Se mantienen los azules y cian corporativos para dar sensación de pulcritud, salud y confianza.
*   **Fondos y Contraste**: Uso de fondos muy claros (`#f4f7fc` o blanco puro) para maximizar la legibilidad incluso en exteriores con luz solar. Las tarjetas siempre deben tener contraste suficiente respecto al fondo.
*   **Modo Oscuro (Dark Mode)**: (Opcional pero recomendado) Tonos azul marino oscuro (`#0A192F`) y grises oscuros (`#112240`) con acentos cian brillantes para no fatigar la vista en uso nocturno.
*   **Tipografía**: Poppins o Roboto. Títulos compactos y números de métricas vitales extragrandes para fácil lectura a un vistazo.

---

## 📐 2. Estructura General y Navegación (Layout)

### Barra de Navegación Inferior (Bottom Navigation Bar)
*   **Reemplazo del Sidebar**: La navegación principal pasa a la parte inferior de la pantalla para estar al alcance del pulgar.
*   **Ítems**: Máximo 4 o 5 accesos directos. Ejemplo: `Inicio (Dashboard)` | `Histérial` | `(+) Nuevo Registro` | `Citas` | `Perfil`.
*   **Estilo**: Íconos de línea (outline) que cambian a rellenos (solid) y adoptan el color principal al estar activos, con un sutil texto inferior o solo el ícono con un indicador visual.

### App Bar (Cabecera Superior)
*   **Cabecera Limpia**: Saludo al médico o paciente ("Good Day, Dr. Nicholls!"), avatar en miniatura, y un ícono de campana para notificaciones.
*   **Sin sobrecarga**: Evitar menús de hamburguesa complejos; preferir la navegación inferior.

---

## 👤 3. Perfil del Paciente y Dashboard (Estructura Compacta)
Para evitar un scroll infinito, la información debe modularse de forma inteligente:

*   **Header del Perfil (Hero Section)**: Foto circular grande, nombre, y etiquetas (chips) pequeñas con datos clave (ej. 🩸 A+, 🎂 34 años, 160cm, 65kg).
*   **Panel de Vitales (Scroll Horizontal o Grid 2x2)**: Las métricas vitales (Presión, Glucosa, O2) se agrupan en tarjetas pequeñas organizadas en su mayoría en un grid de 2 columnas o un carrusel de scroll horizontal para ahorrar espacio vertical.
*   **Gráficos Simplificados**: Mini-gráficos de líneas (Sparklines) dentro de las propias tarjetas, escondiendo los ejes complejos y mostrando solo la tendencia visual y el último valor registrado.

---

## 🚶‍♂️ 4. Flujos "Steppers" y Líneas de Tiempo (Timeline)
La estética limpia y estructurada por pasos ("steps") es ideal para pantallas móviles donde no podemos saturar al usuario:

*   **Historial Clínico (Timeline Vertical)**: 
    - Una delgada línea vertical a la izquierda de la pantalla.
    - Cada evento (Cita, Examen de sangre, Triaje) es un "nodo" (círculo de color) en esa línea.
    - El bloque de texto a la derecha del nodo tiene el diagnóstico en una tarjeta con sombreado muy discreto. ¡Súper visual y ordenado para hacer scroll hacia abajo!
*   **Registros y Formularios en Pasos (Steppers)**:
    - En lugar de un formulario largo, dividir el ingreso de datos de triaje o registro de paciente en "tarjetas/pantallas" por cada paso.
    - **Indicador Superior**: Una barra de progreso horizontal (ej. `[●]───[○]───[○] Paso 1 de 3`).
    - Botones de "Siguiente" fijados en la parte inferior de la pantalla (zona del pulgar).

---

## 🧱 5. Anatomía de Componentes y Ergonomía (Touch Targets)
*   **Botones y Zonas Táctiles**: Todo elemento cliqueable debe medir al menos **48x48 píxeles** de zona invisible para evitar toques erróneos.
*   **Tarjetas (Cards)**: Esquinas redondeadas (`radius: 16px` o `20px`), ocupando el 100% del ancho con márgenes laterales de `16px` o `20px`.
*   **Botón de Acción Flotante (FAB)**: Un botón destacado (comúnmente circular con un '+') en la esquina inferior derecha o en el centro del Bottom Nav, dedicado exclusivamente a la acción principal: *Añadir Lectura / Nuevo Paciente*.
*   **Gestos (Taps & Swipes)**: 
    - *Pull-to-refresh* para actualizar el dashboard.
    - *Swipe-to-delete* o *Swipe-to-edit* en la lista parcial del historial o medicamentos.
    - *Desplegables (Accordions)* para información extensa, mostrando por defecto solo un resumen.
