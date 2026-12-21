# gym_app — Contexto del proyecto

App de gimnasio pensada para Venezuela. La hacen dos estudiantes de Ingeniería
Informática; es su primera app. **Quieren aprender**: explica brevemente qué haces
y por qué en cada paso.

## Principios del producto
- **Offline-first**: todo funciona sin internet (apagones y cortes de señal
  frecuentes). Los datos viven en el teléfono; la sincronización con el backend es
  posterior y opcional.
- **Liviana**: debe ir bien en Android de gama baja y gastar pocos datos. Evitar
  dependencias pesadas, imágenes grandes y peticiones de red innecesarias.
- **Interfaz en español**. El código (clases, variables, archivos, tablas) va en inglés.

## Stack
- Flutter para **Android y web** (org `com.gymapp`). La web sirve para probar sin instalar
  el APK y para iPhone (Safari → «Agregar a pantalla de inicio»).
- Almacenamiento local: **Drift (SQLite)**. Relacional, consultas SQL para gráficas,
  migraciones, `watch()` reactivo y mapeo directo a Postgres/Supabase.
- Estado: **Riverpod** (`flutter_riverpod`, sin generación de código por ahora).
- IDs: paquete `uuid`.
- Backend (futuro, no ahora): Supabase (Postgres).

## Alcance del MVP
1. Registrar entrenamientos: ejercicios, series, repeticiones y peso.
2. Rutinas prediseñadas (principiante, hipertrofia, en casa sin equipos).
3. Historial y gráficas de progreso.
4. Contador de calorías con comida venezolana (arepa, cachapa, pabellón, empanadas…).
5. Todo funcionando sin conexión.

## Hoja de ruta (aprobada 2026-12-14)
Principio: **la IA es una capa encima, no el cimiento.** Todo lo esencial funciona
offline con reglas y datos propios; la IA (cuando haya internet) usa esas piezas.

**Fase 1 — offline y gratis**
1. Pantallas para registrar entrenamientos ✅
2. Calendario con racha (días entrenados, total del mes) ✅
3. Perfil + cuestionario inicial + calculadora de calorías/macros por objetivo ✅
   (definición, volumen, recomposición/"gordiflaco"; Mifflin-St Jeor)
4. Generador de rutinas por reglas (objetivo, nivel, días, gym/casa) con el catálogo ✅
5. Base de comida venezolana + contador de calorías ✅

Gráficas de progreso (peso corporal y mejor serie por ejercicio) ✅ → **MVP completo**.
Siguiente: pulir con uso real (pruebas en teléfono), luego Fase 2.

**Fase 2 — con internet:** Supabase (cuentas + sync) y chatbot de IA. La clave de la
API va en una Edge Function, nunca en la app; límite de mensajes por usuario. La IA
traduce lo que dice el usuario a datos de NUESTRA base (comida, ejercicios) y sus
respuestas se validan antes de guardarse. Avisos: no es consejo médico; cuidado con
menores y trastornos alimenticios.

**Fase 3:** competencias entre amigos (empezar por constancia/progreso relativo,
no por peso máximo, para evitar trampas y comparaciones injustas).

La pantalla inicial NO es el chat (sin internet se vería rota): primero un cuestionario
de bienvenida y luego un inicio con resumen del día y botón al asistente.

## Forma de trabajo
- **Autonomía (2026-12-14):** los dueños autorizaron a Claude a avanzar por la hoja de
  ruta sin pedir permiso en cada paso. Igual: un commit por paso, explicar qué y por qué.
- Pasos pequeños. Nunca hacer toda la app de una vez.
- Antes de programar algo nuevo: proponer estructura/modelo de datos y **esperar aprobación**.
- En cada paso: explicar qué se hizo y por qué.
- Actualizar este archivo cuando se tome una decisión.

## Convenciones de datos
- IDs `TEXT` con UUID v4 generados en el teléfono (evita choques al sincronizar).
- Todas las tablas sincronizables llevan `created_at`, `updated_at`, `deleted_at`
  (borrado lógico, para que el borrado también se sincronice).
