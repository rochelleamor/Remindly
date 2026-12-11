import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';

class UserSessionData {
  UserSessionData({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.majorAndYear,
    required this.termLabel,
    required this.deadlineAlerts,
    required this.morningDigest,
    required this.streakDays,
    required this.subjects,
    required this.tasks,
  });

  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String majorAndYear;
  final String termLabel;
  final bool deadlineAlerts;
  final bool morningDigest;
  final int streakDays;
  final List<SubjectItem> subjects;
  final List<SchoolTask> tasks;
}

/// Abstraction for backend persistence (Firebase Auth & Cloud Firestore, or local test double).
abstract class AppDataRepository {
  String? get currentUserId;

  Future<UserSessionData?> loadCurrentSession();

  Future<UserSessionData> signIn({
    required String email,
    required String password,
  });

  Future<UserSessionData> createAccount({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();

  Future<void> saveProfile({
    required String uid,
    required String firstName,
    required String lastName,
    required String email,
    required String majorAndYear,
    required bool deadlineAlerts,
    required bool morningDigest,
  });

  Future<void> saveSubject({
    required String uid,
    required SubjectItem subject,
  });

  Future<void> deleteSubject({
    required String uid,
    required String subjectCode,
  });

  Future<void> saveTask({
    required String uid,
    required SchoolTask task,
  });

  Future<void> deleteTask({
    required String uid,
    required String taskId,
  });

  Future<void> updateTaskDone({
    required String uid,
    required String taskId,
    required bool isDone,
  });
}

/// Production Firebase Auth + Cloud Firestore repository.
class FirebaseAppRepository implements AppDataRepository {
  FirebaseAppRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _subjectsCol(String uid) =>
      _userDoc(uid).collection('subjects');

  CollectionReference<Map<String, dynamic>> _tasksCol(String uid) =>
      _userDoc(uid).collection('tasks');

  @override
  String? get currentUserId => _auth.currentUser?.uid;

  @override
  Future<UserSessionData?> loadCurrentSession() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _fetchUserData(user);
  }

  @override
  Future<UserSessionData> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    return _fetchUserData(user);
  }

