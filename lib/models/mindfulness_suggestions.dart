import 'dart:math';

enum MindfulnessMoment {
  beforeMeal,
  afterMeal,
  beforeExercise,
  afterExercise,
}

const Map<MindfulnessMoment, List<String>> kMindfulnessSuggestions = {
  MindfulnessMoment.beforeMeal: [
    'Che cosa senti in questo momento?',
    'Se ti va, nota come ti senti prima di iniziare.',
    'Un respiro. Che emozione c\u2019è adesso?',
    'Porta l\u2019attenzione al corpo. Cosa senti ora?',
    'Nota il respiro per qualche secondo, senza modificarlo.',
    'C\u2019è una zona del corpo più attiva o più rilassata?',
    'Osserva i pensieri che arrivano. Non seguirli, lasciali passare.',
    'Rimani presente 10 secondi. Solo questo momento.',
    'C’è qualcosa che vorresti ascoltare di te?',
    'Com’è questo momento per te?',
    'Se ti va, prenditi un momento prima del pasto.',
  ],
  MindfulnessMoment.afterMeal: [
    'Ora fermati 10 secondi: com\u2019è il tuo corpo adesso?',
    'Niente giudizi: nota solo cos\u2019è cambiato dentro di te.',
    'Se potessi dirti una frase gentile, quale sarebbe?',
    'Come ti senti dopo il pasto?',
    'Porta l\u2019attenzione al respiro. Inspira lento, espira lento.',
    'Nota il corpo senza cambiare nulla. Solo osserva.',
    'C\u2019è tensione o rilassamento da qualche parte?',
    'Resta qui 10 secondi. Solo presenza.',
    'C’è qualcosa del pasto che ti è rimasto in mente?',
    'Ora che hai mangiato, cosa senti davvero?',
    'Se questo momento avesse una voce, cosa direbbe?',
    'Se vuoi, nota quello che senti, senza doverlo spiegare.',
  ],
  MindfulnessMoment.beforeExercise: [
    'Che cosa ti viene in mente prima di muoverti?',
    'Ascolta il corpo: ora di cosa ha bisogno?',
    'Se ti va, nota come ti senti all’idea di muoverti.',
    'Porta l\u2019attenzione al corpo. Com\u2019è ora?',
    'Fai un respiro lento. Entra nel movimento con calma.',
    'Nota il tuo livello di energia, senza giudicarlo.',
    'Ascolta il corpo prima di chiedergli qualcosa.',
    'Inizia con presenza, non con fretta.',
    'Perché vuoi muoverti proprio adesso?',
    'Di cosa ha bisogno davvero il tuo corpo ora?',
    'Che intenzione vuoi portare in questo tempo?',
  ],
  MindfulnessMoment.afterExercise: [
    'Fermati 10 secondi: cos\u2019è cambiato nel corpo e nella testa?',
    'C’è un dettaglio di questi minuti che hai notato?',
    'Com\u2019è il respiro adesso?',
    'Nota il corpo dopo il movimento. Cosa è cambiato?',
    'C’è una sensazione che noti adesso?',
    'Rimani qui qualche secondo e ascolta.',
    'Lascia che il corpo si assesti prima di ripartire.',
    'Cosa senti ora che prima non c\u2019era?',
    'Che cosa noti nel corpo, se c’è qualcosa?',
    'Come descriveresti questo momento, se ti va?',
  ],
};

final Map<MindfulnessMoment, String?> _lastShown = {};

String pickSuggestion(MindfulnessMoment moment) {
  final all = kMindfulnessSuggestions[moment]!;
  final prev = _lastShown[moment];
  final filtered = (prev == null || all.length == 1) ? all : all.where((s) => s != prev).toList();
  final pool = filtered.isEmpty ? all : filtered;
  final picked = pool[Random().nextInt(pool.length)];
  _lastShown[moment] = picked;
  return picked;
}