- Fechas en UTC, guardadas como texto ISO-8601 (`store_date_time_values_as_text` en
  `build.yaml`), así se leen de vuelta en UTC. Peso siempre en **kg** (lb solo en pantalla).
- Enums guardados como texto (`textEnum`): nunca renombrar un valor sin migración.
- Ejercicios precargados con id estable (`stableId`, UUID v5): la misma clave da el
  mismo id en todos los teléfonos. No cambiar las claves de `default_exercises.dart`.
- **Migraciones** (versión actual: 5):
  1. ANTES de tocar tablas, el esquema actual ya debe estar en `drift_schemas/`.
  2. Cambiar tablas, subir `schemaVersion`, `dart run build_runner build`.
  3. `dart run drift_dev make-migrations` → genera `app_database.steps.dart`, la foto
     nueva en `drift_schemas/` y pruebas en `test/drift/`.
  4. Escribir el paso `fromNToM` en `onUpgrade: stepByStep(...)`. Nunca editar pasos viejos.
  5. Agregar datos de ejemplo a la prueba de integridad en `test/drift/.../migration_test.dart`.

## Estructura (organizada por funcionalidad)
```
lib/
├── main.dart, app.dart
├── core/
│   ├── database/   app_database.dart, database_provider.dart, enums.dart,
│   │               tables/ (una tabla por archivo), seed/
│   ├── theme/
│   └── utils/      id_generator.dart
├── l10n/           app_es.arb (textos en español, gen-l10n)
├── app_shell.dart  barra de navegación inferior (IndexedStack con las pestañas)
└── features/<funcionalidad>/{data,domain,presentation}
```
- `domain/`: lógica pura (sin Flutter ni BD), p. ej. racha y calendario. Fácil de probar.
- `data/` (repositorio) es lo único que toca la BD; las pantallas no usan Drift directamente.
- Providers de pantalla en `features/<f>/presentation/*_providers.dart`.

## Interfaz
- Flutter 3.50 usa el paquete **`material_ui`** (Material fuera del framework):
  importar `package:material_ui/material_ui.dart`, no `package:flutter/material.dart`.
- Textos: `lib/l10n/app_es.arb` → `flutter gen-l10n` (automático con `generate: true`).
  Usar `AppLocalizations.of(context).clave`. Nunca escribir textos fijos en los widgets.
  No hace falta `flutter_localizations`: `material_ui` ya trae las traducciones.
- Tema en `core/theme/app_theme.dart` con la **paleta de Biggie** (`core/theme/app_colors.dart`):
  blanco, azul oscuro #0F1E3D (texto, pestaña activa), gris azulado #F1F4F9 (tarjetas),
  texto secundario #55607A, **naranja #FF5A1F solo como acento** (botón principal con
  texto azul oscuro, progreso, FAB), naranja-texto #C2410C (texto/ícono naranja sobre
  blanco), lima #B8F04A (récords, con texto azul). Nunca texto #FF5A1F sobre blanco.
  Modo oscuro (sigue al sistema): fondo azul oscuro, superficies #1A2B52, texto blanco.
  `FilledButton.tonal` también sale naranja: usar `AppTheme.secondaryButton` /
  `tertiaryButton`.
- Botones grandes (56 px): se usan con las manos sudadas en el gym.
- En el tema, modificar estilos con `base.textTheme.x.copyWith(...)`; un `TextStyle`
  nuevo pierde la fuente.
- Números como en Venezuela: coma decimal (`formatWeight`, `parseDecimal` en `core/utils`).
- Búsquedas sin acentos ni mayúsculas (`matchesSearch`).
- Nombres de enums en español: extensiones `label(l10n)` en `core/l10n/enum_labels.dart`.

## Biggie, la mascota (guía de los dueños, 2026-12-21)
- Gorila «reconchito pero papeado»; bonachón, motivador, despistado. **Nunca regaña.**
  Tono: corto, de tú, humor venezolano suave, celebra el esfuerzo.
- SVG en `assets/biggie/` (no redibujarlo ni cambiarle colores en código; solo escalar).
  Widget `Biggie(mood:, size:)` en `core/widgets/biggie.dart` (margen 10 %, texto
  alternativo) y `BiggieMessage` (Biggie + texto) para vacíos y errores.
  Ánimos: `ready` (Listo), `letsGo` (¡Vamos!), `outOfBreath` (Sin aire), `streak` (¡Racha!).