  @override
  Future<UserSessionData> createAccount({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    final cleanFirst = firstName.trim().isNotEmpty ? firstName.trim() : 'Student';
    final cleanLast = lastName.trim();
    final fullName = '$cleanFirst $cleanLast'.trim();
    if (fullName.isNotEmpty) {
      await user.updateDisplayName(fullName);
    }

    await _userDoc(user.uid).set({
      'firstName': cleanFirst,
      'lastName': cleanLast,
      'email': email.trim(),
      'majorAndYear': 'Student Account',
      'termLabel': "Fall '26",
      'deadlineAlerts': true,
      'morningDigest': true,
      'streakDays': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return UserSessionData(
      uid: user.uid,
      firstName: cleanFirst,
      lastName: cleanLast,
      email: email.trim(),
      majorAndYear: 'Student Account',
      termLabel: "Fall '26",
      deadlineAlerts: true,
      morningDigest: true,
      streakDays: 0,
      subjects: [],
      tasks: [],
    );
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  Future<void> saveProfile({
    required String uid,
    required String firstName,
    required String lastName,
    required String email,
    required String majorAndYear,
    required bool deadlineAlerts,
    required bool morningDigest,
  }) async {
    await _userDoc(uid).set(
      {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'majorAndYear': majorAndYear,
        'deadlineAlerts': deadlineAlerts,
        'morningDigest': morningDigest,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> saveSubject({
    required String uid,
    required SubjectItem subject,
  }) async {
    await _subjectsCol(uid).doc(subject.code).set(
      {
        'code': subject.code,
        'name': subject.name,
        'instructor': subject.instructor,
        'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> deleteSubject({
    required String uid,
    required String subjectCode,
  }) async {
    await _subjectsCol(uid).doc(subjectCode).delete();
  }

  @override
  Future<void> saveTask({
    required String uid,
    required SchoolTask task,
  }) async {
    await _tasksCol(uid).doc(task.id).set(
      {
        'id': task.id,
        'subjectCode': task.subjectCode,
        'title': task.title,
        'description': task.description,
        'dueDate': Timestamp.fromDate(task.dueDate),
        'dueTime': task.dueTime,
        'dueLabel': task.dueLabel,
        'priority': task.priority.name,
        'isDone': task.isDone,
        'reminderEnabled': task.reminderEnabled,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> deleteTask({
    required String uid,
    required String taskId,
  }) async {
    await _tasksCol(uid).doc(taskId).delete();
  }

  @override
  Future<void> updateTaskDone({
    required String uid,
    required String taskId,
    required bool isDone,
  }) async {
    await _tasksCol(uid).doc(taskId).update({
      'isDone': isDone,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<UserSessionData> _fetchUserData(User user) async {
    final userSnap = await _userDoc(user.uid).get();
    final data = userSnap.data() ?? {};

    final subjectsSnap = await _subjectsCol(user.uid).get();
    final subjects = subjectsSnap.docs.map((doc) {
      final d = doc.data();
      return SubjectItem(
        code: (d['code'] as String?) ?? doc.id,
        name: (d['name'] as String?) ?? '',
        instructor: (d['instructor'] as String?) ?? 'TBA',
      );
    }).toList();

    final tasksSnap = await _tasksCol(user.uid).get();
    final tasks = tasksSnap.docs.map((doc) {
      final d = doc.data();
      final ts = d['dueDate'];
      final dueDate = ts is Timestamp ? ts.toDate() : DateTime.now();
      final priorityName = (d['priority'] as String?) ?? 'medium';
      final priority = TaskPriority.values.firstWhere(
        (p) => p.name == priorityName,
        orElse: () => TaskPriority.medium,
      );
      return SchoolTask(
        id: (d['id'] as String?) ?? doc.id,
        subjectCode: (d['subjectCode'] as String?) ?? 'GENERAL',
        title: (d['title'] as String?) ?? '',
        description: (d['description'] as String?) ?? '',
        dueDate: dueDate,
        dueTime: (d['dueTime'] as String?) ?? '23:59',
        dueLabel: (d['dueLabel'] as String?) ?? '',
        priority: priority,
        isDone: (d['isDone'] as bool?) ?? false,
        reminderEnabled: (d['reminderEnabled'] as bool?) ?? true,
      );
    }).toList();

    return UserSessionData(
      uid: user.uid,
      firstName: (data['firstName'] as String?) ??
          (user.displayName?.split(' ').first ?? 'Student'),
      lastName: (data['lastName'] as String?) ?? '',
      email: (data['email'] as String?) ?? (user.email ?? ''),
      majorAndYear: (data['majorAndYear'] as String?) ?? 'Student Account',
      termLabel: (data['termLabel'] as String?) ?? "Fall '26",
      deadlineAlerts: (data['deadlineAlerts'] as bool?) ?? true,
      morningDigest: (data['morningDigest'] as bool?) ?? true,
      streakDays: (data['streakDays'] as int?) ?? 0,
      subjects: subjects,
      tasks: tasks,
    );
  }
}

/// Local in-memory repository used in widget tests without a Firebase backend.
class LocalTestRepository implements AppDataRepository {
  LocalTestRepository({this.seedOnSignIn = true});

  final bool seedOnSignIn;
  String? _uid;
  final Map<String, UserSessionData> _store = {};

  @override
  String? get currentUserId => _uid;

  @override
  Future<UserSessionData?> loadCurrentSession() async {
    return _uid != null ? _store[_uid] : null;
  }

  @override
  Future<UserSessionData> signIn({
    required String email,
    required String password,
  }) async {
    _uid = 'test-uid';
    if (!seedOnSignIn) {
      return _store[_uid!] ??= UserSessionData(
        uid: _uid!,
        firstName: 'Student',
        lastName: '',
        email: email,
        majorAndYear: 'Student Account',
        termLabel: "Fall '26",
        deadlineAlerts: true,
        morningDigest: true,
        streakDays: 0,
        subjects: [],
        tasks: [],
      );
    }
    return _store[_uid!] ??= UserSessionData(
      uid: _uid!,
      firstName: 'Maya',
      lastName: 'Lin',
      email: email.isNotEmpty ? email : 'maya.lin@gmail.com',
      majorAndYear: 'B.S. Computer Science · Junior',
      termLabel: "Fall '26",
      deadlineAlerts: true,
      morningDigest: true,
      streakDays: 6,
      subjects: [
        SubjectItem(
          code: 'ITP1232',
          name: 'Database Systems & Modeling',
          instructor: 'Prof. Marcus Rivera',
        ),
        SubjectItem(
          code: 'CS301',
          name: 'Data Structures & Algorithms',
          instructor: 'Dr. Elena Vance',
        ),
        SubjectItem(
          code: 'MATH204',
          name: 'Linear Algebra & Matrices',
          instructor: 'Dr. Samuel Okafor',
        ),
        SubjectItem(
          code: 'ENG108',
          name: 'Technical Writing & Research',
          instructor: 'Prof. Claire Sato',
        ),
      ],
      tasks: [
        SchoolTask(
          id: 't1',
          subjectCode: 'ITP1232',
          title: 'Database Normalization Lab 4',
          description:
              'Complete 3NF and BCNF normalization diagrams and submit SQL DDL.',
          dueDate: DateTime(2026, 12, 6),
          dueTime: '23:59',
          dueLabel: 'Today, 11:59 PM',
          priority: TaskPriority.high,
          isDone: false,
          reminderEnabled: true,
        ),
        SchoolTask(
          id: 't2',
          subjectCode: 'CS301',
          title: 'Binary Search Tree Problem Set',
          description:
              'Implement AVL rotations and height-balancing unit tests.',
          dueDate: DateTime(2026, 12, 7),
          dueTime: '17:00',
          dueLabel: 'Mon, Dec 7 · 5:00 PM',
          priority: TaskPriority.medium,
          isDone: false,
          reminderEnabled: true,
        ),
        SchoolTask(
          id: 't3',
          subjectCode: 'MATH204',
          title: 'Eigenvalues Midterm Review',
          description:
              'Solve practice problems 1-14 on characteristic polynomials.',
          dueDate: DateTime(2026, 12, 8),
          dueTime: '09:00',
          dueLabel: 'Tue, Dec 8 · 9:00 AM',
          priority: TaskPriority.high,
          isDone: false,
          reminderEnabled: true,
        ),
        SchoolTask(
          id: 't4',
          subjectCode: 'ENG108',
          title: 'Group Deliverable Outline',
          description:
              'Draft executive summary and section assignments for final report.',
          dueDate: DateTime(2026, 12, 6),
          dueTime: '15:00',
          dueLabel: 'Completed today',
          priority: TaskPriority.low,
          isDone: true,
          reminderEnabled: false,
        ),
      ],
    );
  }

  @override
  Future<UserSessionData> createAccount({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    _uid = 'new-uid';
    final session = UserSessionData(
      uid: _uid!,
      firstName: firstName.isNotEmpty ? firstName : 'Student',
      lastName: lastName,
      email: email,
      majorAndYear: 'Student Account',
      termLabel: "Fall '26",
      deadlineAlerts: true,
      morningDigest: true,
      streakDays: 0,
      subjects: [],
      tasks: [],
    );
    _store[_uid!] = session;
    return session;
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> signOut() async {
    _uid = null;
  }

  @override
  Future<void> saveProfile({
    required String uid,
    required String firstName,
    required String lastName,
    required String email,
    required String majorAndYear,
    required bool deadlineAlerts,
    required bool morningDigest,
  }) async {}

  @override
  Future<void> saveSubject({
    required String uid,
    required SubjectItem subject,
  }) async {}

  @override
  Future<void> deleteSubject({
    required String uid,
    required String subjectCode,
  }) async {}

  @override
  Future<void> saveTask({
    required String uid,
    required SchoolTask task,
  }) async {}

  @override
  Future<void> deleteTask({
    required String uid,
    required String taskId,
  }) async {}

  @override
  Future<void> updateTaskDone({
    required String uid,
    required String taskId,
    required bool isDone,
  }) async {}
}
