import 'package:flutter_test/flutter_test.dart';
import 'package:questarena/core/utils/game_utils.dart';
import 'package:questarena/data/models/match_history_model.dart';

MatchModel playedOn(DateTime day) => MatchModel(
      id: '$day',
      opponentName: 'QuizMaster',
      playerScore: 10,
      opponentScore: 5,
      xpEarned: 20,
      timestamp: day,
    );

void main() {
  test('trivia text shows letters instead of HTML codes', () {
    expect(GameUtils.decodeHtmlEntities('Who&#039;s &quot;Beyonc&eacute;&quot;?'), 'Who\'s "Beyoncé"?');
    expect(GameUtils.decodeHtmlEntities('Tom &amp; Jerry, 100&deg;, &#x41;'), 'Tom & Jerry, 100°, A');
  });

  test('text is decoded once, and unknown codes stay as they are', () {
    expect(GameUtils.decodeHtmlEntities('&amp;lt;b&amp;gt;'), '&lt;b&gt;');
    expect(GameUtils.decodeHtmlEntities('A &unknown; B & C'), 'A &unknown; B & C');
  });

  test('room codes are easy to read out loud', () {
    for (var i = 0; i < 50; i++) {
      expect(GameUtils.generateRoomCode(), matches(RegExp(r'^[A-HJ-NP-Z2-9]{6}$')));
    }
  });

  test('a streak counts days in a row, up to today or yesterday', () {
    final now = DateTime.now();
    DateTime daysAgo(int days) => DateTime(now.year, now.month, now.day - days, 12);

    expect(GameUtils.calculateDailyStreak([]), 0);
    expect(GameUtils.calculateDailyStreak([for (final d in [0, 0, 1, 2, 5]) playedOn(daysAgo(d))]), 3);
    expect(GameUtils.calculateDailyStreak([playedOn(daysAgo(3))]), 0);
  });

  test('every backup question has four different answers', () {
    for (final question in GameUtils.getFallbackQuestions()) {
      final answers = {question['correct_answer'], ...question['incorrect_answers'] as List};
      expect(answers, hasLength(4), reason: '${question['question']}');
    }
  });
}
