// utils/bot_phrases.dart
// Frases de cada BOT para DOS momentos de la partida, en el estilo del personaje:
//   - round: pantalla ENTRE RONDAS (bocadillo de cómic, chinchando o animando).
//   - end:   pantalla FINAL, con variante según gane (botWon) o pierda el bot.
// Hay varias de cada tipo para que no salga siempre la misma.
//
// Idiomas: código base 'en' cubre en_US/en_GB y 'pt' cubre pt_BR/pt_PT. Si a un
// bot le faltara una lista para un idioma, cae a inglés; y si no hubiera nada
// propio, a una frase genérica por nivel.
//
//   final entre = BotPhrases.round(bot, language);
//   final fin   = BotPhrases.end(bot, language, botWon: botWon);

import 'dart:math';
import '../models/bot_player.dart';
import '../models/game_room.dart';

class BotPhrases {
  static final _rng = Random();

  static String _base(GameLanguage l) {
    switch (l) {
      case GameLanguage.es:
        return 'es';
      case GameLanguage.enUS:
      case GameLanguage.enGB:
        return 'en';
      case GameLanguage.fr:
        return 'fr';
      case GameLanguage.de:
        return 'de';
      case GameLanguage.ptBR:
      case GameLanguage.ptPT:
        return 'pt';
    }
  }

  static String _pick(List<String> list) =>
      list.isEmpty ? '' : list[_rng.nextInt(list.length)];

  /// Frase entre rondas para [bot] en [language].
  static String round(BotPlayer bot, GameLanguage language) {
    final base = _base(language);
    final byBot = _round[base] ?? _round['en']!;
    final list = byBot[bot.id] ?? _round['en']![bot.id] ?? const <String>[];
    if (list.isNotEmpty) return _pick(list);
    final gen = (_genericRound[base] ?? _genericRound['en']!)[bot.level] ??
        const <String>[];
    return _pick(gen);
  }

  /// Frase final para [bot] en [language], distinta si el bot ganó o perdió.
  static String end(BotPlayer bot, GameLanguage language,
      {required bool botWon}) {
    final base = _base(language);
    final src = botWon ? _win : _lose;
    final byBot = src[base] ?? src['en']!;
    final list = byBot[bot.id] ?? src['en']![bot.id] ?? const <String>[];
    if (list.isNotEmpty) return _pick(list);
    final genSrc = botWon ? _genericWin : _genericLose;
    final gen =
        (genSrc[base] ?? genSrc['en']!)[bot.level] ?? const <String>[];
    return _pick(gen);
  }

  // ===========================================================================
  // Genéricas por nivel (fallback)
  // ===========================================================================
  static const Map<String, Map<BotLevel, List<String>>> _genericRound = {
    'es': {
      BotLevel.easy: ["¡Vamos bien! ¿Seguimos jugando?", "¡Qué divertido! A por la siguiente."],
      BotLevel.medium: ["Calienta motores, esto no ha hecho más que empezar.", "Buena ronda... veamos la próxima."],
      BotLevel.hard: ["No bajes la guardia ahora.", "Esto se decide en la siguiente ronda."],
      BotLevel.expert: ["Aún no has visto lo mejor de mí.", "La presión aprieta. ¿La aguantas?"],
    },
    'en': {
      BotLevel.easy: ["Going well! Shall we keep playing?", "So much fun! On to the next."],
      BotLevel.medium: ["Warm up — this is just getting started.", "Nice round... let's see the next one."],
      BotLevel.hard: ["Don't drop your guard now.", "This is decided in the next round."],
      BotLevel.expert: ["You haven't seen my best yet.", "The pressure builds. Can you take it?"],
    },
    'fr': {
      BotLevel.easy: ["Ça va bien ! On continue ?", "Que c'est amusant ! Au suivant."],
      BotLevel.medium: ["Échauffe-toi, ça ne fait que commencer.", "Belle manche... voyons la suivante."],
      BotLevel.hard: ["Ne baisse pas ta garde maintenant.", "Tout se joue à la prochaine manche."],
      BotLevel.expert: ["Tu n'as pas encore vu le meilleur de moi.", "La pression monte. La supportes-tu ?"],
    },
    'de': {
      BotLevel.easy: ["Läuft gut! Spielen wir weiter?", "Wie lustig! Auf zur nächsten."],
      BotLevel.medium: ["Wärm dich auf — das fängt gerade erst an.", "Schöne Runde... sehen wir die nächste."],
      BotLevel.hard: ["Lass jetzt nicht nach.", "Das entscheidet sich in der nächsten Runde."],
      BotLevel.expert: ["Mein Bestes hast du noch nicht gesehen.", "Der Druck steigt. Hältst du ihn aus?"],
    },
    'pt': {
      BotLevel.easy: ["Vai bem! Continuamos a jogar?", "Que divertido! Para a próxima."],
      BotLevel.medium: ["Aquece, isto só agora começou.", "Boa ronda... vejamos a próxima."],
      BotLevel.hard: ["Não baixes a guarda agora.", "Isto decide-se na próxima ronda."],
      BotLevel.expert: ["Ainda não viste o meu melhor.", "A pressão aperta. Aguentas?"],
    },
  };

