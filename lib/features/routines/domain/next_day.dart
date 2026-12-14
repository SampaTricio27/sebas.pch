/// Which routine day comes next: the one after the last day trained,
/// going back to the first after the last. With no history, the first.
int nextDayIndex(List<String> dayIds, String? lastTrainedDayId) {
  if (dayIds.isEmpty) return 0;
  final last = lastTrainedDayId == null ? -1 : dayIds.indexOf(lastTrainedDayId);
  return (last + 1) % dayIds.length;
}
