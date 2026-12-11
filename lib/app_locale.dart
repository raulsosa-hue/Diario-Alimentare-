import 'package:intl/intl.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart';

import 'models/emotions.dart';
import 'models/labeled_emoji.dart';

enum AppChoice { emotion, exercise, intention, outcome }

/// Italian is the source language and fallback. Canonical choice values in
/// storage are never translated; only their supplied display labels are.
class AppLocale {
  const AppLocale([this.code = 'it']);

  final String code;

  static const supported = [
    Locale('it'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
  ];
  static const italian = AppLocale();
  static const delegate = _AppLocaleDelegate();

  static AppLocale of(BuildContext context) => Localizations.of<AppLocale>(context, AppLocale) ?? italian;

  /// Translate only a known persisted choice. Arbitrary diary entries,
  /// including emoji-led free text and undecorated custom activity names,
  /// are returned unchanged.
  String? choice(String? value, {AppChoice? kind, bool keepDecoration = true}) {
    if (value == null) return null;
    final original = value.trim();
    final prefix = _decoration.firstMatch(original)?.group(0);
    final rawLabel = prefix == null ? original : original.substring(prefix.length).trim();
    final options = switch (kind) {
      AppChoice.emotion => _emotionOptions,
      AppChoice.exercise => kExerciseTypes,
      AppChoice.intention => kExerciseIntentions,
      AppChoice.outcome => kExerciseOutcomes,
      null => _allOptions,
    };
    final isStrictChoice = kind == AppChoice.intention || kind == AppChoice.outcome;
    final known = options.any(
      (item) => item.label == rawLabel && (prefix == null ? isStrictChoice : _sameChoiceGlyph(item, prefix)),
    );
    if (!known) return value;
    if (code == 'it' && keepDecoration) return value;
    final display = text(rawLabel);
    return keepDecoration && prefix != null ? prefix + display : display;
  }

  static final _emotionOptions = [
    for (final option in kEmotions) LabeledEmoji(option.label, option.emoji),
  ];
  static final _allOptions = [
    ..._emotionOptions,
    ...kExerciseTypes,
    ...kExerciseIntentions,
    ...kExerciseOutcomes,
  ];

  static final _decoration = RegExp(
    r'^\s*[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}][\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u200D\uFE0E\uFE0F]*\s*',
    unicode: true,
  );

  static bool _sameChoiceGlyph(LabeledEmoji option, String prefix) {
    final actual = _glyphKey(prefix);
    final expected = _glyphKey(option.emoji);
    if (actual == expected) return true;
    return option.label == 'Camminata' && (actual == '🚶' || actual == '🚶‍♀');
  }

  static String _glyphKey(String glyph) => glyph.trim().replaceAll(RegExp(r'[\uFE0E\uFE0F]'), '');

  /// Compares labels in a useful alphabetical order without changing text.
  int compareLabels(String a, String b) {
    final order = _sortKey(a).compareTo(_sortKey(b));
    return order != 0 ? order : a.toLowerCase().compareTo(b.toLowerCase());
  }

  String _sortKey(String input) {
    var text = input.toLowerCase();
    if (code == 'es') text = text.replaceAll('ñ', 'n\uF8FF');
    return text
        .replaceAll(RegExp('[àáâäãå]'), 'a')
        .replaceAll(RegExp('[èéêë]'), 'e')
        .replaceAll(RegExp('[ìíîï]'), 'i')
        .replaceAll(RegExp('[òóôöõ]'), 'o')
        .replaceAll(RegExp('[ùúûü]'), 'u')
        .replaceAll('ç', 'c')
        .replaceAll('ñ', 'n')
        .replaceAll('œ', 'oe')
        .replaceAll('æ', 'ae');
  }

  bool hasTranslation(String source) => _catalog.containsKey(source);

  String date(DateTime date, {String skeleton = 'MMMMEEEEd'}) {
    final formatter = DateFormat(skeleton, code);
    final result = formatter.format(date);
    return result.replaceFirstMapped(RegExp(r'^.'), (m) => m[0]!.toUpperCase());
  }

  String text(String source) {
    final index = switch (code) {
      'en' => 0,
      'es' => 1,
      'fr' => 2,
      _ => -1,
    };
    return index < 0 ? source : _catalog[source]?[index] ?? source;
  }
}

class _AppLocaleDelegate extends LocalizationsDelegate<AppLocale> {
  const _AppLocaleDelegate();

  @override
  bool isSupported(Locale locale) => AppLocale.supported.any(
        (supported) => supported.languageCode == locale.languageCode,
      );

  @override
  Future<AppLocale> load(Locale locale) => SynchronousFuture(AppLocale(locale.languageCode));