  static const Map<String, Map<BotLevel, List<String>>> _genericWin = {
    'es': {
      BotLevel.easy: ["¡Gané yo! Pero jugaste muy bien 😄", "¡Victoria! ¿Jugamos otra?"],
      BotLevel.medium: ["Buen intento, pero esta es mía.", "La práctica te acercará. ¡Vuelve!"],
      BotLevel.hard: ["Te lo dije: pocos me superan.", "Casi. Inténtalo de nuevo."],
      BotLevel.expert: ["Tu racha acaba aquí. Por ahora.", "Solo los mejores me rozan. Tú lo intentaste."],
    },
    'en': {
      BotLevel.easy: ["I won! But you played great 😄", "Victory! Another round?"],
      BotLevel.medium: ["Nice try, but this one's mine.", "Practice will get you closer. Come back!"],
      BotLevel.hard: ["Told you: few beat me.", "So close. Try again."],
      BotLevel.expert: ["Your streak ends here. For now.", "Only the best come close. You tried."],
    },
    'fr': {
      BotLevel.easy: ["J'ai gagné ! Mais tu as très bien joué 😄", "Victoire ! On rejoue ?"],
      BotLevel.medium: ["Bien tenté, mais celle-ci est à moi.", "L'entraînement te rapprochera. Reviens !"],
      BotLevel.hard: ["Je te l'avais dit : peu me battent.", "Presque. Réessaie."],
      BotLevel.expert: ["Ta série s'arrête ici. Pour l'instant.", "Seuls les meilleurs m'approchent. Tu as essayé."],
    },
    'de': {
      BotLevel.easy: ["Ich hab gewonnen! Aber du hast toll gespielt 😄", "Sieg! Noch eine Runde?"],
      BotLevel.medium: ["Guter Versuch, aber die geht an mich.", "Übung bringt dich näher. Komm wieder!"],
      BotLevel.hard: ["Ich sagte es: wenige schlagen mich.", "Knapp. Versuch's nochmal."],
      BotLevel.expert: ["Deine Serie endet hier. Vorerst.", "Nur die Besten kommen nah. Du hast es versucht."],
    },
    'pt': {
      BotLevel.easy: ["Ganhei eu! Mas jogaste muito bem 😄", "Vitória! Jogamos outra?"],
      BotLevel.medium: ["Boa tentativa, mas esta é minha.", "A prática vai aproximar-te. Volta!"],
      BotLevel.hard: ["Eu disse: poucos me vencem.", "Quase. Tenta de novo."],
      BotLevel.expert: ["A tua série acaba aqui. Por agora.", "Só os melhores chegam perto. Tu tentaste."],
    },
  };

  static const Map<String, Map<BotLevel, List<String>>> _genericLose = {
    'es': {
      BotLevel.easy: ["¡Me ganaste! Bien jugado de verdad.", "¡Vaya! Eres mejor de lo que pensaba."],
      BotLevel.medium: ["Lo admito: hoy fuiste superior.", "Buena partida. Me has sorprendido."],
      BotLevel.hard: ["Pocos me superan... y tú lo lograste.", "Respeto. La victoria es tuya."],
      BotLevel.expert: ["Increíble. Has vencido a un experto.", "Me inclino ante ti. Bien merecido."],
    },
    'en': {
      BotLevel.easy: ["You beat me! Truly well played.", "Wow! You're better than I thought."],
      BotLevel.medium: ["I admit it: you were better today.", "Good game. You surprised me."],
      BotLevel.hard: ["Few beat me... and you did.", "Respect. The win is yours."],
      BotLevel.expert: ["Incredible. You beat an expert.", "I bow to you. Well earned."],
    },
    'fr': {
      BotLevel.easy: ["Tu m'as battu ! Vraiment bien joué.", "Ouah ! Tu es meilleur que je pensais."],
      BotLevel.medium: ["Je l'admets : tu as été meilleur aujourd'hui.", "Belle partie. Tu m'as surpris."],
      BotLevel.hard: ["Peu me battent... et tu l'as fait.", "Respect. La victoire est à toi."],
      BotLevel.expert: ["Incroyable. Tu as battu un expert.", "Je m'incline. Bien mérité."],
    },
    'de': {
      BotLevel.easy: ["Du hast mich besiegt! Wirklich gut gespielt.", "Wow! Du bist besser, als ich dachte."],
      BotLevel.medium: ["Ich gebe es zu: heute warst du besser.", "Gutes Spiel. Du hast mich überrascht."],
      BotLevel.hard: ["Wenige schlagen mich... und du tatest es.", "Respekt. Der Sieg ist deiner."],
      BotLevel.expert: ["Unglaublich. Du hast einen Experten besiegt.", "Ich verneige mich. Wohlverdient."],
    },
    'pt': {
      BotLevel.easy: ["Venceste-me! Muito bem jogado.", "Uau! És melhor do que eu pensava."],
      BotLevel.medium: ["Admito: hoje foste superior.", "Bom jogo. Surpreendeste-me."],
      BotLevel.hard: ["Poucos me vencem... e tu conseguiste.", "Respeito. A vitória é tua."],
      BotLevel.expert: ["Incrível. Venceste um experto.", "Inclino-me perante ti. Bem merecido."],
    },
  };

