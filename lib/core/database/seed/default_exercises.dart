import 'package:drift/drift.dart';

import '../../utils/id_generator.dart';
import '../app_database.dart';
import '../enums.dart';

/// Exercises inserted the first time the app is installed.
/// The key (first value) is the stable identifier: never change it,
/// because the id is derived from it. Names can be edited freely.
const _defaults = <(String, String, MuscleGroup, Equipment)>[
  // Pecho
  ('bench_press', 'Press de banca', MuscleGroup.chest, Equipment.barbell),
  (
    'incline_bench_press',
    'Press inclinado con barra',
    MuscleGroup.chest,
    Equipment.barbell,
  ),
  (
    'dumbbell_press',
    'Press con mancuernas',
    MuscleGroup.chest,
    Equipment.dumbbell,
  ),
  (
    'dumbbell_fly',
    'Aperturas con mancuernas',
    MuscleGroup.chest,
    Equipment.dumbbell,
  ),
  ('cable_crossover', 'Cruce de poleas', MuscleGroup.chest, Equipment.cable),
  ('push_up', 'Flexiones de pecho', MuscleGroup.chest, Equipment.bodyweight),
  ('dips', 'Fondos en paralelas', MuscleGroup.chest, Equipment.bodyweight),
  // Espalda
  ('deadlift', 'Peso muerto', MuscleGroup.back, Equipment.barbell),
  ('barbell_row', 'Remo con barra', MuscleGroup.back, Equipment.barbell),
  ('dumbbell_row', 'Remo con mancuerna', MuscleGroup.back, Equipment.dumbbell),
  ('lat_pulldown', 'Jalón al pecho', MuscleGroup.back, Equipment.cable),
  (
    'seated_cable_row',
    'Remo sentado en polea',
    MuscleGroup.back,
    Equipment.cable,
  ),
  ('pull_up', 'Dominadas', MuscleGroup.back, Equipment.bodyweight),
  ('superman', 'Superman', MuscleGroup.back, Equipment.bodyweight),
  // Hombros
  ('overhead_press', 'Press militar', MuscleGroup.shoulders, Equipment.barbell),
  (
    'dumbbell_shoulder_press',
    'Press de hombros con mancuernas',
    MuscleGroup.shoulders,
    Equipment.dumbbell,
  ),
  (
    'lateral_raise',
    'Elevaciones laterales',
    MuscleGroup.shoulders,
    Equipment.dumbbell,
  ),
  (
    'front_raise',
    'Elevaciones frontales',
    MuscleGroup.shoulders,
    Equipment.dumbbell,
  ),
  ('face_pull', 'Face pull', MuscleGroup.shoulders, Equipment.cable),
  (
    'pike_push_up',
    'Flexiones pica',
    MuscleGroup.shoulders,
    Equipment.bodyweight,
  ),
  // Brazos
  ('barbell_curl', 'Curl con barra', MuscleGroup.biceps, Equipment.barbell),
  (
    'dumbbell_curl',
    'Curl con mancuernas',
    MuscleGroup.biceps,
    Equipment.dumbbell,
  ),
  ('hammer_curl', 'Curl martillo', MuscleGroup.biceps, Equipment.dumbbell),
  (
    'triceps_pushdown',
    'Extensión de tríceps en polea',
    MuscleGroup.triceps,
    Equipment.cable,
  ),
  ('skull_crusher', 'Press francés', MuscleGroup.triceps, Equipment.barbell),
  ('bench_dips', 'Fondos en banco', MuscleGroup.triceps, Equipment.bodyweight),
  // Piernas
  ('squat', 'Sentadilla con barra', MuscleGroup.quadriceps, Equipment.barbell),
  (
    'bodyweight_squat',
    'Sentadilla libre',
    MuscleGroup.quadriceps,
    Equipment.bodyweight,
  ),
  ('leg_press', 'Prensa de piernas', MuscleGroup.quadriceps, Equipment.machine),
  (
    'leg_extension',
    'Extensión de cuádriceps',
    MuscleGroup.quadriceps,
    Equipment.machine,
  ),
  ('lunge', 'Zancadas', MuscleGroup.quadriceps, Equipment.bodyweight),
  (
    'bulgarian_split_squat',
    'Sentadilla búlgara',
    MuscleGroup.quadriceps,
    Equipment.dumbbell,
  ),
  (
    'romanian_deadlift',
    'Peso muerto rumano',
    MuscleGroup.hamstrings,
    Equipment.barbell,
  ),
  ('leg_curl', 'Curl femoral', MuscleGroup.hamstrings, Equipment.machine),
  ('hip_thrust', 'Hip thrust', MuscleGroup.glutes, Equipment.barbell),
  (
    'glute_bridge',
    'Puente de glúteos',
    MuscleGroup.glutes,
    Equipment.bodyweight,
  ),
  (
    'calf_raise',
    'Elevación de talones',
    MuscleGroup.calves,
    Equipment.bodyweight,
  ),
  // Abdomen
  ('plank', 'Plancha', MuscleGroup.abs, Equipment.bodyweight),
  ('crunch', 'Abdominales (crunch)', MuscleGroup.abs, Equipment.bodyweight),
  ('leg_raise', 'Elevación de piernas', MuscleGroup.abs, Equipment.bodyweight),
  ('russian_twist', 'Giros rusos', MuscleGroup.abs, Equipment.bodyweight),
  // Cuerpo completo / cardio
  ('burpee', 'Burpees', MuscleGroup.fullBody, Equipment.bodyweight),
  (
    'kettlebell_swing',
    'Swing con kettlebell',
    MuscleGroup.fullBody,
    Equipment.kettlebell,
  ),
  (
    'jumping_jacks',
    'Saltos de tijera',
    MuscleGroup.cardio,
    Equipment.bodyweight,
  ),
  (
    'mountain_climbers',
    'Escaladores',
    MuscleGroup.cardio,
    Equipment.bodyweight,
  ),
  ('jump_rope', 'Saltar la cuerda', MuscleGroup.cardio, Equipment.other),
];

/// Keys of all seeded exercises (used by the routine generator and tests).
final Set<String> defaultExerciseKeys = {
  for (final (key, _, _, _) in _defaults) key,
};

/// Equipment of each seeded exercise, by key.
final Map<String, Equipment> defaultExerciseEquipment = {
  for (final (key, _, _, equipment) in _defaults) key: equipment,
};

/// Spanish name of each seeded exercise, by id.
final Map<String, String> defaultExerciseNamesById = {
  for (final (key, name, _, _) in _defaults) defaultExerciseId(key): name,
};

/// Ids are stable across devices so syncing never duplicates the catalog.
String defaultExerciseId(String key) => stableId('exercise/$key');

Future<void> seedDefaultExercises(AppDatabase db) async {
  await db.batch((batch) {
    batch.insertAll(db.exercises, [
      for (final (key, name, muscle, equipment) in _defaults)
        ExercisesCompanion.insert(
          id: Value(defaultExerciseId(key)),
          name: name,
          muscleGroup: muscle,
          equipment: equipment,
        ),
    ], mode: InsertMode.insertOrIgnore);
  });
}