  @override
  bool shouldReload(_AppLocaleDelegate old) => false;
}

extension LocalizedContext on BuildContext {
  String tr(String source) => AppLocale.of(this).text(source);
}

const _catalog = <String, List<String>>{
  'Lingua dell’app': [
    'App language',
    'Idioma de la aplicación',
    'Langue de l’application',
  ],
  'Lingua del dispositivo': [
    'Device language',
    'Idioma del dispositivo',
    'Langue de l’appareil',
  ],
  'Attualmente:': ['Currently:', 'Actualmente:', 'Actuellement :'],
  'Pasto': ['Meal', 'Comida', 'Repas'],
  'Esercizio': ['Exercise', 'Ejercicio', 'Activité physique'],
  'Diario': ['Diary', 'Diario', 'Journal'],
  'PASTO': ['MEAL', 'COMIDA', 'REPAS'],
  'ESERCIZIO': ['EXERCISE', 'EJERCICIO', 'ACTIVITÉ'],
  'DIARIO': ['DIARY', 'DIARIO', 'JOURNAL'],
  'Prima': ['Before', 'Antes', 'Avant'],
  'Dopo': ['After', 'Después', 'Après'],
  'PRIMA': ['BEFORE', 'ANTES', 'AVANT'],
  'DOPO': ['AFTER', 'DESPUÉS', 'APRÈS'],
  'Salva': ['Save', 'Guardar', 'Enregistrer'],
  'Salva modifiche': [
    'Save changes',
    'Guardar cambios',
    'Enregistrer les modifications',
  ],
  'Modifica': ['Edit', 'Editar', 'Modifier'],
  'Elimina': ['Delete', 'Eliminar', 'Supprimer'],
  'Scarta': ['Discard', 'Descartar', 'Abandonner'],
  'Annulla': ['Cancel', 'Cancelar', 'Annuler'],
  'Continua': ['Continue', 'Continuar', 'Continuer'],
  'Aggiungi': ['Add', 'Añadir', 'Ajouter'],
  'Indietro': ['Back', 'Atrás', 'Retour'],
  'Avanti': ['Next', 'Siguiente', 'Suivant'],
  'Esci': ['Exit', 'Salir', 'Quitter'],
  'Cambia': ['Change', 'Cambiar', 'Modifier'],
  'Chiudi': ['Close', 'Cerrar', 'Fermer'],
  'Data': ['Date', 'Fecha', 'Date'],
  'Ora': ['Time', 'Hora', 'Heure'],
  'Cambia data/ora': [
    'Change date/time',
    'Cambiar fecha/hora',
    'Modifier la date et l’heure',
  ],
  'Salva e continua dopo': [
    'Save and continue later',
    'Guardar y continuar después',
    'Enregistrer et reprendre plus tard',
  ],
  'Scarta bozza': [
    'Discard draft',
    'Descartar borrador',
    'Abandonner le brouillon',
  ],
  'Scartare questa bozza?': [
    'Discard this draft?',
    '¿Descartar este borrador?',
    'Abandonner ce brouillon ?',
  ],
  'I dati di questa registrazione andranno persi. Il Diario non cambia.': [
    'This entry will be lost. Your diary won’t change.',
    'Se perderán los datos de este registro. Tu diario no cambiará.',
    'Cette saisie sera perdue. Ton journal ne changera pas.',
  ],
  'Impossibile scartare la bozza.': [
    'Could not discard the draft.',
    'No se pudo descartar el borrador.',
    'Impossible d’abandonner le brouillon.',
  ],
  'Non so ancora': [
    'I don’t know yet',
    'Aún no lo sé',
    'Je ne sais pas encore',
  ],
  'Non indicata': ['Not specified', 'Sin indicar', 'Non renseignée'],
  'Altra emozione': ['Other emotion', 'Otra emoción', 'Autre émotion'],
  'Altro esercizio': ['Other exercise', 'Otro ejercicio', 'Autre activité'],
  'Scrivi qui…': ['Write here…', 'Escribe aquí…', 'Écris ici…'],
  'Suggerimento': ['Suggestion', 'Sugerencia', 'Suggestion'],
  'Suggerimento: ': ['Suggestion: ', 'Sugerencia: ', 'Suggestion : '],
  'Scrivi solo quello che ti va. Puoi lasciare il resto vuoto.': [
    'Write only what feels right. You can leave the rest blank.',
    'Escribe solo lo que quieras. Puedes dejar el resto en blanco.',
    'Écris seulement ce dont tu as envie. Tu peux laisser le reste vide.',
  ],
  'Scegli l’emozione che senti più vicina in questo momento.': [
    'Choose the emotion that feels closest right now.',
    'Elige la emoción que más se acerque a lo que sientes ahora.',
    'Choisis l’émotion qui correspond le mieux à ce que tu ressens maintenant.',
  ],
  'Se ti va, scegli l’emozione che senti più vicina.': [
    'If you like, choose the emotion that feels closest.',
    'Si quieres, elige la emoción que más se acerque a lo que sientes.',
    'Si tu en as envie, choisis l’émotion qui te semble la plus proche.',
  ],
  'Se ti va, scegli l’emozione che senti ora.': [
    'If you like, choose the emotion you’re feeling now.',
    'Si quieres, elige la emoción que sientes ahora.',
    'Si tu en as envie, choisis l’émotion que tu ressens maintenant.',
  ],
  'Se ti va, scegli l’emozione che senti adesso.': [
    'If you like, choose the emotion you’re feeling now.',
    'Si quieres, elige la emoción que sientes ahora.',
    'Si tu en as envie, choisis l’émotion que tu ressens maintenant.',
  ],
  'Mangia, senti e\nannota': [
    'Eat, feel and\nmake a note',
    'Come, siente y\nanota',
    'Mange, ressens\net note',
  ],
  'Muoviti, senti e annota': [
    'Move, notice and jot it down',
    'Muévete, siente y anota',
    'Bouge, ressens et note',
  ],
  'Aggiungi qualcosa prima di salvare nel Diario.': [
    'Add something before saving to the diary.',
    'Añade algo antes de guardarlo en el diario.',
    'Ajoute quelque chose avant de l’enregistrer dans le journal.',
  ],
  'Impossibile salvare la bozza. Riprova.': [
    'Couldn’t save the draft. Try again.',
    'No se pudo guardar el borrador. Inténtalo de nuevo.',
    'Impossible d’enregistrer le brouillon. Réessaie.',
  ],
  'Attività, emozioni\ne pensieri': [
    'Activities, emotions\nand thoughts',
    'Actividades, emociones\ny pensamientos',
    'Activités, émotions\net pensées',
  ],
  'Un momento per ascoltarti': [
    'A moment to listen to yourself',
    'Un momento para escucharte',
    'Un moment pour t’écouter',
  ],
  'Ascolta il tuo corpo, segui le tue emozioni': [
    'Listen to your body and notice your emotions',
    'Escucha tu cuerpo, observa tus emociones',
    'Écoute ton corps, observe tes émotions',
  ],
  'Informativa sulla privacy': [
    'Privacy policy',
    'Política de privacidad',
    'Politique de confidentialité',
  ],
  'Impossibile aprire l’informativa. Riprova.': [
    'Could not open the privacy policy. Try again.',
    'No se pudo abrir la política de privacidad. Inténtalo de nuevo.',
    'Impossible d’ouvrir la politique de confidentialité. Réessaie.',
  ],
  'Tipo di pasto': ['Meal type', 'Tipo de comida', 'Type de repas'],
  'Nuovo pasto principale': ['New meal', 'Nueva comida', 'Nouveau repas'],
  'Modifica pasto': ['Edit meal', 'Editar comida', 'Modifier le repas'],
  'Prenditi un momento per ascoltarti': [
    'Take a moment to listen to yourself',
    'Tómate un momento para escucharte',
    'Prends un moment pour t’écouter',
  ],
  'Come mi sento prima di mangiare?': [
    'How do I feel before eating?',
    '¿Cómo me siento antes de comer?',
    'Comment je me sens avant de manger ?',
  ],
  'Racconta il momento prima di mangiare.': [
    'Describe the moment before you eat.',
    'Describe el momento antes de comer.',
    'Décris le moment avant de manger.',
  ],
  'Dove sono?': ['Where am I?', '¿Dónde estoy?', 'Où suis-je ?'],
  'Con chi sono?': [
    'Who am I with?',
    '¿Con quién estoy?',
    'Avec qui suis-je ?',
  ],
  'Che sensazioni fisiche noto?': [
    'What sensations do I notice in my body?',
    '¿Qué sensaciones noto en mi cuerpo?',
    'Quelles sensations je remarque dans mon corps ?',
  ],
  'Che emozione sento?': [
    'What emotion am I feeling?',
    '¿Qué emoción siento?',
    'Quelle émotion je ressens ?',
  ],
  'Che emozione sento adesso?': [
    'What emotion am I feeling now?',
    '¿Qué emoción siento ahora?',
    'Quelle émotion je ressens maintenant ?',
  ],
  'Se ti va, nota un sapore o una consistenza.': [
    'If you like, notice a flavor or texture.',
    'Si quieres, fíjate en un sabor o una textura.',
    'Si tu veux, remarque une saveur ou une texture.',
  ],
  'Aggiungi una riflessione sull’emozione': [
    'Add a reflection on this emotion',
    'Añadir una reflexión sobre esta emoción',
    'Ajouter une réflexion sur cette émotion',
  ],
  'Riflessione sull’emozione': [
    'Reflection on this emotion',
    'Reflexión sobre esta emoción',
    'Réflexion sur cette émotion',
  ],
  'Intensità e accoglienza': [
    'Intensity and making room',
    'Intensidad y acogida',
    'Intensité et accueil',
  ],
  'L’intensità indica quanto forte senti un’emozione. L’accoglienza riguarda quanto ti è facile fare spazio a ciò che provi, senza doverlo cambiare. Accogliere un’emozione non significa necessariamente apprezzarla. Non c’è una risposta giusta o sbagliata. Puoi anche non rispondere.': [
    'Intensity means how strongly you feel an emotion. Making room for it means noticing what you feel without having to change it. Making room for an emotion does not mean you have to like it. There is no right or wrong answer, and you can skip the question.',
    'La intensidad indica con qué fuerza sientes una emoción. Acogerla significa hacer espacio para lo que sientes sin tener que cambiarlo. Acoger una emoción no significa que tenga que gustarte. No hay respuestas correctas o incorrectas. También puedes dejar la pregunta sin responder.',
    'L’intensité indique à quel point tu ressens une émotion. L’accueillir, c’est faire une place à ce que tu ressens sans avoir à le changer. Accueillir une émotion ne veut pas dire que tu dois l’apprécier. Il n’y a pas de bonne ni de mauvaise réponse. Tu peux aussi ne pas répondre.',
  ],
  'Come accogli questa emozione in questo momento?': [
    'How does it feel to make room for this emotion right now?',
    '¿Cómo acoges esta emoción en este momento?',
    'Comment accueilles-tu cette émotion en ce moment ?',
  ],
  'La accolgo facilmente': ['It feels easy', 'Me resulta fácil acogerla', 'Je l’accueille facilement'],
  'Non è né facile né difficile accoglierla': [
    'It feels neither easy nor difficult',
    'No me resulta ni fácil ni difícil acogerla',
    'Ce n’est ni facile ni difficile de l’accueillir'
  ],
  'Faccio fatica ad accoglierla': ['It feels hard', 'Me cuesta acogerla', 'J’ai du mal à l’accueillir'],
  'Accoglienza': ['Making room for the emotion', 'Cómo acojo la emoción', 'Accueil de l’émotion'],
  'Facoltativa': ['Optional', 'Opcional', 'Facultatif'],
  'Emozione prima': ['Emotion before', 'Emoción antes', 'Émotion avant'],
  'Emozione dopo': ['Emotion after', 'Emoción después', 'Émotion après'],
  'Quanto è forte quest’emozione': [
    'How strong is this emotion',
    'Qué tan intensa es esta emoción',
    'Quelle est l’intensité de cette émotion',
  ],
  'Che pensiero noto?': [
    'What thought do I notice?',
    '¿Qué pensamiento noto?',
    'Quelle pensée est-ce que je remarque ?',
  ],
  'Che pensiero noto adesso?': [
    'What thought do I notice now?',
    '¿Qué pensamiento noto ahora?',
    'Quelle pensée est-ce que je remarque maintenant ?',
  ],
  'Data del pasto': ['Meal date', 'Fecha de la comida', 'Date du repas'],
  'Inserisci l’ora di inizio del pasto': [
    'Enter the meal start time',
    'Indica la hora de inicio de la comida',
    'Indique l’heure de début du repas',
  ],
  'Registra il momento del pasto.': [
    'Record the meal.',
    'Registra el momento de la comida.',
    'Note le moment du repas.',
  ],
  'Inizio': ['Start', 'Inicio', 'Début'],
  'Fine': ['End', 'Fin', 'Fin'],
  'Fine (facoltativa)': [
    'End (optional)',
    'Fin (opcional)',
    'Fin (facultative)',
  ],
  'Rimuovi ora di fine': [
    'Remove end time',
    'Quitar la hora de fin',
    'Supprimer l’heure de fin',
  ],
  'Cosa mangio': ['What I’m eating', 'Qué como', 'Ce que je mange'],
  'Descrivi il pasto...': [
    'Describe the meal…',
    'Describe la comida…',
    'Décris le repas…',
  ],
  'Come mi sento dopo il pasto?': [
    'How do I feel after the meal?',
    '¿Cómo me siento después de la comida?',
    'Comment je me sens après le repas ?',
  ],
  'Osserva come stai dopo aver mangiato.': [
    'Notice how you feel after eating.',
    'Observa cómo te sientes después de comer.',
    'Observe comment tu te sens après avoir mangé.',
  ],
  'Scegli esercizio': [
    'Choose an exercise',
    'Elige un ejercicio',
    'Choisir une activité',
  ],
  'Data dell\'esercizio': [
    'Exercise date',
    'Fecha del ejercicio',
    'Date de l’activité',
  ],
  'Tipo di esercizio': [
    'Exercise type',
    'Tipo de ejercicio',
    'Type d’activité',
  ],
  'Scegli il movimento che descrive meglio quello che hai fatto.': [
    'Choose the activity that best describes what you did.',
    'Elige la actividad que mejor describa lo que hiciste.',
    'Choisis l’activité qui décrit le mieux ce que tu as fait.',
  ],
  'Prima dell’esercizio': [
    'Before exercising',
    'Antes del ejercicio',
    'Avant l’activité',
  ],
  'Dopo l’esercizio': [
    'After exercising',
    'Después del ejercicio',
    'Après l’activité',
  ],
  'Osserva perché vuoi muoverti e come ti senti.': [
    'Notice why you want to move and how you feel.',
    'Observa por qué quieres moverte y cómo te sientes.',
    'Observe pourquoi tu as envie de bouger et comment tu te sens.',
  ],
  'Che movimento hai fatto e per quanto tempo?': [
    'How did you move, and for how long?',
    '¿Qué actividad hiciste y durante cuánto tiempo?',
    'Quelle activité as-tu faite et pendant combien de temps ?',
  ],
  'Tipo di movimento': [
    'Type of activity',
    'Tipo de actividad',
    'Type d’activité',
  ],
  'Osserva cosa è cambiato dopo il movimento.': [
    'Notice what has changed after moving.',
    'Observa qué ha cambiado después de moverte.',
    'Observe ce qui a changé après avoir bougé.',
  ],
  'Nuovo esercizio': ['New exercise', 'Nuevo ejercicio', 'Nouvelle activité'],
  'Modifica esercizio': [
    'Edit exercise',
    'Editar ejercicio',
    'Modifier l’activité',
  ],
  'Registra movimento, emozioni e sensazioni': [
    'Record movement, emotions and sensations',
    'Registra movimiento, emociones y sensaciones',
    'Note tes activités, tes émotions et tes sensations',
  ],
  'Rileggi i tuoi momenti con calma': [
    'Look back at your own pace',
    'Relee tus momentos con calma',
    'Relis tes moments à ton rythme',
  ],
  'Nessuna registrazione': [
    'No entries yet',
    'Aún no hay registros',
    'Aucune entrée pour le moment',
  ],
  'Quando salverai un pasto o un esercizio, lo ritroverai qui organizzato per settimane e giorni.': [
    'Saved meals and exercise will appear here, grouped by week and day.',
    'Cuando guardes una comida o un ejercicio, aparecerá aquí, por semana y día.',
    'Les repas et activités enregistrés apparaîtront ici, par semaine et par jour.',
  ],
  'Esporta settimana in PDF': [
    'Export week as PDF',
    'Exportar semana en PDF',
    'Exporter la semaine en PDF',
  ],
  'Alimenti e attività': [
    'Food and activity',
    'Alimentos y actividad',
    'Aliments et activités',
  ],
  'Cosa hai mangiato e tipo e durata dell’attività. Senza pensieri o emozioni.': [
    'What you ate and the type and duration of each activity. No thoughts or emotions.',
    'Qué comiste y el tipo y duración de la actividad. Sin pensamientos ni emociones.',
    'Ce que tu as mangé, le type et la durée de l’activité. Sans pensées ni émotions.',
  ],
  'Diario completo': ['Full diary', 'Diario completo', 'Journal complet'],
  'Include anche pensieri, emozioni ed esercizi.': [
    'Also includes thoughts, emotions and exercise.',
    'Incluye también pensamientos, emociones y ejercicio.',
    'Inclut aussi tes pensées, tes émotions et tes activités.',
  ],
  'Non ci sono alimenti o attività da esportare questa settimana.': [
    'There’s no food or activity to export this week.',
    'No hay alimentos ni actividad que exportar esta semana.',
    'Il n’y a aucun aliment ni aucune activité à exporter cette semaine.',
  ],
  'Errore durante la creazione del PDF': [
    'Could not create the PDF',
    'No se pudo crear el PDF',
    'Impossible de créer le PDF',
  ],
  'Solo questo evento sarà eliminato dal Diario.': [
    'Only this entry will be deleted from your diary.',
    'Solo se eliminará este registro del diario.',
    'Seule cette entrée sera supprimée du journal.',
  ],
  'Impossibile eliminare questo evento.': [
    'Could not delete this entry.',
    'No se pudo eliminar este registro.',
    'Impossible de supprimer cette entrée.',
  ],
  'Modifiche salvate': [
    'Changes saved',
    'Cambios guardados',
    'Modifications enregistrées',
  ],
  'Dettaglio evento': [
    'Entry details',
    'Detalles del registro',
    'Détails de l’entrée',
  ],
  'Qui trovi tutte le informazioni salvate': [
    'All saved details are here',
    'Aquí están todos los datos guardados',
    'Retrouve ici toutes les informations enregistrées',
  ],
  'Eliminare questo pasto?': [
    'Delete this meal?',
    '¿Eliminar esta comida?',
    'Supprimer ce repas ?',
  ],
  'Eliminare questo esercizio?': [
    'Delete this exercise?',
    '¿Eliminar este ejercicio?',
    'Supprimer cette activité ?',
  ],
  'Emozioni annotate': [
    'Emotions you noted',
    'Emociones anotadas',
    'Émotions notées',
  ],
  'Prima e dopo i pasti e gli esercizi': [
    'Before and after meals and exercise',
    'Antes y después de las comidas y del ejercicio',
    'Avant et après les repas et les activités',
  ],
  'Sono le emozioni che hai annotato, non un bilancio della settimana.': [
    'These are the emotions you noted, not an assessment of your week.',
    'Son las emociones que anotaste, no un balance de la semana.',
    'Ce sont les émotions que tu as notées, pas un bilan de ta semaine.',
  ],
  'Durata': ['Duration', 'Duración', 'Durée'],
  'Perché': ['Why', 'Por qué', 'Pourquoi'],
  'Emozione': ['Emotion', 'Emoción', 'Émotion'],
  'Intensità emotiva': [
    'Emotional intensity',
    'Intensidad emocional',
    'Intensité de l’émotion',
  ],
  'Pensiero': ['Thought', 'Pensamiento', 'Pensée'],
  'Esito': ['How it went', 'Cómo fue', 'Comment ça s’est passé'],
  'Sensazioni': ['Sensations', 'Sensaciones', 'Sensations'],
  'Orario': ['Time', 'Hora', 'Heure'],
  'Dove': ['Where', 'Dónde', 'Où'],
  'Con chi': ['With whom', 'Con quién', 'Avec qui'],
  'Cosa mangiato': ['What I ate', 'Qué comí', 'Ce que j’ai mangé'],
  'Voce delle': ['Entry time', 'Hora del registro', 'Heure de la saisie'],
  'Nessun evento in questa settimana.': [
    'No entries this week.',
    'No hay registros esta semana.',
    'Aucune entrée cette semaine.',
  ],
  'Alimenti': ['Food', 'Alimentos', 'Aliments'],
  'Attività': ['Activity', 'Actividad', 'Activité'],
  'Nessun alimento o attività annotati.': [
    'No food or activity recorded.',
    'No se anotaron alimentos ni actividades.',
    'Aucun aliment ni aucune activité notés.',
  ],
  'CIBO': ['FOOD', 'COMIDA', 'ALIMENTS'],
  'DOVE': ['WHERE', 'DÓNDE', 'OÙ'],
  'CON CHI': ['WITH WHOM', 'CON QUIÉN', 'AVEC QUI'],
  'SENSAZIONI': ['SENSATIONS', 'SENSACIONES', 'SENSATIONS'],
  'PERCHÉ': ['WHY', 'POR QUÉ', 'POURQUOI'],
  'ESITO': ['HOW IT WENT', 'CÓMO FUE', 'APRÈS L’EFFORT'],
  'EVENTO': ['ENTRY', 'REGISTRO', 'ENTRÉE'],
  'Pasto registrato': [
    'Meal recorded',
    'Comida registrada',
    'Repas enregistré',
  ],
  'Esercizio registrato': [
    'Exercise recorded',
    'Ejercicio registrado',
    'Activité enregistrée',
  ],
  'Colazione': ['Breakfast', 'Desayuno', 'Petit-déjeuner'],
  'Spuntino': ['Snack', 'Refrigerio', 'En-cas'],
  'Pranzo': ['Lunch', 'Almuerzo', 'Déjeuner'],
  'Merenda': ['Afternoon snack', 'Merienda', 'Goûter'],
  'Cena': ['Dinner', 'Cena', 'Dîner'],
  'Fame d\'amore': ['Longing for love', 'Hambre de afecto', 'Besoin d’amour'],
  'Gioia': ['Joy', 'Alegría', 'Joie'],
  'Tristezza': ['Sadness', 'Tristeza', 'Tristesse'],
  'Rabbia': ['Anger', 'Ira', 'Colère'],
  'Paura': ['Fear', 'Miedo', 'Peur'],
  'Ansia': ['Anxiety', 'Ansiedad', 'Anxiété'],
  'Disgusto': ['Disgust', 'Asco', 'Dégoût'],
  'Sorpresa': ['Surprise', 'Sorpresa', 'Surprise'],
  'Orgoglio': ['Pride', 'Orgullo', 'Fierté'],
  'Imbarazzo / Vergogna': [
    'Embarrassment / Shame',
    'Incomodidad / Vergüenza',
    'Gêne / Honte',
  ],
  'Invidia / Gelosia': [
    'Envy / Jealousy',
    'Envidia / Celos',
    'Envie / Jalousie',
  ],
  'Noia': ['Boredom', 'Aburrimiento', 'Ennui'],
  'Nostalgia': ['Nostalgia', 'Nostalgia', 'Nostalgie'],
  'Colpa / Rimorso': [
    'Guilt / Regret',
    'Culpa / Remordimiento',
    'Culpabilité / Remords',
  ],
  'Frustrazione': ['Frustration', 'Frustración', 'Frustration'],
  'Solitudine': ['Loneliness', 'Soledad', 'Solitude'],
  'Apatia': ['Apathy', 'Apatía', 'Apathie'],
  'Vuoto': ['Emptiness', 'Vacío', 'Vide'],
  'Calma': ['Calm', 'Calma', 'Calme'],
  'Camminata': ['Walking', 'Caminata', 'Marche'],
  'Corsa / Running': ['Running', 'Correr', 'Course à pied'],
  'Bici': ['Cycling', 'Bicicleta', 'Vélo'],
  'Palestra / Pesi': [
    'Gym / Weights',
    'Gimnasio / Pesas',
    'Salle / Musculation',
  ],
  'Stretching / Mobilità': [
    'Stretching / Mobility',
    'Estiramientos / Movilidad',
    'Étirements / Mobilité',
  ],
  'Yoga / Pilates': ['Yoga / Pilates', 'Yoga / Pilates', 'Yoga / Pilates'],
  'Nuoto': ['Swimming', 'Natación', 'Natation'],
  'Trekking / Camminata lunga': [
    'Hiking / Long walk',
    'Senderismo / Caminata larga',
    'Randonnée / Longue marche',
  ],
  'Sport di squadra': ['Team sport', 'Deporte de equipo', 'Sport d’équipe'],
  'Allenamento a casa': [
    'Home workout',
    'Entrenamiento en casa',
    'Entraînement à la maison',
  ],
  'Benessere / Energia': [
    'Well-being / Energy',
    'Bienestar / Energía',
    'Bien-être / Énergie',
  ],
  'Gestire emozioni / Stress': [
    'Managing emotions / Stress',
    'Gestionar emociones / Estrés',
    'Gérer les émotions / Le stress',
  ],
  'Bruciare / Rimediare al cibo': [
    'Burning off / Making up for food',
    'Quemar / Compensar lo comido',
    'Brûler / Compenser ce que j’ai mangé',
  ],
  'Controllo / Punizione': [
    'Control / Punishment',
    'Control / Castigo',
    'Contrôle / Punition',
  ],
  'Più libero / leggero': [
    'Freer / Lighter',
    'Con más libertad / Ligereza',
    'Plus libre / Léger',
  ],
  'Uguale': ['The same', 'Igual', 'Pareil'],
  'Più in colpa / più rigido': [
    'More guilt / More rigidity',
    'Más culpa / Más rigidez',
    'Plus de culpabilité / De rigidité',
  ],
  'Ansia peggiorata / urgenza': [
    'More anxiety / Urgency',
    'Más ansiedad / Urgencia',
    'Plus d’anxiété / D’urgence',
  ],
  'Permesso notifiche non concesso. Puoi abilitarlo dalle impostazioni del telefono.': [
    'Notifications aren’t allowed. You can enable them in your phone settings.',
    'No se han permitido las notificaciones. Puedes activarlas en los ajustes del teléfono.',
    'Les notifications ne sont pas autorisées. Tu peux les activer dans les réglages de ton téléphone.',
  ],
  'Promemoria settimanali': [
    'Weekly reminders',
    'Recordatorios semanales',
    'Rappels hebdomadaires',
  ],
  'Ricevi 3 notifiche casuali a settimana per fermarti un momento e ascoltarti.': [
    'Get 3 reminders at different times each week to pause and check in with yourself.',
    'Recibe 3 avisos en distintos momentos de la semana para hacer una pausa y escucharte.',
    'Reçois 3 rappels à différents moments de la semaine pour faire une pause et t’écouter.',
  ],
  'SETTIMANA': ['WEEK', 'SEMANA', 'SEMAINE'],
  'giorno': ['day', 'día', 'jour'],
  'giorni': ['days', 'días', 'jours'],
  'evento': ['entry', 'registro', 'entrée'],
  'eventi': ['entries', 'registros', 'entrées'],
  'Esporta': ['Export', 'Exportar', 'Exporter'],
  'Condividi': ['Share', 'Compartir', 'Partager'],
  'Facoltativo': ['Optional', 'Opcional', 'Facultatif'],
  'Pensiero prima': ['Thought before', 'Pensamiento antes', 'Pensée avant'],
  'Pensiero dopo': ['Thought after', 'Pensamiento después', 'Pensée après'],
  'Promemoria': ['Reminders', 'Recordatorios', 'Rappels'],
  'Errore nel salvataggio': [
    'Could not save',
    'No se pudo guardar',
    'Impossible d’enregistrer',
  ],
  'Promemoria Mi Ascolto': [
    'Mi Ascolto reminders',
    'Recordatorios de Mi Ascolto',
    'Rappels Mi Ascolto',
  ],
  'Promemoria casuali per prendersi un momento per sé.': [
    'Occasional reminders to take a moment for yourself.',
    'Avisos ocasionales para tomarte un momento para ti.',
    'Des rappels occasionnels pour prendre un moment pour toi.',
  ],
  'Come mi sento oggi?': [
    'How do I feel today?',
    '¿Cómo me siento hoy?',
    'Comment je me sens aujourd’hui ?',
  ],
  'Mi fermo un attimo?': [
    'Can I pause for a moment?',
    '¿Puedo parar un momento?',
    'Et si je faisais une pause ?',
  ],
  'Va bene anche rallentare.': [
    'It’s okay to slow down.',
    'También está bien bajar el ritmo.',
    'C’est aussi bien de ralentir.',
  ],
  'Non devo capire tutto subito.': [
    'I don’t have to understand everything right away.',
    'No tengo que entenderlo todo de inmediato.',
    'Je n’ai pas besoin de tout comprendre tout de suite.',
  ],
  'Posso prendermi un momento per me.': [
    'I can take a moment for myself.',
    'Puedo tomarme un momento para mí.',
    'Je peux prendre un moment pour moi.',
  ],
  'Come sto in questo momento?': [
    'How am I doing right now?',
    '¿Cómo estoy en este momento?',
    'Comment je vais en ce moment ?',
  ],
  'Come mi sento adesso?': [
    'How do I feel right now?',
    '¿Cómo me siento ahora?',
    'Comment je me sens maintenant ?',
  ],
  'Posso rallentare un attimo?': [
    'Can I slow down for a moment?',
    '¿Puedo bajar el ritmo un momento?',
    'Puis-je ralentir un instant ?',
  ],
  'Mi prendo un piccolo spazio per me.': [
    'I’m making a little space for myself.',
    'Me hago un pequeño espacio para mí.',
    'Je me fais un peu de place.',
  ],
  'Mi fermo solo per un momento.': [
    'I’m pausing just for a moment.',
    'Me detengo solo un momento.',
    'Je m’arrête un instant.',
  ],
  'Un pensiero per te': [
    'A thought for you',
    'Un pensamiento para ti',
    'Une pensée pour toi',
  ],
  'Momento di ascolto': [
    'A moment to listen',
    'Un momento para escucharte',
    'Un moment d’écoute',
  ],
  'Promemoria gentile': [
    'A gentle reminder',
    'Un recordatorio amable',
    'Un rappel en douceur',
  ],
  'Nota leggera': ['A little note', 'Una pequeña nota', 'Un petit mot'],
  'Piccolo spazio': ['A little space', 'Un pequeño espacio', 'Un petit espace'],
  'Tempo per sentire': [
    'Time to feel',
    'Tiempo para sentir',
    'Un temps pour ressentir',
  ],
  'Una domanda semplice': [
    'A simple question',
    'Una pregunta sencilla',
    'Une question simple',
  ],
  'Pausa tranquilla': [
    'A quiet pause',
    'Una pausa tranquila',
    'Une pause tranquille',
  ],
  'Ascolto del giorno': [
    'Today’s check-in',
    'Una pausa para hoy',
    'Le moment d’écoute du jour',
  ],
  'Solo per te': ['Just for you', 'Solo para ti', 'Rien que pour toi'],
  'Che cosa senti in questo momento?': [
    'What do you notice right now?',
    '¿Qué sientes en este momento?',
    'Qu’est-ce que tu ressens en ce moment ?'
  ],
  'Se ti va, nota come ti senti prima di iniziare.': [
    'If you like, notice how you feel before you begin.',
    'Si quieres, observa cómo te sientes antes de empezar.',
    'Si tu veux, remarque comment tu te sens avant de commencer.'
  ],
  'Un respiro. Che emozione c’è adesso?': [
    'Take a breath. What emotion is here now?',
    'Respira. ¿Qué emoción hay ahora?',
    'Respire. Quelle émotion est là maintenant ?',
  ],
  'Porta l’attenzione al corpo. Cosa senti ora?': [
    'Pay attention to your body. What do you feel now?',
    'Presta atención a tu cuerpo. ¿Qué sientes ahora?',
    'Porte ton attention sur ton corps. Que ressens-tu ?',
  ],
  'Nota il respiro per qualche secondo, senza modificarlo.': [
    'Notice your breathing for a few seconds without changing it.',
    'Observa tu respiración unos segundos, sin cambiarla.',
    'Observe ta respiration quelques secondes, sans la modifier.',
  ],
  'C’è una zona del corpo più attiva o più rilassata?': [
    'Does any part of your body feel more active or more relaxed?',
    '¿Hay una parte de tu cuerpo más activa o más relajada?',
    'Une partie de ton corps est-elle plus active ou plus détendue ?',
  ],
  'Osserva i pensieri che arrivano. Non seguirli, lasciali passare.': [
    'Notice the thoughts that arise. Let them pass without following them.',
    'Observa los pensamientos que llegan. No los sigas, déjalos pasar.',
    'Observe les pensées qui arrivent. Ne les suis pas, laisse-les passer.',
  ],
  'Rimani presente 10 secondi. Solo questo momento.': [
    'Be here for 10 seconds. Just this moment.',
    'Quédate presente 10 segundos. Solo este momento.',
    'Reste présent·e 10 secondes. Rien que cet instant.',
  ],
  'C’è qualcosa che vorresti ascoltare di te?': [
    'Is there anything in yourself you’d like to listen to?',
    '¿Hay algo de ti que quieras escuchar?',
    'Y a-t-il quelque chose en toi que tu aimerais écouter ?'
  ],
  'Com’è questo momento per te?': ['What is this moment like for you?', '¿Cómo es este momento para ti?', 'Comment vis-tu ce moment ?'],
  'Se ti va, prenditi un momento prima del pasto.': [
    'If you like, take a moment before the meal.',
    'Si quieres, tómate un momento antes de comer.',
    'Si tu veux, prends un instant avant le repas.'
  ],
  'Ora fermati 10 secondi: com’è il tuo corpo adesso?': [
    'Pause for 10 seconds: how does your body feel now?',
    'Para 10 segundos: ¿cómo sientes tu cuerpo ahora?',
    'Arrête-toi 10 secondes : comment sens-tu ton corps maintenant ?',
  ],
  'Niente giudizi: nota solo cos’è cambiato dentro di te.': [
    'No judgment: just notice what has changed inside you.',
    'Sin juzgar: solo observa qué ha cambiado dentro de ti.',
    'Sans juger : observe simplement ce qui a changé en toi.',
  ],
  'Se potessi dirti una frase gentile, quale sarebbe?': [
    'If you could tell yourself something kind, what would it be?',
    'Si pudieras decirte algo amable, ¿qué sería?',
    'Si tu pouvais te dire quelque chose de bienveillant, que serait-ce ?',
  ],
  'Come ti senti dopo il pasto?': [
    'How do you feel after the meal?',
    '¿Cómo te sientes después de comer?',
    'Comment te sens-tu après le repas ?'
  ],
  'Porta l’attenzione al respiro. Inspira lento, espira lento.': [
    'Pay attention to your breath. Breathe slowly in and out.',
    'Presta atención a la respiración. Inhala y exhala despacio.',
    'Porte ton attention sur ta respiration. Inspire et expire lentement.',
  ],
  'Nota il corpo senza cambiare nulla. Solo osserva.': [
    'Notice your body without changing anything. Just observe.',
    'Observa tu cuerpo sin cambiar nada. Solo observa.',
    'Remarque ce que tu ressens dans ton corps sans rien changer. Observe, simplement.',
  ],
  'C’è tensione o rilassamento da qualche parte?': [
    'Do you feel tension or relaxation anywhere?',
    '¿Notas tensión o relajación en alguna parte?',
    'Sens-tu de la tension ou de la détente quelque part ?',
  ],
  'Resta qui 10 secondi. Solo presenza.': [
    'Stay here for 10 seconds. Just be present.',
    'Quédate aquí 10 segundos. Solo mantente presente.',
    'Reste ici 10 secondes. Sois simplement là.',
  ],
  'C’è qualcosa del pasto che ti è rimasto in mente?': [
    'Has anything about the meal stayed with you?',
    '¿Hay algo de la comida que te haya quedado en mente?',
    'Quelque chose du repas t’est-il resté en tête ?'
  ],
  'Ora che hai mangiato, cosa senti davvero?': [
    'Now that you’ve eaten, what do you really feel?',
    'Ahora que ya comiste, ¿qué sientes de verdad?',
    'Maintenant que tu as mangé, que ressens-tu vraiment ?',
  ],
  'Se questo momento avesse una voce, cosa direbbe?': [
    'If this moment had a voice, what would it say?',
    'Si este momento tuviera voz, ¿qué diría?',
    'Si ce moment avait une voix, que dirait-elle ?',
  ],
  'Se vuoi, nota quello che senti, senza doverlo spiegare.': [
    'If you want, notice how you feel without having to explain it.',
    'Si quieres, observa lo que sientes sin tener que explicarlo.',
    'Si tu veux, remarque ce que tu ressens, sans avoir à l’expliquer.'
  ],
  'Che cosa ti viene in mente prima di muoverti?': [
    'What comes to mind before you start moving?',
    '¿Qué se te viene a la mente antes de moverte?',
    'Qu’est-ce qui te vient à l’esprit avant de bouger ?'
  ],
  'Ascolta il corpo: ora di cosa ha bisogno?': [
    'Listen to your body. What does it need now?',
    'Escucha tu cuerpo. ¿Qué necesita ahora?',
    'Écoute ton corps. De quoi a-t-il besoin maintenant ?',
  ],
  'Se ti va, nota come ti senti all’idea di muoverti.': [
    'If you like, notice how you feel about moving.',
    'Si quieres, observa cómo te sientes al pensar en moverte.',
    'Si tu veux, remarque ce que tu ressens à l’idée de bouger.'
  ],
  'Porta l’attenzione al corpo. Com’è ora?': [
    'Bring your attention to your body. How does it feel now?',
    'Presta atención a tu cuerpo. ¿Cómo lo sientes ahora?',
    'Porte ton attention sur ton corps. Comment le sens-tu maintenant ?',
  ],
  'Fai un respiro lento. Entra nel movimento con calma.': [
    'Take a slow breath. Ease into movement.',
    'Respira despacio. Empieza a moverte con calma.',
    'Respire lentement. Commence à bouger en douceur.',
  ],
  'Nota il tuo livello di energia, senza giudicarlo.': [
    'Notice your energy level without judging it.',
    'Observa tu nivel de energía sin juzgarlo.',
    'Observe ton niveau d’énergie sans le juger.',
  ],
  'Ascolta il corpo prima di chiedergli qualcosa.': [
    'Listen to your body before asking anything of it.',
    'Escucha a tu cuerpo antes de pedirle algo.',
    'Écoute ton corps avant de lui demander quelque chose.',
  ],
  'Inizia con presenza, non con fretta.': [
    'Start with awareness, not in a hurry.',
    'Empieza con atención, no con prisa.',
    'Commence en étant présent·e, sans te presser.',
  ],
  'Perché vuoi muoverti proprio adesso?': [
    'Why do you want to move right now?',
    '¿Por qué quieres moverte justo ahora?',
    'Pourquoi as-tu envie de bouger maintenant ?',
  ],
  'Di cosa ha bisogno davvero il tuo corpo ora?': [
    'What does your body really need now?',
    '¿Qué necesita de verdad tu cuerpo ahora?',
    'De quoi ton corps a-t-il vraiment besoin maintenant ?',
  ],
  'Che intenzione vuoi portare in questo tempo?': [
    'What intention would you like to bring to this time?',
    '¿Con qué intención quieres tomar este momento?',
    'Quelle intention veux-tu donner à ce moment ?',
  ],
  'Fermati 10 secondi: cos’è cambiato nel corpo e nella testa?': [
    'Pause for 10 seconds: what changed in your body and mind?',
    'Para 10 segundos: ¿qué cambió en tu cuerpo y en tu mente?',
    'Arrête-toi 10 secondes : qu’est-ce qui a changé dans ton corps et dans ta tête ?',
  ],
  'C’è un dettaglio di questi minuti che hai notato?': [
    'Did you notice anything about the last few minutes?',
    '¿Notaste algo en estos últimos minutos?',
    'As-tu remarqué quelque chose pendant ces quelques minutes ?'
  ],
  'Com’è il respiro adesso?': [
    'How is your breathing now?',
    '¿Cómo es tu respiración ahora?',
    'Comment est ta respiration maintenant ?',
  ],
  'Nota il corpo dopo il movimento. Cosa è cambiato?': [
    'Notice your body after moving. What has changed?',
    'Observa tu cuerpo después de moverte. ¿Qué ha cambiado?',
    'Observe ton corps après avoir bougé. Qu’est-ce qui a changé ?',
  ],
  'C’è una sensazione che noti adesso?': [
    'Is there a sensation you notice now?',
    '¿Notas alguna sensación ahora?',
    'Remarques-tu une sensation particulière maintenant ?'
  ],
  'Rimani qui qualche secondo e ascolta.': [
    'Stay here for a few seconds and listen.',
    'Quédate aquí unos segundos y escucha.',
    'Reste ici quelques secondes et écoute.',
  ],
  'Lascia che il corpo si assesti prima di ripartire.': [
    'Let your body settle before moving on.',
    'Deja que tu cuerpo se asiente antes de seguir.',
    'Laisse ton corps retrouver son rythme avant de repartir.',
  ],
  'Cosa senti ora che prima non c’era?': [
    'What do you feel now that you didn’t feel before?',
    '¿Qué sientes ahora que antes no sentías?',
    'Que ressens-tu maintenant que tu ne ressentais pas avant ?',
  ],
  'Che cosa noti nel corpo, se c’è qualcosa?': [
    'What, if anything, do you notice in your body?',
    '¿Notas algo en tu cuerpo en este momento?',
    'Remarques-tu quelque chose dans ton corps ?'
  ],
  'Come descriveresti questo momento, se ti va?': [
    'How would you describe this moment, if you want to?',
    'Si quieres, ¿cómo describirías este momento?',
    'Si tu veux, comment décrirais-tu ce moment ?'
  ],
  'Contesto': ['Context', 'Contexto', 'Contexte'],
  'Corpo': ['Body', 'Cuerpo', 'Corps'],
  'Intenzione': ['Intention', 'Intención', 'Intention'],
  'Riprova.': ['Try again.', 'Inténtalo de nuevo.', 'Réessaie.'],
  'N/D': ['N/A', 'N/D', 'N/D'],
  'alimenti_e_attivita': [
    'food_and_activity',
    'alimentos_y_actividad',
    'aliments_et_activites',
  ],
  'diario': ['full_diary', 'diario_completo', 'journal_complet'],
};
