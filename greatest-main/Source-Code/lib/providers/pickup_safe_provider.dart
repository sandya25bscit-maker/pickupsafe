import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/pickup_models.dart';

/// Offline-first state manager for PickupSafe connecting parents, drivers,
/// class teachers, and school administrators.
class PickupSafeProvider extends ChangeNotifier {
  final Random _random = Random();
  UserRole _currentRole = UserRole.parent;

  final List<StudentRecord> _students = [
    const StudentRecord(
      id: 'STU-101',
      name: 'Aarav Sharma',
      grade: 'Grade 4 - A',
      parentName: 'Priya Sharma',
      parentPhone: '+91 98450 11223',
      busRoute: 'Route 1 • North Gate',
      stopName: 'Green Park Stop',
      otpCode: '4829',
      status: PickupStatus.otpReady,
      updatedAt: '03:10 PM',
      note: 'Parent authorized pickup at Gate 2',
    ),
    const StudentRecord(
      id: 'STU-102',
      name: 'Diya Nair',
      grade: 'Grade 4 - A',
      parentName: 'Rohan Nair',
      parentPhone: '+91 98450 44556',
      busRoute: 'Route 2 • East Avenue',
      stopName: 'Sunrise Apartments',
      otpCode: '7314',
      status: PickupStatus.waiting,
      updatedAt: '03:05 PM',
      note: 'Waiting for class dismissal',
    ),
    const StudentRecord(
      id: 'STU-103',
      name: 'Kabir Patel',
      grade: 'Grade 6 - B',
      parentName: 'Meera Patel',
      parentPhone: '+91 98450 77889',
      busRoute: 'Route 1 • North Gate',
      stopName: 'City Mall Junction',
      otpCode: '2950',
      status: PickupStatus.boarded,
      updatedAt: '03:18 PM',
      note: 'Boarded Bus #12 (Driver: Suresh)',
    ),
    const StudentRecord(
      id: 'STU-104',
      name: 'Ananya Verma',
      grade: 'Grade 2 - C',
      parentName: 'Vikram Verma',
      parentPhone: '+91 98450 33441',
      busRoute: 'Parent Pickup • Gate 1',
      stopName: 'School Main Gate',
      otpCode: '6192',
      status: PickupStatus.droppedOff,
      updatedAt: '03:22 PM',
      note: 'Handed over to verified parent',
    ),
  ];

  final List<ActivityLog> _logs = [
    const ActivityLog(
      id: 'LOG-1',
      message: 'Ananya Verma safely handed over to Vikram Verma.',
      role: 'Class Teacher',
      timestamp: '03:22 PM',
    ),
    const ActivityLog(
      id: 'LOG-2',
      message: 'Kabir Patel boarded Route 1 • North Gate (Bus #12).',
      role: 'Driver',
      timestamp: '03:18 PM',
    ),
    const ActivityLog(
      id: 'LOG-3',
      message: 'OTP generated for Aarav Sharma pickup at Gate 2.',
      role: 'Parent',
      timestamp: '03:10 PM',
    ),
  ];

  UserRole get currentRole => _currentRole;
  List<StudentRecord> get students => List.unmodifiable(_students);
  List<ActivityLog> get logs => List.unmodifiable(_logs);

  int countByStatus(PickupStatus status) =>
      _students.where((s) => s.status == status).length;

  void setRole(UserRole role) {
    if (_currentRole == role) return;
    _currentRole = role;
    notifyListeners();
  }

  String _nowTime() {
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final suffix = now.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }

  void _addLog(String message, String role) {
    _logs.insert(
      0,
      ActivityLog(
        id: 'LOG-${DateTime.now().microsecondsSinceEpoch}',
        message: message,
        role: role,
        timestamp: _nowTime(),
      ),
    );
  }

  void regenerateOtp(String studentId) {
    final index = _students.indexWhere((s) => s.id == studentId);
    if (index == -1) return;
    final newOtp = (1000 + _random.nextInt(9000)).toString();
    final student = _students[index];
    _students[index] = student.copyWith(
      otpCode: newOtp,
      status: PickupStatus.otpReady,
      updatedAt: _nowTime(),
      note: 'New secure OTP issued by parent',
    );
    _addLog('New OTP generated for ${student.name}.', 'Parent');
    notifyListeners();
  }

  void updateStatus(
    String studentId,
    PickupStatus status, {
    required String actorRole,
    String? note,
    String driverInfo = 'Driver: Suresh Kumar (Bus #12 • TN-37-PS-2048)',
    String gpsLocation = '11.0284, 76.9712',
  }) {
    final index = _students.indexWhere((s) => s.id == studentId);
    if (index == -1) return;
    final student = _students[index];
    final now = DateTime.now();
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final timeStr = _nowTime();

    final detailNote = switch (status) {
      PickupStatus.boarded =>
        'Picked up on $dateStr at $timeStr • ${student.stopName} ($gpsLocation) • $driverInfo. Parent & Class Teacher notified.',
      PickupStatus.droppedOff =>
        'Dropped safely on $dateStr at $timeStr • ${student.stopName} ($gpsLocation) • $driverInfo.',
      _ => note ?? 'Status updated to ${status.label}',
    };

    _students[index] = student.copyWith(
      status: status,
      updatedAt: '$dateStr $timeStr',
      note: detailNote,
    );

    if (status == PickupStatus.boarded) {
      _addLog(
        'AUTO-NOTIFY Parent (${student.parentName}) & Class Teacher: ${student.name} picked up at $timeStr • ${student.stopName} • $driverInfo',
        'System',
      );
    } else if (status == PickupStatus.droppedOff) {
      _addLog(
        'DROP CONFIRMED: ${student.name} dropped on $dateStr at $timeStr • $gpsLocation • $driverInfo',
        actorRole,
      );
    } else {
      _addLog('${student.name} marked as ${status.label}.', actorRole);
    }
    notifyListeners();
  }

  bool verifyOtpAndUpdate(
    String studentId,
    String enteredOtp,
    PickupStatus nextStatus, {
    required String actorRole,
  }) {
    final index = _students.indexWhere((s) => s.id == studentId);
    if (index == -1) return false;
    final student = _students[index];
    if (student.otpCode != enteredOtp.trim()) {
      return false;
    }
    _students[index] = student.copyWith(
      status: nextStatus,
      updatedAt: _nowTime(),
      note: 'OTP verified by $actorRole',
    );
    _addLog(
      'OTP verified for ${student.name} → ${nextStatus.label}.',
      actorRole,
    );
    notifyListeners();
    return true;
  }

  void addStudent({
    required String name,
    required String grade,
    required String parentName,
    required String parentPhone,
    required String busRoute,
    required String stopName,
  }) {
    final id = 'STU-${101 + _students.length}';
    final otp = (1000 + _random.nextInt(9000)).toString();
    _students.insert(
      0,
      StudentRecord(
        id: id,
        name: name.trim(),
        grade: grade.trim(),
        parentName: parentName.trim(),
        parentPhone: parentPhone.trim(),
        busRoute: busRoute.trim(),
        stopName: stopName.trim(),
        otpCode: otp,
        status: PickupStatus.waiting,
        updatedAt: _nowTime(),
        note: 'Added by School Admin',
      ),
    );
    _addLog('Registered student $name ($grade).', 'School Admin');
    notifyListeners();
  }
}
