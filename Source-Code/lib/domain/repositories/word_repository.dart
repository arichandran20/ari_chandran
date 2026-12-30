import '../entities/opposite_pair.dart';

abstract interface class WordRepository {
  List<OppositePair> getAllPairs();

  List<String> getCategories();

  OppositePair? getPairById(String id);

  OppositePair getDailyPair(DateTime date);

  List<OppositePair> searchPairs({
    String query = '',
    String? category,
    WordDifficulty? difficulty,
  });
}