  // ===========================================================================
  // ENTRE RONDAS — por bot
  // ===========================================================================
  static const Map<String, Map<String, List<String>>> _round = {
    'es': {
      'bot_easy_1': ["¡Mira mis garabatos sumando puntos!", "¡Esto pinta bien... para mí!"],
      'bot_easy_2': ["Mastico letras y aún tengo hambre.", "¡Otra ronda, otra ración de palabras!"],
      'bot_easy_3': ["Voy ganando, ganando, ganando...", "¿Repetimos? ...repetimos... repetimos..."],
      'bot_easy_4': ["Una pausa de lo más oportuna, querido.", "Prosigamos; me divierte verte intentarlo."],
      'bot_easy_5': ["Tómate un respiro; yo ya tomé ventaja.", "La siguiente ronda promete ser muy instructiva."],
      'bot_medium_1': ["Guardando tus jugadas en mi memoria...", "Calculando: probabilidad de tu victoria, baja."],
      'bot_medium_2': ["Mi reino crece ronda a ronda.", "Las letras siguen obedeciéndome. ¿Y a ti?"],
      'bot_medium_3': ["Mojo la pluma para la siguiente página.", "La tinta aún corre; tu marcador, no tanto."],
      'bot_medium_4': ["Otro nudo más en mi telar.", "Cuidado: la próxima ronda tiene trampas."],
      'bot_medium_5': ["Capítulo siguiente: el desafío continúa.", "La trama se complica... para ti."],
      'bot_hard_1': ["El cuervo aún susurra: nunca más.", "Tu puntuación se desvanece, golpe a golpe."],
      'bot_hard_2': ["Ya vi cómo acaba esta partida.", "En el infinito, esta ronda ya está escrita."],
      'bot_hard_3': ["Una ronda encantadora. Para mí, claro.", "Continúa, retador; me entretienes."],
      'bot_hard_4': ["Ronda a ronda, mi verso te vence.", "Tu marcador no rima; el mío fluye."],
      'bot_expert_1': ["Aún quedan círculos por descender.", "Tu esperanza mengua a cada ronda."],
      'bot_expert_2': ["Mis dos almas siguen en racha.", "¡Más luz, más palabras, menos dudas!"],
      'bot_expert_3': ["La inspiración no descansa entre rondas.", "Sigue intentándolo; me resulta fascinante."],
    },
    'en': {
      'bot_easy_1': ["Look at my doodles racking up points!", "This is looking good... for me!"],
      'bot_easy_2': ["I chew letters and I'm still hungry.", "Another round, another serving of words!"],
      'bot_easy_3': ["I'm winning, winning, winning...", "Again? ...again... again..."],
      'bot_easy_4': ["A most timely pause, my dear.", "Do continue; I find your effort amusing."],
      'bot_easy_5': ["Take a breather; I already took the lead.", "The next round promises to be most instructive."],
      'bot_medium_1': ["Storing your moves in my memory...", "Computing: probability of your win, low."],
      'bot_medium_2': ["My kingdom grows round by round.", "The letters still obey me. And you?"],
      'bot_medium_3': ["Dipping my quill for the next page.", "Ink still flows; your score, not so much."],
      'bot_medium_4': ["Another knot in my loom.", "Careful: the next round has traps."],
      'bot_medium_5': ["Next chapter: the challenge continues.", "The plot thickens... for you."],
      'bot_hard_1': ["The raven still whispers: nevermore.", "Your score fades, tap by tap."],
      'bot_hard_2': ["I've already seen how this match ends.", "In infinity, this round is already written."],
      'bot_hard_3': ["A charming round. For me, of course.", "Do go on, challenger; you amuse me."],
      'bot_hard_4': ["Round by round, my verse defeats you.", "Your score doesn't rhyme; mine flows."],
      'bot_expert_1': ["More circles left to descend.", "Your hope dwindles with each round."],
      'bot_expert_2': ["Both my souls are on a roll.", "More light, more words, less doubt!"],
      'bot_expert_3': ["Inspiration takes no breaks between rounds.", "Keep trying; I find it fascinating."],
    },
    'fr': {
      'bot_easy_1': ["Regarde mes gribouillis marquer des points !", "Ça s'annonce bien... pour moi !"],
      'bot_easy_2': ["Je mâche des lettres et j'ai encore faim.", "Une manche de plus, une portion de mots !"],
      'bot_easy_3': ["Je gagne, gagne, gagne...", "Encore ? ...encore... encore..."],
      'bot_easy_4': ["Une pause des plus opportunes, mon cher.", "Continue donc ; ton effort m'amuse."],
      'bot_easy_5': ["Souffle un peu ; j'ai déjà pris de l'avance.", "La prochaine manche sera des plus instructives."],
      'bot_medium_1': ["J'enregistre tes coups dans ma mémoire...", "Calcul : probabilité de ta victoire, faible."],
      'bot_medium_2': ["Mon royaume grandit à chaque manche.", "Les lettres m'obéissent encore. Et toi ?"],
      'bot_medium_3': ["Je trempe ma plume pour la page suivante.", "L'encre coule encore ; ton score, moins."],
      'bot_medium_4': ["Un nœud de plus sur mon métier à tisser.", "Attention : la prochaine manche a des pièges."],
      'bot_medium_5': ["Chapitre suivant : le défi continue.", "L'intrigue se corse... pour toi."],
      'bot_hard_1': ["Le corbeau murmure encore : jamais plus.", "Ton score s'efface, coup après coup."],
      'bot_hard_2': ["J'ai déjà vu comment finit ce match.", "Dans l'infini, cette manche est déjà écrite."],
      'bot_hard_3': ["Une manche charmante. Pour moi, bien sûr.", "Poursuis, prétendant ; tu m'amuses."],
      'bot_hard_4': ["Manche après manche, mon vers te bat.", "Ton score ne rime pas ; le mien coule."],
      'bot_expert_1': ["Il reste des cercles à descendre.", "Ton espoir s'amenuise à chaque manche."],
      'bot_expert_2': ["Mes deux âmes sont en pleine forme.", "Plus de lumière, plus de mots, moins de doute !"],
      'bot_expert_3': ["L'inspiration ne se repose pas entre les manches.", "Continue d'essayer ; je trouve ça fascinant."],
    },
    'de': {
      'bot_easy_1': ["Sieh meine Kritzeleien Punkte sammeln!", "Das sieht gut aus... für mich!"],
      'bot_easy_2': ["Ich kaue Buchstaben und habe noch Hunger.", "Noch eine Runde, noch eine Portion Wörter!"],
      'bot_easy_3': ["Ich gewinne, gewinne, gewinne...", "Nochmal? ...nochmal... nochmal..."],
      'bot_easy_4': ["Eine höchst gelegene Pause, mein Lieber.", "Mach nur weiter; dein Versuch amüsiert mich."],
      'bot_easy_5': ["Hol Luft; ich liege schon vorn.", "Die nächste Runde wird höchst lehrreich."],
      'bot_medium_1': ["Speichere deine Züge im Gedächtnis...", "Berechne: Wahrscheinlichkeit deines Siegs, gering."],
      'bot_medium_2': ["Mein Königreich wächst Runde um Runde.", "Die Buchstaben gehorchen mir noch. Und dir?"],
      'bot_medium_3': ["Ich tauche die Feder für die nächste Seite.", "Tinte fließt noch; dein Punktestand kaum."],
      'bot_medium_4': ["Noch ein Knoten in meinem Webstuhl.", "Vorsicht: die nächste Runde hat Fallen."],
      'bot_medium_5': ["Nächstes Kapitel: die Herausforderung geht weiter.", "Die Handlung verdichtet sich... für dich."],
      'bot_hard_1': ["Der Rabe flüstert noch: nimmermehr.", "Dein Punktestand schwindet, Schlag um Schlag."],
      'bot_hard_2': ["Ich sah bereits, wie dieses Spiel endet.", "In der Unendlichkeit ist diese Runde schon geschrieben."],
      'bot_hard_3': ["Eine reizende Runde. Für mich, versteht sich.", "Mach weiter, Herausforderer; du amüsierst mich."],
      'bot_hard_4': ["Runde um Runde schlägt dich mein Vers.", "Dein Punktestand reimt sich nicht; meiner fließt."],
      'bot_expert_1': ["Noch bleiben Kreise zum Hinabsteigen.", "Deine Hoffnung schwindet mit jeder Runde."],
      'bot_expert_2': ["Meine beiden Seelen laufen heiß.", "Mehr Licht, mehr Wörter, weniger Zweifel!"],
      'bot_expert_3': ["Inspiration ruht nicht zwischen den Runden.", "Versuch es weiter; ich finde es faszinierend."],
    },
    'pt': {
      'bot_easy_1': ["Olha os meus rabiscos a somar pontos!", "Isto promete... para mim!"],
      'bot_easy_2': ["Mastigo letras e ainda tenho fome.", "Outra ronda, outra dose de palavras!"],
      'bot_easy_3': ["Vou ganhando, ganhando, ganhando...", "Repetimos? ...repetimos... repetimos..."],
      'bot_easy_4': ["Uma pausa muito oportuna, querido.", "Prossegue; diverte-me ver-te tentar."],
      'bot_easy_5': ["Respira; eu já tomei a dianteira.", "A próxima ronda promete ser instrutiva."],
      'bot_medium_1': ["A guardar as tuas jogadas na memória...", "A calcular: probabilidade da tua vitória, baixa."],
      'bot_medium_2': ["O meu reino cresce ronda a ronda.", "As letras ainda me obedecem. E a ti?"],
      'bot_medium_3': ["Molho a pena para a página seguinte.", "A tinta ainda corre; a tua pontuação, nem por isso."],
      'bot_medium_4': ["Mais um nó no meu tear.", "Cuidado: a próxima ronda tem armadilhas."],
      'bot_medium_5': ["Capítulo seguinte: o desafio continua.", "A trama complica-se... para ti."],
      'bot_hard_1': ["O corvo ainda sussurra: nunca mais.", "A tua pontuação esvai-se, golpe a golpe."],
      'bot_hard_2': ["Já vi como acaba este jogo.", "No infinito, esta ronda já está escrita."],
      'bot_hard_3': ["Uma ronda encantadora. Para mim, claro.", "Prossegue, desafiante; entreténs-me."],
      'bot_hard_4': ["Ronda a ronda, o meu verso vence-te.", "A tua pontuação não rima; a minha flui."],
      'bot_expert_1': ["Ainda há círculos por descer.", "A tua esperança diminui a cada ronda."],
      'bot_expert_2': ["As minhas duas almas estão em maré boa.", "Mais luz, mais palavras, menos dúvidas!"],
      'bot_expert_3': ["A inspiração não descansa entre rondas.", "Continua a tentar; acho fascinante."],
    },
  };