- **Máximo uno por pantalla, nunca durante el entrenamiento en curso**, nunca sobre naranja.
- Dónde está: Inicio (`home_greeting.dart`: Listo / ¡Racha! con racha activa / Sin aire
  tras 10 días sin entrenar, con su frase); Rutina (40 px junto al título, 160 px sin
  rutina); resumen del entrenamiento (¡Vamos! 160 px, o ¡Racha! con récord); vacíos
  (historial, diario, Mis rutinas, crear plan) y errores (Sin aire).
- Ícono: Android adaptativo (fondo naranja + cara, `mipmap-*/ic_launcher_foreground`),
  web `icons/`; carga: ícono centrado sobre blanco (azul oscuro en modo oscuro).
  PNG generados desde los SVG con Chromium (no hay herramienta en el repo; ver commit).
- No existen aún: temporizador de descanso (Sin aire), logros, perfil/ajustes,
  notificaciones push. Cuando se hagan, seguir la tabla de la guía.

## Decisiones de producto
- **Racha semanal**, no diaria: semanas seguidas con ≥1 entrenamiento (los días de
  descanso son parte del entrenamiento). La semana actual no rompe la racha hasta que
  termina. Semanas de lunes a domingo (`startOfWeek`).
- Fechas de calendario = días locales (`dateOnly`); mover días con `DateTime(y, m, d + n)`.
- **Bienvenida**: el cuestionario aparece solo a usuarios nuevos (sin perfil, sin
  entrenamientos terminados ni en curso). «Ahora no» lo oculta en esa sesión. El mismo
  cuestionario sirve para editar el perfil (botón ✎ en Nutrición).
- El plan de nutrición no se guarda: se **deriva** del perfil + último peso
  (`nutritionPlanProvider`), así siempre está actualizado.
- Pestañas: Inicio, Rutina, Historial, Nutrición. Nutrición tiene dos sub-pestañas:
  **Hoy** (diario de comida, se abre primero) y **Mi plan** (calorías/macros, peso, consejos).
- Diario: se anota por **porciones** (pasos de ½) y comida (desayuno, almuerzo, merienda,
  cena; sugerida por la hora). Comidas propias: solo las kcal son obligatorias. En días
  pasados se guarda a las 12:00 locales. Sin perfil, el diario funciona sin objetivo.
- **Rutina**: se crea desde el perfil (generador) o eligiendo una prediseñada
  (Principiante, Hipertrofia, En casa sin equipos). Inicio muestra «Hoy te toca» con el
  siguiente día; «Entrenamiento libre» sigue disponible. Al empezar un día, los ejercicios
  se copian al entrenamiento con su objetivo (series × reps) y la 1.ª serie se
  precarga con reps mínimas.
- **Rutinas guardadas**: en el detalle de un entrenamiento hecho, «Repetir» (lo empieza
  de nuevo con los mismos ejercicios) y «Guardar rutina» (agregarlo como día a la rutina
  activa o crear una nueva). Objetivo = el de la rutina si tenía, si no las series de
  trabajo hechas y reps mín.–máx. (`routine_from_workout.dart`). Tiempo/cardio: reps 0–0
  («3 series»). Rutina → ⋮ → «Mis rutinas» para cambiar entre las guardadas o borrarlas;
  ⋮ de cada día → «Quitar este día» (siempre queda al menos uno).
- **«Cómo te fue»** (análisis por reglas, sin internet; base para la IA de la fase 2):
  al terminar un entrenamiento se abre su detalle con la tarjeta de análisis.
  `features/analysis/domain/workout_analysis.dart` compara cada ejercicio con los
  entrenamientos terminados **anteriores** (`watchPreviousSets`), con la misma métrica de
  las gráficas: primera vez, récord nuevo o comparación con la última vez (mejor/igual/
  menos). Si todas las series de trabajo llegan al tope de reps (objetivo de la rutina,
  o 12 sin rutina) y se hicieron las series del objetivo → «prueba con» peso redondeado
  al paso (2,5 kg / 5 lb) + un paso; sin peso → «haz más o una variante más difícil».
  Avisa si faltaron series del objetivo. La IA futura leerá estos `Insight` en vez de
  calcular por su cuenta.
