import '../../domain/entities/opposite_pair.dart';
import '../../domain/repositories/word_repository.dart';
import '../datasources/opposites_seed_data.dart';

class WordRepositoryImpl implements WordRepository {
  WordRepositoryImpl({List<OppositePair>? pairs})
      : _pairs = List<OppositePair>.from(pairs ?? kOppositesSeedData);

  final List<OppositePair> _pairs;

  void addPair(OppositePair pair) {
    _pairs.insert(0, pair);
  }

  void updatePair(OppositePair updated) {
    final index = _pairs.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      _pairs[index] = updated;
    }
  }

  void deletePair(String id) {
    _pairs.removeWhere((p) => p.id == id);
  }

  void renameCategory(String oldName, String newName) {
    for (int i = 0; i < _pairs.length; i++) {
      final p = _pairs[i];
      if (p.category == oldName) {
        _pairs[i] = OppositePair(
          id: p.id,
          word: p.word,
          wordPhonetic: p.wordPhonetic,
          wordDefinition: p.wordDefinition,
          wordExample: p.wordExample,
          opposite: p.opposite,
          oppositePhonetic: p.oppositePhonetic,
          oppositeDefinition: p.oppositeDefinition,
          oppositeExample: p.oppositeExample,
          partOfSpeech: p.partOfSpeech,
          category: newName,
          difficulty: p.difficulty,
          usageTip: p.usageTip,
          contextSentence: p.contextSentence,
          contextAnswer: p.contextAnswer,
        );
      }
    }
  }

  void deleteCategory(String categoryName) {
    _pairs.removeWhere((p) => p.category == categoryName);
  }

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
