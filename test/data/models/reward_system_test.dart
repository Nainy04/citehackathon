import 'package:cite_hackathon/core/constants/app_constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConstants reward calculation', () {
    test('awards 2 points per minute under 1 hour with no bonus', () {
      expect(AppConstants.bonusPointsFor(25), 0);
      expect(AppConstants.pointsFor(25), 50);
      expect(AppConstants.pointsFor(45), 90);
    });

    test('awards cumulative milestone bonuses for longer sessions', () {
      expect(AppConstants.bonusPointsFor(60), 20);
      expect(AppConstants.pointsFor(60), 140);

      expect(AppConstants.bonusPointsFor(120), 60);
      expect(AppConstants.pointsFor(120), 300);

      expect(AppConstants.bonusPointsFor(240), 140);
      expect(AppConstants.pointsFor(240), 620);

      expect(AppConstants.bonusPointsFor(360), 260);
      expect(AppConstants.pointsFor(360), 980);

      expect(AppConstants.bonusPointsFor(480), 420);
      expect(AppConstants.pointsFor(480), 1380);
    });

    test('supports sessions beyond 4 hours with no maximum limit', () {
      expect(AppConstants.pointsFor(600), 600 * 2 + 420);
      expect(AppConstants.pointsFor(0), 0);
    });
  });
}