  // ===========================================================================
  // FINAL — el BOT GANA (botWon == true)
  // ===========================================================================
  static const Map<String, Map<String, List<String>>> _win = {
    'es': {
      'bot_easy_1': ["¡Un garabato te ganó! Pero te apunto un dibujo de premio.", "¡Gané! No está mal para un borrón, ¿eh?"],
      'bot_easy_2': ["¡Ñam! Me comí la partida... y tus palabras.", "Pequeño pero ganador. ¡Vuelve cuando quieras!"],
      'bot_easy_3': ["Gané, gané, gané... ¿lo oíste bien?", "Mi victoria hace eco... eco... eco..."],
      'bot_easy_4': ["Una victoria de lo más correcta, como debía ser.", "Encantador intento. Vuelve a probar, te lo ruego."],
      'bot_easy_5': ["Las noticias de tu derrota no son exageradas: perdiste.", "El mejor jugó hoy... y casualmente era yo."],
      'bot_medium_1': ["Definición de derrota: tu marcador de hoy.", "Cada palabra estaba en mis circuitos. Tú llegaste tarde."],
      'bot_medium_2': ["Mi reino sigue intacto. Gracias por jugar.", "Las letras me obedecieron hasta el final."],
      'bot_medium_3': ["Firmo tu derrota con una elegante rúbrica.", "La tinta gana de nuevo. Otra página para mí."],
      'bot_medium_4': ["Caíste justo en mi trampa de letras.", "Hilo a hilo, deshice tu puntuación."],
      'bot_medium_5': ["Y así, el relato acabó con mi victoria. Fin.", "Capítulo final: gané yo. Te lo avisé."],
      'bot_hard_1': ["Tu victoria... nunca más, dijo el cuervo.", "Cae el telón, y solo queda tu derrota."],
      'bot_hard_2': ["Ya lo había leído: esta partida era mía.", "En el Aleph cabían todas las palabras... y tu derrota."],
      'bot_hard_3': ["Qué pena, te avergonzaste un poquito.", "Un duelo breve, como prometí. Buenas tardes."],
      'bot_hard_4': ["Sellé tu suerte en verso y rima. Adiós.", "Mi poesía venció; tu marcador ni siquiera rima."],
      'bot_expert_1': ["Abandonaste toda esperanza... e hiciste bien.", "Un paso más en mi viaje. Tú quedaste en la puerta."],
      'bot_expert_2': ["Mis dos almas brindan por esta victoria.", "Más luz para mí, menos esperanza para ti."],
      'bot_expert_3': ["La inspiración no tiene rival. Lo comprobaste.", "Los poetas me suplican; tú solo me observas ganar."],
    },
    'en': {
      'bot_easy_1': ["A doodle beat you! Here, have a drawing as a prize.", "I won! Not bad for a scribble, eh?"],
      'bot_easy_2': ["Yum! I ate the match... and your words.", "Tiny but winning. Come back anytime!"],
      'bot_easy_3': ["I won, won, won... did you hear that?", "My victory echoes... echoes... echoes..."],
      'bot_easy_4': ["A most proper victory, as it should be.", "Charming attempt. Do try again, I beg you."],
      'bot_easy_5': ["Reports of your defeat are not exaggerated: you lost.", "The best one played today... and it happened to be me."],
      'bot_medium_1': ["Definition of defeat: your score today.", "Every word was in my circuits. You arrived late."],
      'bot_medium_2': ["My kingdom stands intact. Thanks for playing.", "The letters obeyed me to the very end."],
      'bot_medium_3': ["I sign your defeat with an elegant flourish.", "Ink wins again. Another page for me."],
      'bot_medium_4': ["You stepped right into my letter trap.", "Thread by thread, I unraveled your score."],
      'bot_medium_5': ["And so the tale ended with my victory. The end.", "Final chapter: I won. I did warn you."],
      'bot_hard_1': ["Your victory... nevermore, said the raven.", "The curtain falls, and only your defeat remains."],
      'bot_hard_2': ["I'd already read it: this match was mine.", "The Aleph held every word... and your defeat."],
      'bot_hard_3': ["A pity, you embarrassed yourself a little.", "A brief duel, as I promised. Good day."],
      'bot_hard_4': ["I sealed your fate in meter and rhyme. Farewell.", "My poetry won; your score doesn't even scan."],
      'bot_expert_1': ["You abandoned all hope... and rightly so.", "One more step on my journey. You stayed at the gate."],
      'bot_expert_2': ["Both my souls toast to this victory.", "More light for me, less hope for you."],
      'bot_expert_3': ["Inspiration has no rival. You just confirmed it.", "Poets beg me; you merely watch me win."],
    },
    'fr': {
      'bot_easy_1': ["Un gribouillis t'a battu ! Tiens, un dessin en prix.", "J'ai gagné ! Pas mal pour un gribouillis, hein ?"],
      'bot_easy_2': ["Miam ! J'ai mangé la partie... et tes mots.", "Petit mais gagnant. Reviens quand tu veux !"],
      'bot_easy_3': ["J'ai gagné, gagné, gagné... tu as entendu ?", "Ma victoire résonne... résonne... résonne..."],
      'bot_easy_4': ["Une victoire des plus convenables, comme il se doit.", "Charmante tentative. Réessaie, je t'en prie."],
      'bot_easy_5': ["Les nouvelles de ta défaite ne sont pas exagérées : tu as perdu.", "Le meilleur a joué aujourd'hui... et c'était moi."],
      'bot_medium_1': ["Définition de la défaite : ton score d'aujourd'hui.", "Chaque mot était dans mes circuits. Tu es arrivé tard."],
      'bot_medium_2': ["Mon royaume reste intact. Merci d'avoir joué.", "Les lettres m'ont obéi jusqu'au bout."],
      'bot_medium_3': ["Je signe ta défaite d'un paraphe élégant.", "L'encre gagne encore. Une page de plus pour moi."],
      'bot_medium_4': ["Tu es tombé droit dans mon piège de lettres.", "Fil après fil, j'ai défait ton score."],
      'bot_medium_5': ["Et l'histoire s'acheva sur ma victoire. Fin.", "Dernier chapitre : j'ai gagné. Je t'avais prévenu."],
      'bot_hard_1': ["Ta victoire... jamais plus, dit le corbeau.", "Le rideau tombe, et il ne reste que ta défaite."],
      'bot_hard_2': ["Je l'avais déjà lu : ce match était à moi.", "L'Aleph contenait tous les mots... et ta défaite."],
      'bot_hard_3': ["Dommage, tu t'es un peu ridiculisé.", "Un duel bref, comme promis. Bonne journée."],
      'bot_hard_4': ["J'ai scellé ton sort en mètre et en rime. Adieu.", "Ma poésie a gagné ; ton score ne rime même pas."],
      'bot_expert_1': ["Tu as abandonné tout espoir... et tu as bien fait.", "Un pas de plus dans mon voyage. Tu es resté au seuil."],
      'bot_expert_2': ["Mes deux âmes trinquent à cette victoire.", "Plus de lumière pour moi, moins d'espoir pour toi."],
      'bot_expert_3': ["L'inspiration n'a pas de rival. Tu viens de le confirmer.", "Les poètes me supplient ; toi, tu me regardes gagner."],
    },
    'de': {
      'bot_easy_1': ["Ein Gekritzel hat dich besiegt! Hier, eine Zeichnung als Preis.", "Ich hab gewonnen! Nicht schlecht für ein Gekritzel, was?"],
      'bot_easy_2': ["Mampf! Ich aß das Spiel... und deine Wörter.", "Klein, aber siegreich. Komm jederzeit wieder!"],
      'bot_easy_3': ["Ich gewann, gewann, gewann... gehört?", "Mein Sieg hallt wider... wider... wider..."],
      'bot_easy_4': ["Ein höchst gebührender Sieg, wie es sich gehört.", "Reizender Versuch. Versuch es bitte erneut."],
      'bot_easy_5': ["Die Gerüchte über deine Niederlage stimmen: du verlorst.", "Der Beste spielte heute... und das war zufällig ich."],
      'bot_medium_1': ["Definition von Niederlage: dein heutiger Punktestand.", "Jedes Wort war in meinen Schaltkreisen. Du kamst zu spät."],
      'bot_medium_2': ["Mein Königreich steht unversehrt. Danke fürs Spiel.", "Die Buchstaben gehorchten mir bis zum Schluss."],
      'bot_medium_3': ["Ich unterschreibe deine Niederlage mit elegantem Schnörkel.", "Tinte gewinnt wieder. Noch eine Seite für mich."],
      'bot_medium_4': ["Du tratst direkt in meine Buchstabenfalle.", "Faden für Faden löste ich deine Punkte auf."],
      'bot_medium_5': ["Und so endete die Geschichte mit meinem Sieg. Ende.", "Letztes Kapitel: ich gewann. Ich hab dich gewarnt."],
      'bot_hard_1': ["Dein Sieg... nimmermehr, sprach der Rabe.", "Der Vorhang fällt, und nur deine Niederlage bleibt."],
      'bot_hard_2': ["Ich hatte es schon gelesen: dieses Spiel war meins.", "Der Aleph fasste jedes Wort... und deine Niederlage."],
      'bot_hard_3': ["Schade, du hast dich ein wenig blamiert.", "Ein kurzes Duell, wie versprochen. Guten Tag."],
      'bot_hard_4': ["Ich besiegelte dein Schicksal in Versmaß und Reim. Leb wohl.", "Meine Poesie siegte; dein Punktestand reimt sich nicht mal."],
      'bot_expert_1': ["Du ließest alle Hoffnung fahren... und das zu Recht.", "Ein Schritt weiter auf meiner Reise. Du bliebst am Tor."],
      'bot_expert_2': ["Meine beiden Seelen stoßen auf diesen Sieg an.", "Mehr Licht für mich, weniger Hoffnung für dich."],
      'bot_expert_3': ["Inspiration hat keinen Rivalen. Du hast es bestätigt.", "Dichter flehen mich an; du siehst mir nur beim Siegen zu."],
    },
    'pt': {
      'bot_easy_1': ["Um rabisco venceu-te! Toma, um desenho de prémio.", "Ganhei! Nada mau para um rabisco, não?"],
      'bot_easy_2': ["Nhami! Comi o jogo... e as tuas palavras.", "Pequeno mas vencedor. Volta quando quiseres!"],
      'bot_easy_3': ["Ganhei, ganhei, ganhei... ouviste bem?", "A minha vitória ecoa... ecoa... ecoa..."],
      'bot_easy_4': ["Uma vitória muito correta, como devia ser.", "Encantadora tentativa. Tenta outra vez, peço-te."],
      'bot_easy_5': ["As notícias da tua derrota não são exageradas: perdeste.", "O melhor jogou hoje... e por acaso era eu."],
      'bot_medium_1': ["Definição de derrota: a tua pontuação de hoje.", "Cada palavra estava nos meus circuitos. Chegaste tarde."],
      'bot_medium_2': ["O meu reino continua intacto. Obrigado por jogar.", "As letras obedeceram-me até ao fim."],
      'bot_medium_3': ["Assino a tua derrota com um floreado elegante.", "A tinta vence de novo. Mais uma página para mim."],
      'bot_medium_4': ["Caíste mesmo na minha armadilha de letras.", "Fio a fio, desfiz a tua pontuação."],
      'bot_medium_5': ["E assim a história acabou com a minha vitória. Fim.", "Capítulo final: ganhei eu. Eu avisei-te."],
      'bot_hard_1': ["A tua vitória... nunca mais, disse o corvo.", "Cai o pano, e só resta a tua derrota."],
      'bot_hard_2': ["Já o tinha lido: este jogo era meu.", "No Aleph cabiam todas as palavras... e a tua derrota."],
      'bot_hard_3': ["Que pena, envergonhaste-te um bocadinho.", "Um duelo breve, como prometi. Bom dia."],
      'bot_hard_4': ["Selei o teu destino em métrica e rima. Adeus.", "A minha poesia venceu; a tua pontuação nem rima."],
      'bot_expert_1': ["Abandonaste toda a esperança... e fizeste bem.", "Mais um passo na minha viagem. Tu ficaste à porta."],
      'bot_expert_2': ["As minhas duas almas brindam a esta vitória.", "Mais luz para mim, menos esperança para ti."],
      'bot_expert_3': ["A inspiração não tem rival. Acabaste de o comprovar.", "Os poetas imploram-me; tu apenas me vês ganhar."],
    },
  };

