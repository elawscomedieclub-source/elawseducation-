/// Évalue la présence des mots porteurs de sens dans une réponse vocale.
///
/// Ce score mesure une correspondance lexicale, pas la compréhension réelle,
/// la qualité de la prononciation ou l'accent de l'élève.
class OralAnswerEvaluator {
  static const Set<String> _stopWords = {
    'avec', 'dans', 'pour', 'sans', 'sous', 'chez', 'elle', 'elles',
    'nous', 'vous', 'leur', 'leurs', 'mais', 'donc', 'ainsi', 'alors',
    'comme', 'plus', 'moins', 'tout', 'tous', 'toute', 'toutes',
    'être', 'avoir', 'est', 'sont', 'été', 'faire', 'fait', 'peut',
    'peuvent', 'cette', 'celui', 'celle', 'ceux', 'cela', 'ceci',
    'qui', 'que', 'quoi', 'dont', 'une', 'des', 'les', 'aux',
    'sur', 'par', 'pas', 'non', 'oui', 'entre', 'vers', 'très',
  };

  static Set<String> meaningfulWords(String value) {
    final words = value.toLowerCase()
        .replaceAll(RegExp(r'[^a-zà-ÿ0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((word) => word.length > 2 && !_stopWords.contains(word));
    return words.map((word) {
      if (word.length > 5 && word.endsWith('aux')) {
        return '${word.substring(0, word.length - 3)}al';
      }
      if (word.length > 4 && word.endsWith('s')) {
        return word.substring(0, word.length - 1);
      }
      if (word.length > 4 && word.endsWith('x')) {
        return word.substring(0, word.length - 1);
      }
      return word;
    }).toSet();
  }

  /// Mots-clés attendus qui n'ont pas été retrouvés dans la transcription.
  /// L'ordre du cours est conservé et la liste est limitée pour rester lisible.
  static List<String> missingWords(
    String expected,
    String actual, {
    int limit = 3,
  }) {
    if (limit <= 0) return [];
    final wanted = meaningfulWords(expected);
    final said = meaningfulWords(actual);
    return wanted.where((word) => !said.contains(word)).take(limit).toList();
  }

  /// Retourne null si l'une des deux réponses ne contient aucun mot utile.
  static int? score(String expected, String actual) {
    final wanted = meaningfulWords(expected);
    final said = meaningfulWords(actual);
    if (wanted.isEmpty || said.isEmpty) return null;
    return (wanted.intersection(said).length / wanted.length * 100).round();
  }
}
