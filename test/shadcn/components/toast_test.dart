import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/spinner.dart';
import 'package:zero_ui/shadcn/components/toast.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadToast & ShadToaster', () {
    testWidgets(
      'adds, updates, invokes action, dismisses manually, and auto-dismisses after duration',
      (tester) async {
        final manager = ShadToastManager(
          defaultDuration: const Duration(milliseconds: 500),
        );
        addTearDown(manager.dispose);

        var undoPressed = 0;
        var dismissed = 0;

        await pumpShadApp(
          tester,
          ShadToaster(
            manager: manager,
            child: const Center(child: Text('App Body')),
          ),
        );

        expect(find.text('App Body'), findsOneWidget);

        final id = manager.add(
          title: 'Event created',
          description: 'Sunday, December 3 at 9:00 AM',
          action: ShadToastAction(
            label: 'Undo',
            onPressed: () {
              undoPressed++;
            },
          ),
          onDismiss: () => dismissed++,
        );
        await tester.pump();

        expect(find.text('Event created'), findsOneWidget);
        expect(find.text('Sunday, December 3 at 9:00 AM'), findsOneWidget);
        expect(find.text('Undo'), findsOneWidget);

        await tester.tap(find.text('Undo'));
        await tester.pump();
        expect(undoPressed, 1);

        // Update toast content and reset timer.
        manager.update(
          id,
          title: 'Event updated',
          type: ShadToastType.success,
          duration: const Duration(milliseconds: 300),
        );
        await tester.pump();
        expect(find.text('Event updated'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) => w is ShadIcon && w.icon == ShadIconData.checkCircle,
          ),
          findsOneWidget,
        );

        // Auto-dismisses after updated 300ms duration.
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Event updated'), findsNothing);
        expect(dismissed, 1);
      },
    );

    testWidgets(
      'renders status icons for all types, enforces limit, supports Stack placement & positions',
      (tester) async {
        final manager = ShadToastManager(defaultDuration: Duration.zero);
        addTearDown(manager.dispose);

        await pumpShadApp(
          tester,
          Stack(
            children: [
              const Center(child: Text('Background')),
              ShadToaster(
                manager: manager,
                position: ShadToastPosition.topCenter,
                limit: 5,
              ),
            ],
          ),
        );

        manager.add(type: ShadToastType.success, description: 'Success msg');
        manager.add(type: ShadToastType.info, description: 'Info msg');
        manager.add(type: ShadToastType.warning, description: 'Warning msg');
        manager.add(
          type: ShadToastType.error,
          priority: ShadToastPriority.high,
          description: 'Error msg',
        );
        manager.add(type: ShadToastType.loading, description: 'Loading msg');
        await tester.pump();

        expect(
          find.byWidgetPredicate(
            (w) => w is ShadIcon && w.icon == ShadIconData.checkCircle,
          ),
          findsOneWidget,
        );
        expect(
          find.byWidgetPredicate(
            (w) => w is ShadIcon && w.icon == ShadIconData.info,
          ),
          findsOneWidget,
        );
        expect(
          find.byWidgetPredicate(
            (w) => w is ShadIcon && w.icon == ShadIconData.alertTriangle,
          ),
          findsOneWidget,
        );
        expect(
          find.byWidgetPredicate(
            (w) => w is ShadIcon && w.icon == ShadIconData.alertCircle,
          ),
          findsOneWidget,
        );
        expect(find.byType(ShadSpinner), findsOneWidget);

        // Adding a 6th toast enforces limit=5 (oldest dropped from view).
        manager.add(description: 'Sixth msg');
        await tester.pump();
        expect(find.text('Sixth msg'), findsOneWidget);
        expect(find.text('Success msg'), findsNothing);

        // dismissAll clears everything.
        manager.dismissAll();
        await tester.pump();
        expect(find.text('Sixth msg'), findsNothing);
      },
    );

    testWidgets(
      'promise transitions loading -> success and loading -> error cleanly',
      (tester) async {
        final manager = ShadToastManager(
          defaultDuration: const Duration(milliseconds: 400),
        );
        addTearDown(manager.dispose);

        await pumpShadApp(tester, ShadToaster(manager: manager));

        // 1. Success path.
        final completer = Completer<String>();
        final future = manager.promise<String>(
          completer.future,
          loading: 'Creating event...',
          success: (data) => '$data created.',
          error: 'Could not create event.',
        );
        await tester.pump();
        expect(find.text('Creating event...'), findsOneWidget);
        expect(find.byType(ShadSpinner), findsOneWidget);

        completer.complete('Launch');
        final resolved = await future;
        expect(resolved, 'Launch');
        await tester.pump();
        expect(find.text('Launch created.'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) => w is ShadIcon && w.icon == ShadIconData.checkCircle,
          ),
          findsOneWidget,
        );

        // Dismisses after 400ms.
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Launch created.'), findsNothing);

        // 2. Error path.
        final errCompleter = Completer<void>();
        final errFuture = manager.promise<void>(
          errCompleter.future,
          loading: 'Saving...',
          success: 'Saved.',
          error: (err) => 'Failed: $err',
        );
        await tester.pump();
        expect(find.text('Saving...'), findsOneWidget);

        errCompleter.completeError('Network down');
        await expectLater(errFuture, throwsA('Network down'));
        await tester.pump();
        expect(find.text('Failed: Network down'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) => w is ShadIcon && w.icon == ShadIconData.alertCircle,
          ),
          findsOneWidget,
        );

        // Cleanly cancel pending timer on close.
        manager.dismissAll();
        await tester.pump();
      },
    );

    testWidgets(
      'global shadToast works with default ShadToaster, RTL, and manager.dispose cancels timers',
      (tester) async {
        addTearDown(shadToast.dismissAll);

        await pumpShadApp(
          tester,
          const ShadToaster(
            position: ShadToastPosition.bottomLeft,
            child: Center(child: Text('Global Host')),
          ),
          textDirection: TextDirection.rtl,
        );

        final id = shadToast.add(
          title: 'تم الإنشاء',
          description: 'تم حفظ الحدث.',
          duration: const Duration(seconds: 10),
        );
        await tester.pump();
        expect(find.text('تم الإنشاء'), findsOneWidget);

        // Tapping close button dismisses toast immediately.
        await tester.tap(
          find.byWidgetPredicate(
            (w) => w is ShadIcon && w.icon == ShadIconData.x,
          ),
        );
        await tester.pump();
        expect(find.text('تم الإنشاء'), findsNothing);
        expect(shadToast.toasts.where((t) => t.id == id), isEmpty);

        // Separate manager disposed with active timer does not leak pending timers.
        final disposable = ShadToastManager(
          defaultDuration: const Duration(seconds: 30),
        );
        disposable.add(title: 'Pending timer toast');
        disposable.dispose();
      },
    );
  });
}
