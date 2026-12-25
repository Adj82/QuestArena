import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:questarena/core/models/quiz_category.dart';
import 'package:questarena/features/practice/models/practice_models.dart';
import 'package:questarena/features/practice/providers/practice_controller.dart';
import 'package:questarena/providers/user_providers.dart';

/// Answers every request as if there were no internet.
Dio offline() => Dio()
  ..interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) => handler.reject(DioException(requestOptions: options)),
  ));

void main() {
  final session = PracticeSession(
    category: QuizCategory.mixed,
    difficulty: PracticeDifficulty.easy,
    bot: BotProfile(name: 'QuizMaster', avatarUrl: ''),
  );

  ProviderContainer container() => ProviderContainer(overrides: [
        dioProvider.overrideWithValue(offline()),
        currentUserProvider.overrideWith((ref) => Stream.value(null)),
      ]);

  testWidgets('practice works offline, and an answer counts once', (tester) async {
    final app = container();
    app.listen(practiceControllerProvider(session), (_, __) {});
    await tester.pump(const Duration(milliseconds: 10));

    final controller = app.read(practiceControllerProvider(session).notifier);
    final room = app.read(practiceControllerProvider(session))!;
    expect(room.questions, isNotEmpty);

    controller.submitAnswer('local_user', 'Mars', 12);
    controller.submitAnswer('local_user', 'Venus', 12);
    expect(app.read(practiceControllerProvider(session))!.player1['score'], 12);

    app.dispose();
    await tester.pump(const Duration(seconds: 20));
  });

  testWidgets('leaving while the questions load does not fail', (tester) async {
    final app = container();
    app.listen(practiceControllerProvider(session), (_, __) {});
    app.dispose();
    await tester.pump(const Duration(seconds: 20));
    expect(tester.takeException(), isNull);
  });
}
