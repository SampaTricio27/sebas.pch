import '../../l10n/app_localizations.dart';
import '../database/enums.dart';

/// Spanish names for the enums stored in the database.
/// The database keeps the English value; the UI always shows these labels.
extension MuscleGroupLabel on MuscleGroup {
  String label(AppLocalizations l10n) => switch (this) {
    MuscleGroup.chest => l10n.muscleChest,
    MuscleGroup.back => l10n.muscleBack,
    MuscleGroup.shoulders => l10n.muscleShoulders,
    MuscleGroup.biceps => l10n.muscleBiceps,
    MuscleGroup.triceps => l10n.muscleTriceps,
    MuscleGroup.forearms => l10n.muscleForearms,
    MuscleGroup.quadriceps => l10n.muscleQuadriceps,
    MuscleGroup.hamstrings => l10n.muscleHamstrings,
    MuscleGroup.glutes => l10n.muscleGlutes,
    MuscleGroup.calves => l10n.muscleCalves,
    MuscleGroup.abs => l10n.muscleAbs,
    MuscleGroup.fullBody => l10n.muscleFullBody,
    MuscleGroup.cardio => l10n.muscleCardio,
  };
}

extension EquipmentLabel on Equipment {
  String label(AppLocalizations l10n) => switch (this) {
    Equipment.barbell => l10n.equipmentBarbell,
    Equipment.dumbbell => l10n.equipmentDumbbell,
    Equipment.machine => l10n.equipmentMachine,
    Equipment.cable => l10n.equipmentCable,
    Equipment.kettlebell => l10n.equipmentKettlebell,
    Equipment.band => l10n.equipmentBand,
    Equipment.bodyweight => l10n.equipmentBodyweight,
    Equipment.other => l10n.equipmentOther,
  };
}