- Historial tiene dos sub-pestañas: **Calendario** y **Progreso**. Gráficas dibujadas a mano
  (`CustomPainter`, sin librería). Por ejercicio: la **serie más pesada** de cada
  entrenamiento terminado (sin calentamiento; a igual peso, más reps). Ejercicios sin
  peso (todo 0 kg) se miden por repeticiones; los de tiempo, por el mayor tiempo; el
  cardio, por la mayor distancia (o tiempo si nunca anotó km). Etiquetas = valor real
  más alto y más bajo.
- **Cardio/tiempo** en el entrenamiento: columnas Tiempo | Km. Editor propio
  (`timed_set_sheet.dart`): cardio en minutos (± 5) + km opcional; tiempo en segundos (± 15).
- **kg / lb**: preferencia global (`weightUnitProvider`), se cambia con «Cambiar a
  libras» (menú ⋮ del entrenamiento) o en el editor de series. Solo pesos del gym
  (series, volumen, progreso por ejercicio); el peso corporal siempre en kg. Pasos ± 2,5 kg / 5 lb.
  Conversión en `core/utils/weight_units.dart`; en la BD siempre kg.
- Volumen = Σ peso × reps de series que no son de calentamiento.
- Historial con SQL a mano (`customSelect` + `readsFrom`) para los totales con GROUP BY.

## Pruebas
- Repositorios: BD real en memoria (`AppDatabase(NativeDatabase.memory())`).
- Pantallas (widget tests): **repositorio falso** (`test/helpers/fake_*`) con
  `overrideWithValue`. `pumpApp` (app completa) y `pumpScreen` (una pantalla) ya
  sobrescriben todos los repositorios (también `FakeSettingsRepository`, en kg); por defecto el usuario TIENE perfil y NO tiene rutina
  (`FakeRoutineRepository.withRoutine()` para una de 2 días). NO usar Drift en widget tests: sus `watch()` dejan la prueba
  colgada con el reloj falso de `testWidgets`.
- Con el cronómetro en pantalla, NO usar `pumpAndSettle` (nunca termina): usar
  `settle()` (pump + 1 s) de `test/helpers/pump_app.dart`.
- Riverpod 3 **pausa los providers de widgets ocultos** (p. ej. durante la animación de
  una pestaña): tras cambiar de sub-pestaña, hacer `settle()` dos veces.
- Un provider que solo se **lee** (`ref.read`) en un callback está pausado y vacío: la
  pantalla debe hacer `ref.watch` de él (p. ej. `activeRoutineProvider` en el detalle).
- `Dismissible` necesita dos `settle()` (deslizar + encoger). El SnackBar también es un
  `Dismissible`: buscar dentro de la tarjeta.

## Reglas de los repositorios
- Toda escritura actualiza `updatedAt`. Nunca se borra de verdad: se pone `deletedAt`,
  y toda lectura filtra `deletedAt IS NULL`. Al borrar un padre, se marcan también los hijos.
- Escrituras de varias filas van en `transaction()` (un apagón no deja datos a medias).
- El reloj se inyecta (`clock`) para poder probar las fechas.
- Lecturas para pantallas: `Stream` con `watch()` (la UI se redibuja sola).
- `WorkoutRepository` (`features/workouts/data/`): solo un entrenamiento en curso a la vez
  (`startWorkout` reanuda el existente); las series se renumeran 1..n al borrar una.

## Modelo de datos (función 1)
- `exercises`: catálogo (name, muscle_group, equipment, is_custom, tracking). 57 precargados.
- `workouts`: sesión (name?, started_at, ended_at? → null = en curso, notes?).
- `workout_exercises`: ejercicio dentro de una sesión (workout_id, exercise_id, order_index, notes?).
- `exercise_sets`: serie (workout_exercise_id, set_number ≥1, reps ≥0, weight_kg ≥0, is_warmup).
- Claves foráneas activas (`PRAGMA foreign_keys = ON`). Borrar un workout borra en
  cascada; no se puede borrar un ejercicio que esté en uso (restrict).

