class SyncResultEntity {
  final bool isComplete;

  final List<String> conflicts;

  final List<String> rejected;

  const SyncResultEntity({
    required this.isComplete,
    required this.conflicts,
    required this.rejected,
  });
}
