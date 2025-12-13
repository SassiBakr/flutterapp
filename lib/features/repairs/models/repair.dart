class Repair {
  final String id;
  final String title;
  final String status;
  final String? type;
  final String? technicianId;

  const Repair({
    required this.id,
    required this.title,
    required this.status,
    this.type,
    this.technicianId,
  });

  factory Repair.fromJson(Map<String, dynamic> json) => Repair(
        id: json['id'] as String,
        title: json['title'] as String,
        status: json['status'] as String,
        type: json['type'] as String?,
        technicianId: json['technicianId'] as String?,
      );
}

