abstract interface class TitleGeneratorService {
  Future<String?> generateTitle(String message);
}

class LocalTitleGeneratorService implements TitleGeneratorService {
  const LocalTitleGeneratorService();

  static const _fillerWords = {
    'a',
    'about',
    'am',
    'an',
    'and',
    'are',
    'as',
    'at',
    'be',
    'can',
    'could',
    'did',
    'do',
    'does',
    'describe',
    'discuss',
    'explain',
    'explaining',
    'everyone',
    'examples',
    'example',
    'for',
    'from',
    'give',
    'good',
    'have',
    'hello',
    'help',
    'hey',
    'hi',
    'how',
    'i',
    'in',
    'information',
    'is',
    'it',
    'just',
    'know',
    'learn',
    'learning',
    'let',
    'looking',
    'me',
    'mine',
    'morning',
    'my',
    'need',
    'needs',
    'no',
    'of',
    'on',
    'over',
    'please',
    'our',
    'ours',
    'question',
    'questions',
    'revision',
    'review',
    'should',
    'show',
    'some',
    'study',
    'studying',
    'teach',
    'thank',
    'thanks',
    'that',
    'the',
    'there',
    'this',
    'to',
    'today',
    'talk',
    'tell',
    'want',
    'was',
    'understand',
    'we',
    'what',
    'when',
    'where',
    'which',
    'why',
    'with',
    'would',
    'yes',
    'you',
    'your',
    'yours',
    'trying',
    'try',
    'answer',
    'answers',
    'okay',
    'ok',
  };

  static const _greetingPhrases = [
    'good morning',
    'good afternoon',
    'good evening',
    'how are you',
    'what is up',
    'what s up',
  ];

  @override
  Future<String?> generateTitle(String message) async {
    var normalized = message.replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), ' ');
    for (final phrase in _greetingPhrases) {
      normalized = normalized.replaceAll(
        RegExp(RegExp.escape(phrase), caseSensitive: false),
        ' ',
      );
    }

    final topicWords = normalized
        .split(RegExp(r'\s+'))
        .where(
          (word) =>
              word.isNotEmpty && !_fillerWords.contains(word.toLowerCase()),
        )
        .toList(growable: false);
    if (topicWords.isEmpty) return null;

    if (topicWords.length == 1 &&
        topicWords.single.replaceAll(RegExp(r'[^a-zA-Z]'), '').length < 3) {
      return null;
    }

    return topicWords.take(5).map(_capitalize).join(' ');
  }

  String _capitalize(String word) {
    if (RegExp(r'^\d+$').hasMatch(word)) return word;
    final letters = word.replaceAll(RegExp(r'[^a-zA-Z]'), '');
    if (letters.length <= 4 && letters == letters.toUpperCase()) {
      return word;
    }
    return '${word[0].toUpperCase()}${word.substring(1)}';
  }
}
