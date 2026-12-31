import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/widgets/mindbridge_logo.dart';
import 'package:mindbridge/features/assessment/screens/assessment_screen.dart';
import 'package:mindbridge/features/auth/screens/login_screen.dart';
import 'package:mindbridge/features/breathing/screens/breathing_session_screen.dart';
import 'package:mindbridge/features/breathing/widgets/breathing_circle.dart';
import 'package:mindbridge/features/companion/widgets/typing_indicator_bubble.dart';
import 'package:mindbridge/features/consultants/screens/consultant_detail_screen.dart';
import 'package:mindbridge/features/consultants/screens/consultants_screen.dart';
import 'package:mindbridge/features/home/screens/home_dashboard_screen.dart';
import 'package:mindbridge/features/insights/widgets/mood_calendar_grid.dart';
import 'package:mindbridge/features/insights/widgets/mood_trend_chart.dart';
import 'package:mindbridge/features/mood/widgets/mood_face_orb.dart';
import 'package:mindbridge/features/profile/screens/edit_profile_screen.dart';
import 'package:mindbridge/features/support/screens/support_resources_screen.dart';
import 'package:mindbridge/features/welcome/widgets/welcome_hero_illustration.dart';
import 'package:mindbridge/main.dart';

void main() {
  testWidgets('Welcome screen displays brand identity and action buttons', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MindBridgeApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(MindBridgeLogo), findsOneWidget);
    expect(find.byType(WelcomeHeroSection), findsOneWidget);
    expect(find.text('MindBridge'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
  });

  testWidgets(
    'Demo login opens Home Dashboard with 5-tab navigation and Profile sync',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MindBridgeApp());
      await tester.pump(const Duration(milliseconds: 200));

      // Navigate from WelcomeScreen to LoginScreen.
      await tester.ensureVisible(find.text('Log In'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();

      // Fill demo credentials and submit.
      await tester.tap(find.text('Use demo account'));
      await tester.pump();

      final Finder loginButton = find.descendant(
        of: find.byType(LoginScreen),
        matching: find.text('Log In'),
      );
      await tester.ensureVisible(loginButton);
      await tester.pump();
      await tester.tap(loginButton);
      await tester.pump();

      // Wait for mock auth + profile lookup + navigation.
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pumpAndSettle();

      // Verify Home Dashboard and 5-tab Bottom Navigation Bar.
      expect(find.text('Hello, Alex.'), findsOneWidget);
      expect(find.text('Today’s Emotional Pulse'), findsOneWidget);
      expect(find.text('FEATURED INSIGHT'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(5));

      // Switch to Profile tab and edit display name.
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Alex Rivera'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileScreen), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'Maya Nair');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();

      await tester.ensureVisible(find.text('Save Changes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(find.text('Maya Nair'), findsOneWidget);

      // Switch back to Home tab and verify greeting reflects updated name.
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Hello, Maya.'), findsOneWidget);
    },
  );

  testWidgets('Mood tracking logs journal entry and syncs to Home', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MindBridgeApp());
    await tester.pump(const Duration(milliseconds: 200));

    // Log in with demo account.
    await tester.ensureVisible(find.text('Log In'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use demo account'));
    await tester.pump();
    final Finder loginButton = find.descendant(
      of: find.byType(LoginScreen),
      matching: find.text('Log In'),
    );
    await tester.ensureVisible(loginButton);
    await tester.pump();
    await tester.tap(loginButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();

    // Open Mood tab.
    await tester.tap(find.text('Mood'));
    await tester.pumpAndSettle();

    expect(find.text('How are you feeling?'), findsOneWidget);
    expect(find.byType(MoodFaceOrb), findsOneWidget);
    expect(find.text('Intensity'), findsOneWidget);
    expect(find.text('7 / 10'), findsOneWidget);
    expect(find.text('Daily journal'), findsOneWidget);

    // Select 'Restless' and enter inline journal reflection.
    await tester.tap(find.text('Restless').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'Preparing for tomorrow’s presentation.',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    await tester.ensureVisible(find.text('Save check-in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save check-in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // Verify new journal entry appears in recent check-ins.
    expect(
      find.text('Preparing for tomorrow’s presentation.'),
      findsOneWidget,
    );

    // Verify Home Dashboard reflects the logged mood.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(
      find.text('Checked in as Restless • You can refine this anytime.'),
      findsOneWidget,
    );
  });

  testWidgets('Register leads through 3-step Onboarding to Home Dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MindBridgeApp());
    await tester.pump(const Duration(milliseconds: 200));

    // Navigate from WelcomeScreen to RegisterScreen.
    await tester.ensureVisible(find.text('Get Started'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Fill valid registration details and accept wellness note.
    final Finder fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Priya Nair');
    await tester.enterText(fields.at(1), 'priya@example.com');
    await tester.enterText(fields.at(2), 'CalmMind2026');
    await tester.enterText(fields.at(3), 'CalmMind2026');

    await tester.ensureVisible(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    await tester.ensureVisible(find.text('Create Account'));
    await tester.pump();
    await tester.tap(find.text('Create Account'));
    await tester.pump();

    // Wait for mock register + navigation to OnboardingScreen.
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(find.text('Step 1 of 3'), findsOneWidget);

    // Step 1 -> Step 2 -> Step 3 -> Finish Setup
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish Setup'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Priya.'), findsOneWidget);
  });

  testWidgets('AI Companion sends starter prompt and shows typing reply', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MindBridgeApp());
    await tester.pump(const Duration(milliseconds: 200));

    // Log in with demo account.
    await tester.ensureVisible(find.text('Log In'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use demo account'));
    await tester.pump();
    final Finder loginButton = find.descendant(
      of: find.byType(LoginScreen),
      matching: find.text('Log In'),
    );
    await tester.ensureVisible(loginButton);
    await tester.pump();
    await tester.tap(loginButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();

    // Open AI Companion tab.
    await tester.tap(find.text('AI Companion'));
    await tester.pumpAndSettle();

    expect(find.text('MindBridge Companion'), findsOneWidget);
    expect(find.text('Help me calm down right now'), findsOneWidget);

    // Tap starter prompt and verify typing indicator then supportive reply.
    await tester.ensureVisible(find.text('Help me calm down right now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Help me calm down right now'));
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.byType(TypingIndicatorBubble), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 950));
    await tester.pumpAndSettle();

    expect(find.byType(TypingIndicatorBubble), findsNothing);
    expect(
      find.textContaining('Take one slow breath with me'),
      findsOneWidget,
    );
  });

  testWidgets('Insights tab displays charts, calendar, and weekly/monthly toggle', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MindBridgeApp());
    await tester.pump(const Duration(milliseconds: 200));

    // Log in with demo account.
    await tester.ensureVisible(find.text('Log In'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use demo account'));
    await tester.pump();
    final Finder loginButton = find.descendant(
      of: find.byType(LoginScreen),
      matching: find.text('Log In'),
    );
    await tester.ensureVisible(loginButton);
    await tester.pump();
    await tester.tap(loginButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();

    // Open Insights tab (tap destination label inside NavigationBar).
    final Finder insightsNav = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Insights'),
    );
    await tester.tap(insightsNav);
    await tester.pumpAndSettle();

    expect(find.text('Emotional Insights'), findsOneWidget);
    expect(find.byType(MoodTrendChart), findsOneWidget);
    expect(find.byType(MoodCalendarGrid), findsOneWidget);
    expect(find.text('Weekly Mood Flow'), findsOneWidget);

    // Switch to Monthly view.
    await tester.tap(find.text('Monthly'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly Mood Flow'), findsOneWidget);
  });

  testWidgets('Breathing session runs countdown timer and completes cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MindBridgeApp());
    await tester.pump(const Duration(milliseconds: 200));

    // Log in with demo account.
    await tester.ensureVisible(find.text('Log In'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use demo account'));
    await tester.pump();
    final Finder loginButton = find.descendant(
      of: find.byType(LoginScreen),
      matching: find.text('Log In'),
    );
    await tester.ensureVisible(loginButton);
    await tester.pump();
    await tester.tap(loginButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();

    // Launch Breathing session from Home Quick Access.
    await tester.ensureVisible(find.text('Breathe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Breathe'));
    await tester.pumpAndSettle();

    expect(find.byType(BreathingSessionScreen), findsOneWidget);
    expect(find.byType(BreathingCircle), findsOneWidget);
    expect(find.text('03:00'), findsOneWidget);

    // Select 1 min duration and start breathing.
    await tester.ensureVisible(find.text('1 min'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 min'));
    await tester.pumpAndSettle();
    expect(find.text('01:00'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.play_arrow_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('00:58'), findsOneWidget);
    expect(find.text('Inhale'), findsOneWidget);

    // Pause and complete session to return to Home.
    await tester.tap(find.byIcon(Icons.pause_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Finish session'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeDashboardScreen), findsOneWidget);
    expect(find.textContaining('Completed for your'), findsOneWidget);
  });

  testWidgets('Wellness assessment computes score and recommendations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MindBridgeApp());
    await tester.pump(const Duration(milliseconds: 200));

    // Log in with demo account.
    await tester.ensureVisible(find.text('Log In'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use demo account'));
    await tester.pump();
    final Finder loginButton = find.descendant(
      of: find.byType(LoginScreen),
      matching: find.text('Log In'),
    );
    await tester.ensureVisible(loginButton);
    await tester.pump();
    await tester.tap(loginButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();

    // Open Stress & Wellness Check-in from Home.
    await tester.ensureVisible(find.text('Stress & Wellness Check-in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stress & Wellness Check-in'));
    await tester.pumpAndSettle();

    expect(find.byType(AssessmentScreen), findsOneWidget);

    // Answer all 6 questions.
    for (int i = 0; i < 6; i++) {
      await tester.ensureVisible(find.text('Several days'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Several days'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('See Insights'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Your Wellness Summary'), findsOneWidget);
    expect(find.text('Mild Everyday Stress'), findsOneWidget);
    expect(find.text('RECOMMENDED FOR YOU'), findsOneWidget);
  });

  testWidgets('Support & Helplines screen displays crisis resources', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MindBridgeApp());
    await tester.pump(const Duration(milliseconds: 200));

    await tester.ensureVisible(find.text('Log In'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use demo account'));
    await tester.pump();
    final Finder loginButton = find.descendant(
      of: find.byType(LoginScreen),
      matching: find.text('Log In'),
    );
    await tester.ensureVisible(loginButton);
    await tester.pump();
    await tester.tap(loginButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Support & Helplines'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Support & Helplines'));
    await tester.pumpAndSettle();

    expect(find.byType(SupportResourcesScreen), findsOneWidget);
    expect(find.text('Tele-MANAS Mental Health Helpline'), findsOneWidget);
    expect(find.text('Quick 5-4-3-2-1 Grounding'), findsOneWidget);
  });

  testWidgets(
    'Consultant Directory supports search, Kerala filters, details, and bookmarks',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MindBridgeApp());
      await tester.pump(const Duration(milliseconds: 200));

      await tester.ensureVisible(find.text('Log In'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Use demo account'));
      await tester.pump();
      final Finder loginButton = find.descendant(
        of: find.byType(LoginScreen),
        matching: find.text('Log In'),
      );
      await tester.ensureVisible(loginButton);
      await tester.pump();
      await tester.tap(loginButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pumpAndSettle();

      // Open Consultant Directory from Home.
      await tester.ensureVisible(find.text('Consultant Directory'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Consultant Directory'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.byType(ConsultantsScreen), findsOneWidget);
      expect(
        find.text('Dr. Sample Clinical Psychologist A'),
        findsOneWidget,
      );

      // Search by name.
      await tester.enterText(
        find.byType(TextField),
        'Psychiatrist B',
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.text('Dr. Sample Psychiatrist B'), findsOneWidget);
      expect(
        find.text('Dr. Sample Clinical Psychologist A'),
        findsNothing,
      );

      // Clear search and filter by category, Kerala district, and language.
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Psychiatric Social Workers'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Psychiatric Social Workers'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Sample Psychiatric Social Worker C'), findsOneWidget);

      await tester.tap(find.text('All Districts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thiruvananthapuram'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Sample Psychiatric Social Worker C'), findsOneWidget);

      await tester.tap(find.text('All Languages'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tamil'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Sample Psychiatric Social Worker C'), findsOneWidget);

      // Open Consultant Detail Screen and bookmark it.
      await tester.tap(find.text('Sample Psychiatric Social Worker C'));
      await tester.pumpAndSettle();
      expect(find.byType(ConsultantDetailScreen), findsOneWidget);
      expect(find.text('Thiruvananthapuram, Kerala'), findsNWidgets(2));

      await tester.ensureVisible(find.text('Save Consultant'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Consultant'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.text('Saved to Consultants'), findsOneWidget);

      // Return to directory and verify Saved (1), then navigate via Profile -> Saved Consultants.
      await tester.tap(find.byTooltip('Back').first);
      await tester.pumpAndSettle();
      expect(find.text('Saved (1)'), findsOneWidget);

      await tester.tap(find.byTooltip('Back').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Saved Consultants'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saved Consultants'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('Sample Psychiatric Social Worker C'), findsOneWidget);

      // Remove bookmark inside Saved Consultants.
      await tester.tap(find.byTooltip('Remove bookmark'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('No saved consultants yet'), findsOneWidget);
    },
  );
}
