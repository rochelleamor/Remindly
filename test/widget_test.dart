import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindly/main.dart';
import 'package:remindly/repositories/app_repository.dart';

void main() {
  testWidgets('ScholarPulse navigation and screens smoke test',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScholarPulseApp(repository: LocalTestRepository()),
    );

    // Splash screen appears with interactive loading bar
    expect(find.text('Remindly'), findsOneWidget);
    expect(find.text('Tap or drag bar to boost'), findsOneWidget);
    await tester.tap(find.text('Tap or drag bar to boost'));
    await tester.pumpAndSettle();

    // Login & Registration screen (Sign In shows email & password only)
    expect(find.text('Remindly'), findsOneWidget);
    expect(find.text('Stay ahead of every deadline'), findsOneWidget);
    expect(find.text('Sign In'), findsNWidgets(2));
    expect(find.text('First Name'), findsNothing);
    expect(find.text('Last Name'), findsNothing);

    // Switching to Create Student Account shows First Name & Last Name
    await tester.tap(find.text('Create Student Account').first);
    await tester.pumpAndSettle();
    expect(find.text('First Name'), findsOneWidget);
    expect(find.text('Last Name'), findsOneWidget);

    // Switch back to Sign In, enter credentials, and submit
    await tester.tap(find.text('Sign In').first);
    await tester.pumpAndSettle();
    expect(find.text('First Name'), findsNothing);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'maya.lin@gmail.com');
    await tester.enterText(fields.at(1), 'password123');
    await tester.tap(find.text('Sign In').last);
    await tester.pumpAndSettle();

    // Today & Upcoming Tasks dashboard
    expect(find.text('Hi, Maya'), findsOneWidget);
    expect(find.text("This Week's Schoolwork"), findsOneWidget);
    expect(find.text('Today & Upcoming'), findsOneWidget);
    expect(find.text('Database Normalization Lab 4'), findsOneWidget);

    // Navigate to Subjects tab
    await tester.tap(find.text('Subjects'));
    await tester.pumpAndSettle();
    expect(find.text('Fall Semester 2026'), findsOneWidget);
    expect(find.text('Database Systems & Modeling'), findsOneWidget);

    // Navigate to Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Student Account'), findsOneWidget);
    expect(find.text('Maya Lin'), findsOneWidget);
    expect(find.text('Reminder Preferences'), findsOneWidget);
  });

  testWidgets('Create Student Account starts with no existing records',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScholarPulseApp(repository: LocalTestRepository()),
    );

    // Splash screen appears with interactive loading bar
    expect(find.text('Remindly'), findsOneWidget);
    expect(find.text('Tap or drag bar to boost'), findsOneWidget);
    await tester.tap(find.text('Tap or drag bar to boost'));
    await tester.pumpAndSettle();

    // Switch to Create Student Account
    await tester.tap(find.text('Create Student Account').first);
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Alex');
    await tester.enterText(fields.at(1), 'Rivera');
    await tester.enterText(fields.at(2), 'alex@university.edu');
    await tester.enterText(fields.at(3), 'secret123');

    // Submit new account
    await tester.tap(find.text('Create Student Account').last);
    await tester.pumpAndSettle();

    // Dashboard has 0 tasks and empty state
    expect(find.text('Hi, Alex'), findsOneWidget);
    expect(find.text('0 completed · 0 pending'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('No schoolwork yet'), findsOneWidget);

    // Subjects tab has empty state
    await tester.tap(find.text('Subjects'));
    await tester.pumpAndSettle();
    expect(find.text('No subjects yet'), findsOneWidget);

    // Profile tab shows 0 metrics
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsNWidgets(2));
    expect(find.text('0d'), findsOneWidget);
  });

  testWidgets('Tasks and subjects can be deleted',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScholarPulseApp(repository: LocalTestRepository()),
    );

    // Splash screen appears with interactive loading bar
    expect(find.text('Remindly'), findsOneWidget);
    expect(find.text('Tap or drag bar to boost'), findsOneWidget);
    await tester.tap(find.text('Tap or drag bar to boost'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'maya.lin@gmail.com');
    await tester.enterText(fields.at(1), 'password123');
    await tester.tap(find.text('Sign In').last);
    await tester.pumpAndSettle();

    // Delete the first task from Today dashboard
    expect(find.text('Database Normalization Lab 4'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete task').first);
    await tester.pumpAndSettle();
    expect(find.text('Database Normalization Lab 4'), findsNothing);

    // Navigate to Subjects, edit a subject, and delete a subject
    await tester.tap(find.text('Subjects'));
    await tester.pumpAndSettle();
    expect(find.text('Database Systems & Modeling'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit subject').first);
    await tester.pumpAndSettle();
    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.at(1), 'Advanced Database Systems');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Advanced Database Systems'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete subject').first);
    await tester.pumpAndSettle();
    expect(find.text('Advanced Database Systems'), findsNothing);
  });
}
