class HealthRecord {
  const HealthRecord({
    required this.id,
    required this.animalId,
    required this.recordType,
    required this.title,
    required this.recordedAt,
  });

  final String id;
  final String animalId;
  final String recordType;
  final String title;
  final DateTime recordedAt;
}
