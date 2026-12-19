// The review prompt waits for the parent: a tale read to its end is only
// remembered, the dialog is offered when the app is opened again later and
// nothing plays. The rules themselves (decideReview) are tested in
// ol1n_liveops.

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hajanek/core/review.dart';
import 'package:ol1n_liveops/ol1n_liveops.dart';

void main() {
  late DateTime now;
  late MemoryLiveOpsStore store;
  late List<String> core;
  late List<String> asked;
  var verdict = ReviewVerdict.ok;

  ReviewMoment moment() => ReviewMoment(
    store: store,
    clock: () => now,
    coreAction: core.add,
    happyMoment: (m) {
      asked.add(m);
      return verdict;
    },
  );

  setUp(() {
    now = DateTime(2026, 12, 19, 20);
    store = MemoryLiveOpsStore();
    core = [];
    asked = [];
    verdict = ReviewVerdict.ok;
  });

  test('a finished tale counts at once but asks only the next morning', () {
    fakeAsync((async) {
      final r = moment();
      r.start(observeLifecycle: false);
      async.flushMicrotasks();

      r.busy = true;
      r.sessionCompleted();
      r.busy = false;
      expect(core, [kCoreAction]);

      // The screen locks and comes back soon: the child is falling asleep.
      r.appPaused();
      now = now.add(const Duration(minutes: 20));
      r.appResumed();
      async.elapse(const Duration(minutes: 5));
      expect(asked, isEmpty);

      // Next morning the parent opens the app.
      r.appPaused();
      now = now.add(const Duration(hours: 10));
      r.appResumed();
      async.elapse(const Duration(seconds: 74));
      expect(asked, isEmpty);
      async.elapse(const Duration(seconds: 2));
      expect(asked, [kCoreAction]);
      async.flushMicrotasks();
      expect(store.values, isNot(contains(ReviewMoment.kPendingKey)));
    });
  });

  test('leaving the app or starting a tale cancels the wait', () {
    fakeAsync((async) {
      final r = moment();
      r.start(observeLifecycle: false);
      r.sessionCompleted();
      now = now.add(const Duration(hours: 10));

      r.appResumed();
      async.elapse(const Duration(seconds: 30));
      r.appPaused();
      async.elapse(const Duration(minutes: 5));
      expect(asked, isEmpty);

      r.appResumed();
      async.elapse(const Duration(seconds: 30));
      r.busy = true;
      async.elapse(const Duration(minutes: 5));
      expect(asked, isEmpty);
    });
  });

  test('the moment survives a restart and stays until the rules say yes', () {
    fakeAsync((async) {
      final first = moment();
      first.start(observeLifecycle: false);
      first.sessionCompleted();
      async.flushMicrotasks();
      expect(store.values, contains(ReviewMoment.kPendingKey));

      now = now.add(const Duration(hours: 10));
      verdict = ReviewVerdict.fewActiveDays;
      final cold = moment();
      cold.start(observeLifecycle: false);
      async.elapse(const Duration(seconds: 76));
      expect(asked, [kCoreAction]);
      async.flushMicrotasks();
      expect(store.values, contains(ReviewMoment.kPendingKey));

      cold.appPaused();
      now = now.add(const Duration(days: 1));
      verdict = ReviewVerdict.ok;
      cold.appResumed();
      async.elapse(const Duration(seconds: 76));
      expect(asked, [kCoreAction, kCoreAction]);
      async.flushMicrotasks();
      expect(store.values, isNot(contains(ReviewMoment.kPendingKey)));
    });
  });

  test('without a finished tale it never asks', () {
    fakeAsync((async) {
      final r = moment();
      r.start(observeLifecycle: false);
      async.elapse(const Duration(minutes: 10));
      expect(asked, isEmpty);
      expect(core, isEmpty);
    });
  });
}
