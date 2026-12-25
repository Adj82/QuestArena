import 'package:flutter_test/flutter_test.dart';
import 'package:questarena/core/utils/level_system.dart';
import 'package:questarena/core/utils/rank_calculator.dart';

void main() {
  group('levels', () {
    test('level 2 needs 30 XP', () {
      expect(LevelSystem.getCurrentLevel(0), 1);
      expect(LevelSystem.getCurrentLevel(29), 1);
      expect(LevelSystem.getCurrentLevel(30), 2);
    });

    test('progress starts again at each level', () {
      expect(LevelSystem.getProgress(30), 0);
      expect(LevelSystem.getXpInCurrentLevel(80), 50);
      expect(LevelSystem.getProgress(80), 0.5);
    });
  });

  group('ranks', () {
    test('100 points move a player up and carry the rest over', () {
      final result = RankCalculator.calculateNewRank('Bronze', 1, 130);
      expect((result.rank, result.subRank, result.remainingPoints), ('Silver', 3, 30));
    });

    test('a big win can move a player up twice', () {
      final result = RankCalculator.calculateNewRank('Gold', 3, 215);
      expect((result.rank, result.subRank, result.remainingPoints), ('Gold', 1, 15));
    });

    test('going below zero moves a player down', () {
      final result = RankCalculator.calculateNewRank('Silver', 3, -10);
      expect((result.rank, result.subRank, result.remainingPoints), ('Bronze', 1, 70));
    });

    test('nobody goes below Unranked or above Legend', () {
      expect(RankCalculator.calculateNewRank('Bronze', 3, -10).rank, 'Unranked');
      expect(RankCalculator.calculateNewRank('Legend', null, 500).rank, 'Legend');
    });
  });
}
