import 'package:flutter/foundation.dart';
import '../repositories/app_repository.dart';

enum TaskPriority { low, medium, high }

class SubjectItem {
  SubjectItem({
    required this.code,
    required this.name,
    required this.instructor,
  });

  final String code;
  final String name;
  final String instructor;
}

class SchoolTask {
  SchoolTask({
    required this.id,
    required this.subjectCode,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.dueTime,
    required this.dueLabel,
    required this.priority,
    this.isDone = false,
    this.reminderEnabled = true,
  });

  final String id;
  String subjectCode;
  String title;
  String description;
  DateTime dueDate;
  String dueTime;
  String dueLabel;
  TaskPriority priority;
  bool isDone;
  bool reminderEnabled;
}

class AppState extends ChangeNotifier {
  AppState({AppDataRepository? repository})
      : _repository = repository ?? FirebaseAppRepository();

  final AppDataRepository _repository;

  String? uid;
  String firstName = 'Maya';
  String lastName = 'Lin';
  String email = 'maya.lin@gmail.com';
  String majorAndYear = 'Student Account';
  String termLabel = "Fall '26";

  bool deadlineAlerts = true;
  bool morningDigest = true;

  String selectedFilter = 'ALL';
  int streakDays = 0;

  List<SubjectItem> subjects = [];
  List<SchoolTask> tasks = [];

  bool get isAuthenticated => uid != null;

  void _applySession(UserSessionData session) {
    uid = session.uid;
    firstName = session.firstName;
    lastName = session.lastName;
    email = session.email;
    majorAndYear = session.majorAndYear;
    termLabel = session.termLabel;
    deadlineAlerts = session.deadlineAlerts;
    morningDigest = session.morningDigest;
    streakDays = session.streakDays;
    selectedFilter = 'ALL';
    subjects = List<SubjectItem>.from(session.subjects);
    tasks = List<SchoolTask>.from(session.tasks);
    notifyListeners();
  }

  Future<bool> restoreSession() async {
    final session = await _repository.loadCurrentSession();
    if (session != null) {
      _applySession(session);
      return true;
    }
    return false;
  }

  Future<void> signIn({
    required String mail,
    required String password,
  }) async {
    final session = await _repository.signIn(
      email: mail,
      password: password,
    );
    _applySession(session);
  }

  Future<void> createAccount({
    required String first,
    required String last,
    required String mail,
    required String password,
  }) async {
    final session = await _repository.createAccount(
      firstName: first,
      lastName: last,
      email: mail,
      password: password,
    );
    _applySession(session);
  }

  Future<void> sendPasswordReset(String mail) async {
    await _repository.sendPasswordReset(mail);
  }

  Future<void> signOut() async {
    await _repository.signOut();
    uid = null;
    subjects = [];
    tasks = [];
    selectedFilter = 'ALL';
    notifyListeners();
  }

  int get completedCount => tasks.where((t) => t.isDone).length;
  int get pendingCount => tasks.where((t) => !t.isDone).length;
  int get totalCount => tasks.length;
  int get totalCompletedMetric => completedCount;
  double get progressRatio => totalCount == 0 ? 0 : completedCount / totalCount;
  int get progressPercent => (progressRatio * 100).round();

  int activeTasksForSubject(String code) =>
      tasks.where((t) => t.subjectCode == code && !t.isDone).length;

  List<SchoolTask> get filteredTasks {
    if (selectedFilter == 'ALL') return tasks;
    return tasks.where((t) => t.subjectCode == selectedFilter).toList();
  }

  void setFilter(String code) {
    selectedFilter = code;
    notifyListeners();
  }

  Future<void> toggleTaskDone(String id) async {
    final idx = tasks.indexWhere((t) => t.id == id);
    if (idx != -1) {
      final nextDone = !tasks[idx].isDone;
      tasks[idx].isDone = nextDone;
      notifyListeners();
      if (uid != null) {
        await _repository.updateTaskDone(
          uid: uid!,
          taskId: id,
          isDone: nextDone,
        );
      }
    }
  }

  Future<void> saveTask(SchoolTask task, {bool isNew = false}) async {
    if (isNew) {
      tasks.insert(0, task);
    } else {
      final idx = tasks.indexWhere((t) => t.id == task.id);
      if (idx != -1) {
        tasks[idx] = task;
      }
    }
    notifyListeners();
    if (uid != null) {
      await _repository.saveTask(uid: uid!, task: task);
    }
  }

  Future<void> deleteTask(String id) async {
    tasks.removeWhere((t) => t.id == id);
    notifyListeners();
    if (uid != null) {
      await _repository.deleteTask(uid: uid!, taskId: id);
    }
  }

  Future<void> addSubject(SubjectItem subject) async {
    final exists = subjects.any((s) => s.code == subject.code);
    if (!exists) {
      subjects.add(subject);
      notifyListeners();
    }
    if (uid != null) {
      await _repository.saveSubject(uid: uid!, subject: subject);
    }
  }

  Future<void> updateSubject({
    required String originalCode,
    required SubjectItem updated,
  }) async {
    final idx = subjects.indexWhere((s) => s.code == originalCode);
    if (idx != -1) {
      subjects[idx] = updated;
    }
    if (originalCode != updated.code) {
      for (final task in tasks) {
        if (task.subjectCode == originalCode) {
          task.subjectCode = updated.code;
          if (uid != null) {
            await _repository.saveTask(uid: uid!, task: task);
          }
        }
      }
      if (selectedFilter == originalCode) {
        selectedFilter = updated.code;
      }
    }
    notifyListeners();
    if (uid != null) {
      if (originalCode != updated.code) {
        await _repository.deleteSubject(uid: uid!, subjectCode: originalCode);
      }
      await _repository.saveSubject(uid: uid!, subject: updated);
    }
  }

  Future<void> deleteSubject(String code) async {
    subjects.removeWhere((s) => s.code == code);
    if (selectedFilter == code) {
      selectedFilter = 'ALL';
    }
    notifyListeners();
    if (uid != null) {
      await _repository.deleteSubject(uid: uid!, subjectCode: code);
    }
  }

  Future<void> toggleDeadlineAlerts() async {
    deadlineAlerts = !deadlineAlerts;
    notifyListeners();
    if (uid != null) {
      await _repository.saveProfile(
        uid: uid!,
        firstName: firstName,
        lastName: lastName,
        email: email,
        majorAndYear: majorAndYear,
        deadlineAlerts: deadlineAlerts,
        morningDigest: morningDigest,
      );
    }
  }

  Future<void> toggleMorningDigest() async {
    morningDigest = !morningDigest;
    notifyListeners();
    if (uid != null) {
      await _repository.saveProfile(
        uid: uid!,
        firstName: firstName,
        lastName: lastName,
        email: email,
        majorAndYear: majorAndYear,
        deadlineAlerts: deadlineAlerts,
        morningDigest: morningDigest,
      );
    }
  }

  Future<void> updateProfile({
    required String first,
    required String last,
    required String mail,
    required String major,
  }) async {
    firstName = first;
    lastName = last;
    email = mail;
    majorAndYear = major;
    notifyListeners();
    if (uid != null) {
      await _repository.saveProfile(
        uid: uid!,
        firstName: firstName,
        lastName: lastName,
        email: email,
        majorAndYear: majorAndYear,
        deadlineAlerts: deadlineAlerts,
        morningDigest: morningDigest,
      );
    }
  }
}
