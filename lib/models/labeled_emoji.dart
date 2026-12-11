class LabeledEmoji {
  final String label;
  final String emoji;
  const LabeledEmoji(this.label, this.emoji);
}

/// Stable option values shared by the picker and localized presentation.
/// Never replace these with translated labels in saved entries or drafts.
const kExerciseTypes = <LabeledEmoji>[
  LabeledEmoji('Camminata', '🚶‍♂️'),
  LabeledEmoji('Corsa / Running', '🏃'),
  LabeledEmoji('Bici', '🚴'),
  LabeledEmoji('Palestra / Pesi', '🏋️'),
  LabeledEmoji('Stretching / Mobilità', '🧘'),
  LabeledEmoji('Yoga / Pilates', '🧘‍♂️'),
  LabeledEmoji('Nuoto', '🏊'),
  LabeledEmoji('Trekking / Camminata lunga', '🥾'),
  LabeledEmoji('Sport di squadra', '⚽'),
  LabeledEmoji('Allenamento a casa', '🏠'),
];

const kExerciseIntentions = <LabeledEmoji>[
  LabeledEmoji('Benessere / Energia', '✅'),
  LabeledEmoji('Gestire emozioni / Stress', '🧠'),
  LabeledEmoji('Bruciare / Rimediare al cibo', '⚠️'),
  LabeledEmoji('Controllo / Punizione', '❗'),
];

const kExerciseOutcomes = <LabeledEmoji>[
  LabeledEmoji('Più libero / leggero', '✅'),
  LabeledEmoji('Uguale', '😐'),
  LabeledEmoji('Più in colpa / più rigido', '⚠️'),
  LabeledEmoji('Ansia peggiorata / urgenza', '❗'),
];
