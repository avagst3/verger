import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/models/fruit_periods.dart';
import 'package:verger/data/repositories/fruit_repository.dart';
import 'package:verger/data/repositories/note_repository.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/state/common/searchable_list_cubit.dart';

export 'package:verger/state/common/searchable_list_cubit.dart';

class OrchardsCubit extends SearchableListCubit<OrchardSummary> {
  OrchardsCubit(OrchardRepository repository, String userId)
    : super(repository.watchOrchards(userId));

  @override
  bool matches(OrchardSummary item, String query) =>
      item.orchard.name.toLowerCase().contains(query) ||
      item.orchard.place.toLowerCase().contains(query);
}

/// Filters of the fruits page, on top of the text search.
class FruitFilters {
  final String? type;

  /// 1-12, keeps fruits whose flowering period includes this month.
  final int? floweringMonth;

  const FruitFilters({this.type, this.floweringMonth});

  bool get isEmpty => type == null && floweringMonth == null;

  int get count => (type == null ? 0 : 1) + (floweringMonth == null ? 0 : 1);
}

class FruitsCubit extends SearchableListCubit<Fruit> {
  FruitFilters _filters = const FruitFilters();

  FruitsCubit(FruitRepository repository, String userId)
    : super(repository.watchFruits(userId));

  FruitFilters get filters => _filters;

  void setFilters(FruitFilters filters) {
    _filters = filters;
    refilter();
  }

  void clearFilters() => setFilters(const FruitFilters());

  @override
  bool matches(Fruit item, String query) {
    final type = _filters.type;
    final month = _filters.floweringMonth;
    if (type != null && item.type != type) return false;
    if (month != null && !(item.flowering?.contains(month) ?? false)) {
      return false;
    }
    return query.isEmpty ||
        item.name.toLowerCase().contains(query) ||
        (item.type?.toLowerCase().contains(query) ?? false) ||
        (item.description?.toLowerCase().contains(query) ?? false);
  }
}

class NotesCubit extends SearchableListCubit<Note> {
  NotesCubit(NoteRepository repository, String userId)
    : super(repository.watchNotes(userId));

  @override
  bool matches(Note item, String query) =>
      item.title.toLowerCase().contains(query) ||
      item.content.toLowerCase().contains(query);
}
