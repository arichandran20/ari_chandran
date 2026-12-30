import '../../domain/entities/opposite_pair.dart';
import '../../domain/repositories/word_repository.dart';
import '../datasources/opposites_seed_data.dart';

class WordRepositoryImpl implements WordRepository {
  WordRepositoryImpl({List<OppositePair>? pairs})
      : _pairs = pairs ?? kOppositesSeedData;

  final List<OppositePair> _pairs;

  @override
  List<OppositePair> getAllPairs() => List.unmodifiable(_pairs);

  @override
  List<String> getCategories() {
    final seen = <String>{};
    final result = <String>[];
    for (final pair in _pairs) {
      if (seen.add(pair.category)) {
        result.add(pair.category);
      }
    }
    return List.unmodifiable(result);
  }

  @override
  OppositePair? getPairById(String id) {
    for (final pair in _pairs) {
      if (pair.id == id) return pair;
    }
    return null;
  }

  @override
  OppositePair getDailyPair(DateTime date) {
    final dayNumber = date.year * 372 + date.month * 31 + date.day;
    return _pairs[dayNumber % _pairs.length];
  }

  @override
  List<OppositePair> searchPairs({
    String query = '',
    String? category,
    WordDifficulty? difficulty,
  }) {
    final normalizedCategory = category?.trim();
    return _pairs.where((pair) {
      final matchesCategory = normalizedCategory == null ||
          normalizedCategory.isEmpty ||
          pair.category == normalizedCategory;
      final matchesDifficulty =
          difficulty == null || pair.difficulty == difficulty;
      return matchesCategory && matchesDifficulty && pair.matchesQuery(query);
    }).toList();
  }
}
