class Reminder {
  const Reminder({
    required this.id,
    required this.animalId,
    required this.title,
    required this.dueAt,
  });

  final String id;
  final String animalId;
  final String title;
  final DateTime dueAt;
}
