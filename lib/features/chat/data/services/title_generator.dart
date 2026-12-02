abstract interface class TitleGenerator {
  Future<String?> generateTitle(String message);
}

class LocalTitleGenerator implements TitleGenerator {
  const LocalTitleGenerator();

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
    'morning',
    'need',
    'needs',
    'of',
    'on',
    'over',
    'please',
    'question',
    'questions',
    'revise',
    'revision',
    'review',
    'should',
    'show',
    'some',
    'study',
    'studying',
    'teach',
    'tell',
    'thank',
    'thanks',
    'that',
    'the',
    'there',
    'this',
    'to',
    'today',
    'talk',
    'understand',
    'want',
    'was',
    'what',
    'when',
    'where',
    'which',
    'why',
    'with',
    'would',
    'you',
    'your',
    'trying',
    'try',
    'okay',
    'ok',
    'answer',
    'answers',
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

    final words = topicWords.take(3).map(_capitalize).toList();
    if (words.length == 1) {
      words.addAll(const ['Study', 'Session']);
    } else if (words.length == 2) {
      words.add('Revision');
    }
    return words.join(' ');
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
