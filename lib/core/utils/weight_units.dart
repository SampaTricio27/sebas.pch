import '../database/enums.dart';

/// Exact definition of the international pound.
const kgPerLb = 0.45359237;

/// The database stores kg; these helpers convert only for the screen.
extension WeightUnitConversion on WeightUnit {
  /// kg → number shown in this unit.
  double fromKg(double kg) => this == WeightUnit.kg ? kg : kg / kgPerLb;

  /// Number typed in this unit → kg to store.
  double toKg(double value) => this == WeightUnit.kg ? value : value * kgPerLb;

  /// Step of the − / + buttons: plates usually go 2,5 kg or 5 lb at a time.
  double get step => this == WeightUnit.kg ? 2.5 : 5;

  WeightUnit get other => this == WeightUnit.kg ? WeightUnit.lb : WeightUnit.kg;
}