## Modelo de datos (perfil y nutrición, v2)
- `user_profiles`: una fila por teléfono (sex, birth_year, height_cm, goal, experience,
  daily_activity, training_days_per_week, training_location).
- `body_weight_entries`: historial de peso (measured_at, weight_kg > 0). Peso actual = el último.
- Calculadora (`features/nutrition/domain/nutrition_calculator.dart`): Mifflin-St Jeor ×
  actividad (base por día a día + 0,05 por día de entreno). Objetivo: definición −20 %,
  recomposición −10 %, volumen +10 %. Proteína 2,2/2,0/1,8/1,6 g/kg (peso ajustado si
  IMC > 25). Grasa 25 % (mín. 0,6 g/kg). Mínimo 1500/1200 kcal. Menores: sin déficit.

## Modelo de datos (rutinas, v3)
- `routines` (name, is_active: solo una activa; las viejas se conservan) → `routine_days`
  (day_index, name) → `routine_day_exercises` (exercise_id, order_index, sets, reps_min,
  reps_max, rest_seconds).
- `workouts.routine_day_id` (nullable): de qué día de rutina salió el entrenamiento.
- `workout_exercises.target_sets/target_reps_min/target_reps_max` (nullable): objetivo.
- Generador (`features/routines/domain/routine_generator.dart`), por reglas:
  1–3 días cuerpo completo A/B/C; 4 torso/pierna; 5 torso/pierna + empuje/tirón/pierna;
  6 empuje/tirón/pierna ×2. Principiantes máx. 4 días. **En casa siempre cuerpo completo**.
  Días = patrones de movimiento → ejercicio de gym o de casa (por clave del seed).
  Reps compuestos: volumen/definición 6–10, recomposición/mantenimiento 8–12, casa 10–20.
  Definición agrega un ejercicio final de acondicionamiento.
- Siguiente día = el que sigue al último entrenado de la rutina (`nextDayIndex`).

## Modelo de datos (comida, v4)
- El **catálogo venezolano vive en código** (`features/food/data/food_catalog.dart`), no
  en la BD: corregir un valor solo requiere actualizar la app. Id estable
  `stableId('food/<clave>')`; no cambiar las claves. Valores **por porción típica**
  («1 arepa mediana», 100 g), aproximados. Una prueba exige kcal ≈ 4P + 4C + 9G (±15 %).
- `custom_foods`: comidas del usuario, por porción (serving_name, serving_grams?, kcal,
  protein_g, carbs_g, fat_g).
- `food_log_entries`: diario (food_id sin FK, food_name, serving_name, servings > 0, meal,
  eaten_at, y los **totales copiados** kcal/protein_g/carbs_g/fat_g). Corregir un alimento
  no cambia días pasados; editar porciones escala la copia guardada.
- Un día del diario = día local (`watchDay`). Comida sugerida por la hora (`mealForTime`).

## Modelo de datos (cardio y ajustes, v5)
- `exercises.tracking` (`ExerciseTracking`): `weightReps` (por defecto), `time` (plancha,
  cuerda, bailoterapia, fútbol) o `cardio` (tiempo + distancia opcional: caminadora,
  trotar, bicicleta, elíptica…). Ejercicio propio de grupo «Cardio» → `cardio`.
- `exercise_sets.duration_seconds?` y `distance_km?` (series de tiempo/cardio, reps = 0).
  `updateSet` recibe `Value<…>` para estos: `Value(null)` borra, ausente conserva.
- `app_settings` (key → value, sin borrado lógico): preferencias del teléfono.
  `weight_unit` = `kg` | `lb` (`SettingsRepository`).
- Paso 4→5: agrega ejercicios nuevos con SQL a mano y columnas fijas
  (`seedExercisesV5`), así un cambio futuro de la tabla no rompe ese paso.

## Versión web (2026-12-20)
- Publicada en GitHub Pages: https://sampatricio27.github.io/sebas.pch/ (workflow
  `build.yml`, job `web`). Pages debe estar activado en Settings → Pages → Source:
  **GitHub Actions** (solo un dueño puede activarlo).
