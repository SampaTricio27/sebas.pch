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
- Flutter, solo Android por ahora (`flutter create --platforms android`, org `com.gymapp`).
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

## Forma de trabajo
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
- Al cambiar el esquema: subir `schemaVersion` y añadir el paso en `migration`.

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
└── features/<funcionalidad>/{data,presentation}
```
- `data/` (repositorio) es lo único que toca la BD; las pantallas no usan Drift directamente.

## Reglas de los repositorios
- Toda escritura actualiza `updatedAt`. Nunca se borra de verdad: se pone `deletedAt`,
  y toda lectura filtra `deletedAt IS NULL`. Al borrar un padre, se marcan también los hijos.
- Escrituras de varias filas van en `transaction()` (un apagón no deja datos a medias).
- El reloj se inyecta (`clock`) para poder probar las fechas.
- Lecturas para pantallas: `Stream` con `watch()` (la UI se redibuja sola).
- `WorkoutRepository` (`features/workouts/data/`): solo un entrenamiento en curso a la vez
  (`startWorkout` reanuda el existente); las series se renumeran 1..n al borrar una.

## Modelo de datos (función 1)
- `exercises`: catálogo (name, muscle_group, equipment, is_custom). 46 precargados.
- `workouts`: sesión (name?, started_at, ended_at? → null = en curso, notes?).
- `workout_exercises`: ejercicio dentro de una sesión (workout_id, exercise_id, order_index, notes?).
- `exercise_sets`: serie (workout_exercise_id, set_number ≥1, reps ≥0, weight_kg ≥0, is_warmup).
- Claves foráneas activas (`PRAGMA foreign_keys = ON`). Borrar un workout borra en
  cascada; no se puede borrar un ejercicio que esté en uso (restrict).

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
