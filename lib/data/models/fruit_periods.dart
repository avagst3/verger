import 'package:verger/core/month_range.dart';
import 'package:verger/data/db/app_database.dart';

export 'package:verger/core/month_range.dart';

extension FruitPeriods on Fruit {
  MonthRange? get flowering => MonthRange.tryOf(floweringFrom, floweringTo);
  MonthRange? get harvest => MonthRange.tryOf(harvestFrom, harvestTo);
}
