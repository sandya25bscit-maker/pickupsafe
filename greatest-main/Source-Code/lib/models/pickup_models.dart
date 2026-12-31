/// User roles supported by PickupSafe.
enum UserRole {
  parent('Parent'),
  driver('Driver'),
  teacher('Class Teacher'),
  admin('School Admin');

  const UserRole(this.label);
  final String label;
}

/// Pickup / drop lifecycle status for a student.
enum PickupStatus {
  waiting('Waiting'),
  otpReady('OTP Ready'),
  boarded('On Bus'),
  released('Released'),
  droppedOff('Dropped Off');

  const PickupStatus(this.label);
  final String label;
}

/// Student record tracked across parents, drivers, teachers, and admins.
class StudentRecord {
  final String id;
  final String name;
  final String grade;
  final String parentName;
  final String parentPhone;
  final String busRoute;
  final String stopName;
  final String otpCode;
  final PickupStatus status;
  final String updatedAt;
  final String note;

  const StudentRecord({
    required this.id,
    required this.name,
    required this.grade,
    required this.parentName,
    required this.parentPhone,
    required this.busRoute,
    required this.stopName,
    required this.otpCode,
    required this.status,
    required this.updatedAt,
    this.note = '',
  });

  StudentRecord copyWith({
    String? otpCode,
    PickupStatus? status,
    String? updatedAt,
    String? note,
  }) {
    return StudentRecord(
      id: id,
      name: name,
      grade: grade,
      parentName: parentName,
      parentPhone: parentPhone,
      busRoute: busRoute,
      stopName: stopName,
      otpCode: otpCode ?? this.otpCode,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      note: note ?? this.note,
    );
  }
}

/// Audit log entry for secure handovers and administrative actions.
class ActivityLog {
  final String id;
  final String message;
  final String role;
  final String timestamp;

  const ActivityLog({
    required this.id,
    required this.message,
    required this.role,
    required this.timestamp,
  });
}
