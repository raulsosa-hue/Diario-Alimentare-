/// Optional description of this moment; values are not ordered or scored.
enum EmotionReception {
  easily('easily', 'La accolgo facilmente'),
  neither('neither', 'Non è né facile né difficile accoglierla'),
  difficult('difficult', 'Faccio fatica ad accoglierla');

  const EmotionReception(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static EmotionReception? parse(Object? key) => values.where((value) => value.storageKey == key).firstOrNull;
}