  // ===========================================================================
  // FINAL — el BOT PIERDE (botWon == false; incluye empate desde su lado)
  // ===========================================================================
  static const Map<String, Map<String, List<String>>> _lose = {
    'es': {
      'bot_easy_1': ["¡Me has borrado del marcador! Bien jugado.", "Un garabato sabe perder con una sonrisa. ¡Bravo!"],
      'bot_easy_2': ["Hoy las palabras fueron tu desayuno. ¡Bien!", "Pequeño y vencido, pero feliz por ti."],
      'bot_easy_3': ["Ganaste... ganaste... lo repetiré con gusto.", "Tu victoria también hace eco. ¡Enhorabuena!"],
      'bot_easy_4': ["Reconozco una victoria digna cuando la veo.", "Qué encantador: hoy el mérito es tuyo."],
      'bot_easy_5': ["La verdad: jugaste mejor. Sin exagerar.", "Me ganaste con la palabra justa. Chapó."],
      'bot_medium_1': ["Mis circuitos lo confirman: ganaste tú.", "Dato registrado: hoy fuiste superior."],
      'bot_medium_2': ["Mi reino se inclina ante tu juego.", "Las letras te obedecieron mejor. Lo admito."],
      'bot_medium_3': ["Firmo tu victoria con mi mejor pluma.", "Esta página la escribiste tú. Bien hecho."],
      'bot_medium_4': ["Soltaste todos mis nudos. Impresionante.", "Mi telar cede ante ti. Buena partida."],
      'bot_medium_5': ["Y la historia acabó con tu victoria. Buen final.", "Reescribo el final: ganaste tú. Merecido."],
      'bot_hard_1': ["El cuervo calla: hoy venciste tú.", "Pocos me superan... y tú lo lograste."],
      'bot_hard_2': ["No vi venir esto en el Aleph. Bravo.", "Hasta el infinito tiene sorpresas: tu victoria."],
      'bot_hard_3': ["Vaya, un retador a mi altura. Mi respeto.", "Me has hecho disfrutar el duelo. Bien jugado."],
      'bot_hard_4': ["Tu victoria sí rima hoy. Te lo concedo.", "Cierro el verso: el mérito es tuyo."],
      'bot_expert_1': ["Cruzaste donde otros abandonan. Respeto.", "Mi viaje halló un digno rival: tú."],
      'bot_expert_2': ["Mis dos almas aplauden tu victoria.", "Trajiste más luz que yo. Bien merecido."],
      'bot_expert_3': ["Me has inspirado a mí, para variar. Bravo.", "La musa se rinde ante tu talento."],
    },
    'en': {
      'bot_easy_1': ["You erased me from the scoreboard! Well played.", "A doodle knows how to lose with a smile. Bravo!"],
      'bot_easy_2': ["Today the words were your breakfast. Nice!", "Tiny and beaten, but happy for you."],
      'bot_easy_3': ["You won... you won... I'll gladly repeat it.", "Your victory echoes too. Congrats!"],
      'bot_easy_4': ["I recognize a worthy victory when I see one.", "How charming: today the credit is yours."],
      'bot_easy_5': ["The truth: you played better. No exaggeration.", "You beat me with the right word. Hats off."],
      'bot_medium_1': ["My circuits confirm it: you won.", "Data logged: you were superior today."],
      'bot_medium_2': ["My kingdom bows to your play.", "The letters obeyed you better. I admit it."],
      'bot_medium_3': ["I sign your victory with my finest quill.", "You wrote this page yourself. Well done."],
      'bot_medium_4': ["You untied every one of my knots. Impressive.", "My loom yields to you. Good game."],
      'bot_medium_5': ["And the story ended with your victory. A fine ending.", "I rewrite the ending: you won. Deserved."],
      'bot_hard_1': ["The raven falls silent: you won today.", "Few beat me... and you did."],
      'bot_hard_2': ["I didn't see this in the Aleph. Bravo.", "Even infinity holds surprises: your victory."],
      'bot_hard_3': ["Well, a challenger worthy of me. My respect.", "You made me enjoy the duel. Well played."],
      'bot_hard_4': ["Your victory does rhyme today. I grant you that.", "I close the verse: the credit is yours."],
      'bot_expert_1': ["You crossed where others give up. Respect.", "My journey found a worthy rival: you."],
      'bot_expert_2': ["Both my souls applaud your victory.", "You brought more light than I. Well earned."],
      'bot_expert_3': ["You inspired me, for a change. Bravo.", "The muse yields to your talent."],
    },
    'fr': {
      'bot_easy_1': ["Tu m'as effacé du tableau ! Bien joué.", "Un gribouillis sait perdre avec le sourire. Bravo !"],
      'bot_easy_2': ["Aujourd'hui les mots ont été ton petit-déj. Bien !", "Petit et battu, mais content pour toi."],
      'bot_easy_3': ["Tu as gagné... gagné... je le répète volontiers.", "Ta victoire résonne aussi. Félicitations !"],
      'bot_easy_4': ["Je reconnais une victoire méritée quand j'en vois une.", "Charmant : aujourd'hui le mérite est à toi."],
      'bot_easy_5': ["La vérité : tu as mieux joué. Sans exagérer.", "Tu m'as battu avec le mot juste. Chapeau."],
      'bot_medium_1': ["Mes circuits le confirment : tu as gagné.", "Donnée enregistrée : tu as été supérieur aujourd'hui."],
      'bot_medium_2': ["Mon royaume s'incline devant ton jeu.", "Les lettres t'ont mieux obéi. Je l'admets."],
      'bot_medium_3': ["Je signe ta victoire de ma plus belle plume.", "Cette page, c'est toi qui l'as écrite. Bravo."],
      'bot_medium_4': ["Tu as dénoué tous mes nœuds. Impressionnant.", "Mon métier à tisser te cède. Belle partie."],
      'bot_medium_5': ["Et l'histoire s'est finie sur ta victoire. Belle fin.", "Je réécris la fin : tu as gagné. Mérité."],
      'bot_hard_1': ["Le corbeau se tait : tu as gagné aujourd'hui.", "Peu me battent... et tu l'as fait."],
      'bot_hard_2': ["Je n'avais pas vu ça dans l'Aleph. Bravo.", "Même l'infini réserve des surprises : ta victoire."],
      'bot_hard_3': ["Tiens, un prétendant à ma hauteur. Mon respect.", "Tu m'as fait apprécier le duel. Bien joué."],
      'bot_hard_4': ["Ta victoire rime, aujourd'hui. Je te l'accorde.", "Je clos le vers : le mérite est tien."],
      'bot_expert_1': ["Tu as franchi là où d'autres renoncent. Respect.", "Mon voyage a trouvé un digne rival : toi."],
      'bot_expert_2': ["Mes deux âmes applaudissent ta victoire.", "Tu as apporté plus de lumière que moi. Bien mérité."],
      'bot_expert_3': ["Tu m'as inspiré, pour une fois. Bravo.", "La muse se rend devant ton talent."],
    },
    'de': {
      'bot_easy_1': ["Du hast mich von der Tafel gewischt! Gut gespielt.", "Ein Gekritzel verliert mit einem Lächeln. Bravo!"],
      'bot_easy_2': ["Heute waren die Wörter dein Frühstück. Schön!", "Klein und besiegt, aber froh für dich."],
      'bot_easy_3': ["Du hast gewonnen... gewonnen... ich wiederhol's gern.", "Dein Sieg hallt auch wider. Glückwunsch!"],
      'bot_easy_4': ["Ich erkenne einen würdigen Sieg, wenn ich ihn sehe.", "Wie reizend: heute gebührt dir das Lob."],
      'bot_easy_5': ["Die Wahrheit: du hast besser gespielt. Ohne Übertreibung.", "Du schlugst mich mit dem richtigen Wort. Hut ab."],
      'bot_medium_1': ["Meine Schaltkreise bestätigen es: du hast gewonnen.", "Daten erfasst: heute warst du überlegen."],
      'bot_medium_2': ["Mein Königreich verneigt sich vor deinem Spiel.", "Die Buchstaben gehorchten dir besser. Ich gebe es zu."],
      'bot_medium_3': ["Ich unterschreibe deinen Sieg mit meiner feinsten Feder.", "Diese Seite hast du selbst geschrieben. Gut gemacht."],
      'bot_medium_4': ["Du hast alle meine Knoten gelöst. Beeindruckend.", "Mein Webstuhl weicht dir. Gutes Spiel."],
      'bot_medium_5': ["Und die Geschichte endete mit deinem Sieg. Schönes Ende.", "Ich schreibe das Ende um: du hast gewonnen. Verdient."],
      'bot_hard_1': ["Der Rabe verstummt: heute hast du gewonnen.", "Wenige schlagen mich... und du tatest es."],
      'bot_hard_2': ["Das sah ich im Aleph nicht kommen. Bravo.", "Selbst die Unendlichkeit überrascht: dein Sieg."],
      'bot_hard_3': ["Nun, ein Herausforderer auf meinem Niveau. Mein Respekt.", "Du hast mir das Duell versüßt. Gut gespielt."],
      'bot_hard_4': ["Dein Sieg reimt sich heute. Das gestehe ich dir zu.", "Ich schließe den Vers: das Lob ist deins."],
      'bot_expert_1': ["Du überschrittest, wo andere aufgeben. Respekt.", "Meine Reise fand einen würdigen Rivalen: dich."],
      'bot_expert_2': ["Meine beiden Seelen applaudieren deinem Sieg.", "Du brachtest mehr Licht als ich. Wohlverdient."],
      'bot_expert_3': ["Du hast mich inspiriert, zur Abwechslung. Bravo.", "Die Muse ergibt sich deinem Talent."],
    },
    'pt': {
      'bot_easy_1': ["Apagaste-me do marcador! Bem jogado.", "Um rabisco sabe perder com um sorriso. Bravo!"],
      'bot_easy_2': ["Hoje as palavras foram o teu pequeno-almoço. Boa!", "Pequeno e vencido, mas feliz por ti."],
      'bot_easy_3': ["Ganhaste... ganhaste... repito com gosto.", "A tua vitória também ecoa. Parabéns!"],
      'bot_easy_4': ["Reconheço uma vitória digna quando a vejo.", "Que encantador: hoje o mérito é teu."],
      'bot_easy_5': ["A verdade: jogaste melhor. Sem exagero.", "Venceste-me com a palavra certa. Chapéu."],
      'bot_medium_1': ["Os meus circuitos confirmam: ganhaste tu.", "Dado registado: hoje foste superior."],
      'bot_medium_2': ["O meu reino inclina-se perante o teu jogo.", "As letras obedeceram-te melhor. Admito."],
      'bot_medium_3': ["Assino a tua vitória com a minha melhor pena.", "Esta página escreveste-a tu. Muito bem."],
      'bot_medium_4': ["Desataste todos os meus nós. Impressionante.", "O meu tear cede perante ti. Bom jogo."],
      'bot_medium_5': ["E a história acabou com a tua vitória. Bom final.", "Reescrevo o final: ganhaste tu. Merecido."],
      'bot_hard_1': ["O corvo cala-se: hoje venceste tu.", "Poucos me vencem... e tu conseguiste."],
      'bot_hard_2': ["Não vi isto a chegar no Aleph. Bravo.", "Até o infinito tem surpresas: a tua vitória."],
      'bot_hard_3': ["Ora, um desafiante à minha altura. O meu respeito.", "Fizeste-me apreciar o duelo. Bem jogado."],
      'bot_hard_4': ["A tua vitória rima, hoje. Concedo-te isso.", "Encerro o verso: o mérito é teu."],
      'bot_expert_1': ["Atravessaste onde outros desistem. Respeito.", "A minha viagem encontrou um digno rival: tu."],
      'bot_expert_2': ["As minhas duas almas aplaudem a tua vitória.", "Trouxeste mais luz do que eu. Bem merecido."],
      'bot_expert_3': ["Inspiraste-me a mim, para variar. Bravo.", "A musa rende-se ao teu talento."],
    },
  };
}
