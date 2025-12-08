# CurrencyXchange - Aplicación de Tasas de Cambio

# Información de los Estudiantes
Nombre: Victor Gomez (32234374) y Jonny Leon (31128745)
Grupo: 1501
Materia: Paradigma de Programacion III

# Descripción de la Aplicación
CurrencyXchange es una aplicación Flutter que consume una API pública de tasas de cambio en tiempo real. Permite a los usuarios:
- Ver tasas de cambio actuales para múltiples monedas
- Analizar el historial de tasas con gráficos interactivos
- Convertir cantidades entre diferentes monedas
- Monitorear porcentajes de cambio y tendencias

# API Utilizada
Nombre: Frankfurter API
URL Base: `https://api.frankfurter.app`

# Endpoints Consumidos:
- Tasas actuales: GET /latest?from={base_currency}
- Conversión: GET /latest?amount={amount}&from={from_currency}&to={to_currency}
- Datos históricos: GET /{start_date}..{end_date}?from={base_currency}&to={target_currency}

# Características Principales

# Pantalla Principal (Home)
- Visualización de tasas de cambio actuales
- Selección de moneda base (14 monedas principales)
- Diseño de tarjetas con información clara
- Actualización manual con pull-to-refresh
- Indicadores de cambio porcentual

# Conversor de Monedas
- Conversión en tiempo real entre 14 divisas
- Interfaz intuitiva con intercambio rápido
- Validación de entrada y manejo de errores
- Tasa actual visible durante la conversión
- Formateo automático de números

# Pantalla de Detalles
- Gráfico interactivo de evolución histórica
- Períodos seleccionables (7, 30, 60 días)
- Cálculo de apreciación/depreciación porcentual
- Tabla con historial completo de tasas
- Visualización de tendencias

# Prerequisitos
Asegúrate de tener instalado y configurado el **SDK de Flutter** y las herramientas necesarias (un emulador o dispositivo físico, y un IDE como VS Code).

# Instrucciones para Ejecutar el Proyecto
1.  **Clonar el repositorio**
    Utiliza Git para descargar el proyecto desde tu repositorio:
    ```bash
    git clone [https://github.com/VictorGomez18/evaluacion-flutter-Victor-Gomez-Jonny-Leon.git](https://github.com/VictorGomez18/evaluacion-flutter-Victor-Gomez-Jonny-Leon.git)
    ```

2.  **Navegar al directorio del proyecto**
    Ingresa a la carpeta que se acaba de crear:
    ```bash
    cd evaluacion-flutter-Victor-Gomez-Jonny-Leon
    ```

3.  **Descargar las dependencias**
    Ejecuta el siguiente comando para obtener todos los paquetes y librerías necesarios (definidos en `pubspec.yaml`):
    ```bash
    flutter pub get
    ```

4.  **Ejecutar la aplicación**
    Asegúrate de que tienes un dispositivo virtual (emulador) o físico conectado. Luego, ejecuta:
    ```bash
    flutter run
    ```
    La aplicación se compilará y se iniciará automáticamente en tu dispositivo.

# Capturas de Pantalla del Funcionamiento de la Aplicacion

| Vista | Captura de Pantalla |
|:---:|:---|
| **Inicio** | ![Vista de Inicio](fotos/Inicio.png) |
| **Detalle de Monedas** | ![Vista de Detalle de Monedas](fotos/Detalles.png) |
| **Conversor de Monedas** | ![Vista de Conversor de Monedas](fotos/Conversor.png) |