- Compilar: `tool/build_web.sh` (`BASE_HREF=/` para probar local con
  `cd build/web && python3 -m http.server`). Usa `--no-web-resources-cdn`: CanvasKit va
  con la app y no se descarga de Google (funciona sin internet).
- BD en el navegador: `web/sqlite3.wasm` + `web/drift_worker.js` (Drift elige OPFS o
  IndexedDB). **Deben coincidir con las versiones de `pubspec.lock`**: al actualizar
  `sqlite3` o `drift`, bajar de nuevo de las releases de GitHub
  (`simolus3/sqlite3.dart` tag `sqlite3-X`, `simolus3/drift` tag `drift-X`).
- Sin internet: service worker propio `web/offline_worker.js` (registrado en
  `index.html`; el de Flutter está obsoleto y se borra). Caché por versión (commit) y
  CanvasKit aparte por versión del motor. Una versión nueva se instala en segundo plano
  y se ve la **siguiente** vez que se abre. En desarrollo (`flutter run -d chrome`) no
  guarda nada en caché.
- Primera visita ≈ 4 MB comprimidos; después solo lo que cambia (~1 MB por versión).
- Los datos viven en ESE navegador: borrar datos del sitio = perderlos (hasta Supabase).

## Generación de código
- Tras cambiar tablas: `dart run build_runner build`.
- Los archivos `*.g.dart` **se suben al repo**, para que el proyecto compile al clonarlo.

## Entorno (sesiones en la nube)
- Si `flutter` no está instalado: descargar el tarball estable de
  `storage.googleapis.com/flutter_infra_release/releases/stable/linux/` en `/opt/flutter`.
- Comandos útiles: `flutter analyze`, `flutter test`.

## Registro de decisiones
| Fecha      | Decisión                                         | Estado     |
|------------|--------------------------------------------------|------------|
| 2026-12-14 | Proyecto creado con Flutter 3.50.3 (solo Android) | Hecho      |
| 2026-12-14 | Drift + Riverpod, estructura por funcionalidad    | Aprobado   |
| 2026-12-14 | Modelo de datos de la función 1                   | Aprobado   |
| 2026-12-14 | Tablas Drift + ejercicios precargados + pruebas   | Hecho      |
| 2026-12-14 | Fechas guardadas como texto ISO-8601 (UTC)        | Hecho      |
| 2026-12-14 | WorkoutRepository + pruebas                       | Hecho      |
| 2026-12-14 | Hoja de ruta: fase 1 offline, IA fase 2, competencias fase 3 | Aprobado |
| 2026-12-14 | Paso 4a: textos es, tema, inicio, entrenamiento en curso | Hecho |
| 2026-12-14 | Paso 4b: selector de ejercicios, series (agregar/editar/borrar) | Hecho |
| 2026-12-14 | Paso 5: navegación, historial, calendario, racha semanal, detalle | Hecho |
| 2026-12-14 | Paso 6: migración v2, perfil, calculadora, cuestionario, Nutrición | Hecho |
| 2026-12-14 | Paso 7: migración v3, generador de rutinas, pestaña Rutina, «Hoy te toca» | Hecho |
| 2026-12-14 | Paso 8: migración v4, catálogo venezolano en código, diario de comida | Hecho |
| 2026-12-14 | Paso 9: gráficas de progreso (peso corporal, mejor serie por ejercicio) | Hecho |
| 2026-12-20 | Pedidos de los dueños: rutinas guardadas, kg/lb, cardio, análisis | Aprobado |
| 2026-12-20 | Paso 10: migración v5 (cardio, ajustes) + alternar kg/lb | Hecho |
| 2026-12-20 | Paso 11: series de cardio y por tiempo, progreso de cardio | Hecho |
| 2026-12-20 | Paso 12: repetir entrenamiento, guardarlo como rutina, «Mis rutinas» | Hecho |
| 2026-12-20 | Paso 13: análisis «Cómo te fue» por reglas al terminar | Hecho |
| 2026-12-20 | Versión web en GitHub Pages, funciona sin internet | Hecho |
| 2026-12-21 | Paleta y mascota Biggie (guía de los dueños), ícono y carga | Hecho |
