enum Priority { rendah, sedang, tinggi }

enum TaskStatus { belumSelesai, selesai }

class Task {
  final String id;
  String judul;
  String deskripsi;
  DateTime deadline;
  Priority prioritas;
  TaskStatus status;

  Task({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.deadline,
    required this.prioritas,
    this.status = TaskStatus.belumSelesai,
  });

  bool get isSelesai => status == TaskStatus.selesai;

  bool get isOverdue => deadline.isBefore(DateTime.now()) && !isSelesai;

  bool get isDueSoon {
    final remaining = deadline.difference(DateTime.now());
    return remaining > Duration.zero && remaining <= const Duration(days: 3) && !isSelesai;
  }

  Duration get timeRemaining => deadline.difference(DateTime.now());

  String get dueSoonLabel {
    final remaining = timeRemaining;
    if (remaining.isNegative) return 'Terlambat';
    if (remaining.inHours < 24) return '${remaining.inHours} jam lagi';
    if (remaining.inDays == 1) return '1 hari lagi';
    return '${remaining.inDays} hari lagi';
  }

  String get prioritasLabel {
    switch (prioritas) {
      case Priority.rendah:
        return 'Rendah';
      case Priority.sedang:
        return 'Sedang';
      case Priority.tinggi:
        return 'Tinggi';
    }
  }

  String get statusLabel {
    switch (status) {
      case TaskStatus.belumSelesai:
        return 'Belum Selesai';
      case TaskStatus.selesai:
        return 'Selesai';
    }
  }

  void toggleStatus() {
    status =
        status == TaskStatus.belumSelesai
            ? TaskStatus.selesai
            : TaskStatus.belumSelesai;
  }

  Task copyWith({
    String? judul,
    String? deskripsi,
    DateTime? deadline,
    Priority? prioritas,
    TaskStatus? status,
  }) {
    return Task(
      id: id,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      deadline: deadline ?? this.deadline,
      prioritas: prioritas ?? this.prioritas,
      status: status ?? this.status,
    );
  }
}