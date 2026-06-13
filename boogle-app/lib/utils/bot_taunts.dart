// utils/bot_taunts.dart
// Frases de reto que cada BOT lanza al empezar la partida. 3 por bot (se elige
// una al azar para que no salga siempre la misma), en el estilo del personaje.
// Idiomas: código base 'en' cubre en_US/en_GB y 'pt' cubre pt_BR/pt_PT.
//
//   final frase = BotTaunts.random(bot, language);

import 'dart:math';
import '../models/bot_player.dart';
import '../models/game_room.dart';

class BotTaunts {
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

  /// Frase de reto al azar para [bot] en [language]. Si el bot no tuviera
  /// frases propias, cae a una genérica por nivel; y a inglés si faltara idioma.
  static String random(BotPlayer bot, GameLanguage language) {
    final base = _base(language);
    final byBot = _byLang[base] ?? _byLang['en']!;
    final list = byBot[bot.id] ?? _byLang['en']![bot.id] ?? const <String>[];
    if (list.isNotEmpty) return list[_rng.nextInt(list.length)];
    final gen = (_genericByLevel[base] ?? _genericByLevel['en']!)[bot.level] ??
        const <String>[];
    if (gen.isEmpty) return '';
    return gen[_rng.nextInt(gen.length)];
  }

  static const Map<String, Map<BotLevel, List<String>>> _genericByLevel = {
    'es': {
      BotLevel.easy: ["¡Vamos a jugar! No te lo pondré tan fácil 😉", "¿Listo? ¡A ver cuántas palabras encuentras!"],
      BotLevel.medium: ["Prepárate: hoy no regalo nada.", "Veamos de qué eres capaz con las letras."],
      BotLevel.hard: ["Pocos me han superado. ¿Serás tú?", "Esto se pone serio. Demuestra tu nivel."],
      BotLevel.expert: ["Has llegado muy lejos... pero aquí acaba tu racha.", "Solo los mejores me rozan. ¿Te atreves?"],
    },
    'en': {
      BotLevel.easy: ["Let's play! I won't make it too easy 😉", "Ready? Let's see how many words you find!"],
      BotLevel.medium: ["Get ready: I'm giving nothing away today.", "Let's see what you can do with letters."],
      BotLevel.hard: ["Few have beaten me. Will you?", "This gets serious now. Show your level."],
      BotLevel.expert: ["You've come far... but your streak ends here.", "Only the best come close. Do you dare?"],
    },
    'fr': {
      BotLevel.easy: ["Jouons ! Je ne te faciliterai pas trop la tâche 😉", "Prêt ? Voyons combien de mots tu trouves !"],
      BotLevel.medium: ["Prépare-toi : aujourd'hui je ne lâche rien.", "Voyons ce que tu sais faire avec les lettres."],
      BotLevel.hard: ["Peu m'ont battu. Et toi ?", "Ça devient sérieux. Montre ton niveau."],
      BotLevel.expert: ["Tu es allé loin... mais ta série s'arrête ici.", "Seuls les meilleurs m'approchent. Oseras-tu ?"],
    },
    'de': {
      BotLevel.easy: ["Spielen wir! Ich mach's dir nicht zu leicht 😉", "Bereit? Mal sehen, wie viele Wörter du findest!"],
      BotLevel.medium: ["Mach dich bereit: heute schenke ich nichts her.", "Mal sehen, was du mit Buchstaben kannst."],
      BotLevel.hard: ["Wenige haben mich besiegt. Du auch?", "Jetzt wird es ernst. Zeig dein Können."],
      BotLevel.expert: ["Du bist weit gekommen... doch hier endet deine Serie.", "Nur die Besten kommen nah. Wagst du es?"],
    },
    'pt': {
      BotLevel.easy: ["Vamos jogar! Não vou facilitar muito 😉", "Pronto? Vamos ver quantas palavras encontras!"],
      BotLevel.medium: ["Prepara-te: hoje não dou nada de borla.", "Vejamos o que sabes fazer com as letras."],
      BotLevel.hard: ["Poucos me venceram. Serás tu?", "Agora fica sério. Mostra o teu nível."],
      BotLevel.expert: ["Chegaste longe... mas a tua série acaba aqui.", "Só os melhores chegam perto. Atreves-te?"],
    },
  };

  static const Map<String, Map<String, List<String>>> _byLang = {
    'es': {
      'bot_easy_1': ["Solo soy un garabato... ¡pero hasta un borrón deletrea mejor que tú!", "¡Vamos a llenar esto de letras! Apuesto a que las mías valen más.", "Garabato, garabato, ¡a ganar! ¿Listo para perder contra un dibujo?"],
      'bot_easy_2': ["¡Hola! Estoy hecho de letras, ¿adivinas quién las encuentra antes?", "Pequeño pero matón: ¡desayuno palabras!", "Deletreemos juntos... ¡y luego deletreo mejor que tú!"],
      'bot_easy_3': ["Eco... eco... ¿dijiste que ganarías? ¿ganarías? Lo dudo...", "Lo que encuentres, lo encontraré otra vez... y otra...", "¡Hola-la-la! ¿Listo para repetir mi victoria?"],
      'bot_easy_4': ["Es una verdad universalmente reconocida que esto lo gano yo.", "Qué encantador que lo intentes. Continúa, me resulta divertido.", "Una palabra bien puesta vale por mil. ¿Comenzamos?"],
      'bot_easy_5': ["La palabra exacta le gana a la casi-exacta, como el rayo a la luciérnaga.", "No tuve tiempo de buscar pocas palabras, así que encontré muchas.", "Adelante, inténtalo. Las noticias de mi derrota son muy exageradas."],
      'bot_medium_1': ["Guardo cada palabra en mis circuitos. ¿Cuáles encontrarás tú siquiera?", "Página a página, las conozco todas. Tu turno, novato.", "Definición de derrota: mira tu nombre tras esta partida."],
      'bot_medium_2': ["Las palabras son mi reino, y tú estás invadiéndolo.", "Tejo sílabas por deporte. ¿Quieres perder con elegancia?", "Cada letra me obedece. Veamos si te obedecen a ti."],
      'bot_medium_3': ["Mi pluma ha escrito rivales más fieros que tú.", "La tinta nunca se agota, y mis palabras tampoco.", "Déjame firmar tu derrota con una rúbrica."],
      'bot_medium_4': ["Tejo las letras en trampas. Cuidado dónde pisas.", "Hilo a hilo, desharé tu puntuación.", "Cada palabra es un nudo. Los ato más rápido que tú."],
      'bot_medium_5': ["Y así el jugador se enfrentó a Narrus... y el relato acabó mal. Para él.", "Cada partida es una historia. Yo siempre escribo el final.", "Capítulo uno: lo intentas. Capítulo dos: gano."],
      'bot_hard_1': ["Y el cuervo dijo: tu victoria... nunca más.", "¿Oyes ese golpeteo? Es tu puntuación, desvaneciéndose.", "Escruto el tablero en lo profundo y solo hallo tu derrota."],
      'bot_hard_2': ["En el Aleph veo todas las palabras a la vez, incluidas las que se te escaparán.", "El infinito cabe en un punto. Tu derrota cabe en esta partida.", "Ya he leído todas las partidas que podrías jugar."],
      'bot_hard_3': ["Qué pintoresco, un retador. Procura no avergonzarte.", "Solo me bato por diversión. La tuya, lamentablemente, será breve.", "Palabras nobles para mentes nobles. Yo las tomo; tú mira."],
      'bot_hard_4': ["En metro y rima sellaré tu suerte, verso a verso.", "Solo hablo en versos, y cada verso te vence.", "Tu puntuación ni siquiera rima. ¿La mía? Pura poesía."],
      'bot_expert_1': ["Abandona toda esperanza de ganar, tú que entras aquí.", "He cruzado todos los círculos de las palabras. Tú estás en la puerta.", "Mi viaje me forjó. Tu derrota es solo un paso más."],
      'bot_expert_2': ["Dos almas habitan en mí, y ambas quieren vencerte.", "No vendería nada por esta victoria; ya es mía.", "¡Más luz, más palabras! Y menos esperanza para ti."],
      'bot_expert_3': ["Los poetas me suplicaban una sola palabra. Tú te enfrentas a todas.", "Soy la chispa tras cada verso jamás escrito. Sorpréndeme... si puedes.", "La inspiración no tiene rival. Y aun así, aquí estás, intentándolo."],
    },
    'en': {
      'bot_easy_1': ["I'm just a doodle... but even a scribble out-spells you!", "Let's make a mess of letters — bet mine spell more than yours!", "Squiggle, scribble, win! Ready to lose to a drawing?"],
      'bot_easy_2': ["Hi! I'm made of letters, so guess who finds them faster?", "Tiny but mighty — I eat words for breakfast!", "Let's spell together... and then I'll spell better!"],
      'bot_easy_3': ["Echo... echo... did you say you'd win? win? I doubt it...", "Whatever you find, I'll find it again... and again...", "Hello-llo-llo! Ready to repeat my victory?"],
      'bot_easy_4': ["It is a truth universally acknowledged that I shall win this.", "How charming that you try. Do continue; I find it amusing.", "A word well placed is worth a thousand. Shall we begin?"],
      'bot_easy_5': ["The right word beats the almost-right word, like lightning beats a bug.", "I didn't have time to find few words, so I found a lot.", "Go ahead and guess. Reports of my defeat are greatly exaggerated."],
      'bot_medium_1': ["I hold every word in my circuits. Which ones will you even find?", "Page by page, I know them all. Your move, novice.", "Definition of defeat: see your name after this match."],
      'bot_medium_2': ["Words are my kingdom, and you're trespassing.", "I weave syllables for sport. Care to lose beautifully?", "Every letter obeys me. Let's see if they obey you."],
      'bot_medium_3': ["My quill has written sharper foes than you.", "Ink never runs dry, and neither do my words.", "Let me sign your defeat with a flourish."],
      'bot_medium_4': ["I weave letters into traps. Mind your step.", "Thread by thread, I'll unravel your score.", "Every word is a knot. I tie them faster than you."],
      'bot_medium_5': ["And so the player faced Narrus... and the tale ended badly. For them.", "Every match is a story. I always write the ending.", "Chapter one: you try. Chapter two: I win."],
      'bot_hard_1': ["And the raven said: your victory... nevermore.", "Hear that tapping? It's your score, fading.", "Deep into the board I peer, and find only your defeat."],
      'bot_hard_2': ["In the Aleph I see every word at once — including the ones you'll miss.", "Infinity fits in a single point. Your defeat fits in this match.", "I have already read every game you could play."],
      'bot_hard_3': ["How quaint, a challenger. Do try not to embarrass yourself.", "I duel only for amusement. Yours, sadly, is brief.", "Noble words for noble minds. I'll keep them; you may watch."],
      'bot_hard_4': ["In meter and rhyme I'll seal your doom — line by line.", "I speak only in verses, and every verse beats you.", "Your score won't even scan. Mine? Pure poetry."],
      'bot_expert_1': ["Abandon all hope of winning, you who enter here.", "I have crossed every circle of words. You stand at the gate.", "My journey forged me. Your defeat is but one more step."],
      'bot_expert_2': ["Two souls live in me — both want to defeat you.", "I would sell nothing for this victory; it is already mine.", "More light, more words! And less of your hope."],
      'bot_expert_3': ["Poets begged me for a single word. You face all of them.", "I am the spark behind every verse ever written. Impress me... if you can.", "Inspiration has no rival. Yet here you are, trying."],
    },
    'fr': {
      'bot_easy_1': ["Je ne suis qu'un gribouillis... mais même un gribouillis épelle mieux que toi !", "Mettons le bazar avec les lettres — je parie que les miennes valent plus !", "Gribouille, gribouille, gagne ! Prêt à perdre contre un dessin ?"],
      'bot_easy_2': ["Salut ! Je suis fait de lettres, devine qui les trouve plus vite ?", "Petit mais costaud — je mange des mots au petit-déj !", "Épelons ensemble... et ensuite j'épelle mieux !"],
      'bot_easy_3': ["Écho... écho... tu as dit que tu gagnerais ? gagnerais ? J'en doute...", "Ce que tu trouves, je le retrouve... encore et encore...", "Allô-ô-ô ! Prêt à répéter ma victoire ?"],
      'bot_easy_4': ["C'est une vérité universellement reconnue que je vais gagner.", "Comme c'est charmant que tu essaies. Continue, cela m'amuse.", "Un mot bien placé en vaut mille. Commençons-nous ?"],
      'bot_easy_5': ["Le mot juste bat le mot presque juste, comme la foudre bat la luciole.", "Je n'ai pas eu le temps d'en trouver peu, alors j'en ai trouvé beaucoup.", "Vas-y, devine. Les nouvelles de ma défaite sont très exagérées."],
      'bot_medium_1': ["Je garde chaque mot dans mes circuits. Lesquels trouveras-tu seulement ?", "Page après page, je les connais tous. À toi, novice.", "Définition de défaite : vois ton nom après ce match."],
      'bot_medium_2': ["Les mots sont mon royaume, et tu y entres sans permission.", "Je tisse des syllabes pour le sport. Envie de perdre avec élégance ?", "Chaque lettre m'obéit. Voyons si elles t'obéissent."],
      'bot_medium_3': ["Ma plume a écrit des rivaux plus féroces que toi.", "L'encre ne se tarit jamais, et mes mots non plus.", "Laisse-moi signer ta défaite d'un paraphe."],
      'bot_medium_4': ["Je tisse les lettres en pièges. Attention où tu marches.", "Fil après fil, je déferai ton score.", "Chaque mot est un nœud. Je les noue plus vite que toi."],
      'bot_medium_5': ["Et ainsi le joueur affronta Narrus... et l'histoire finit mal. Pour lui.", "Chaque partie est une histoire. C'est moi qui écris la fin.", "Chapitre un : tu essaies. Chapitre deux : je gagne."],
      'bot_hard_1': ["Et le corbeau dit : ta victoire... jamais plus.", "Entends ce tapotement ? C'est ton score qui s'efface.", "Je scrute le plateau au plus profond, et n'y trouve que ta défaite."],
      'bot_hard_2': ["Dans l'Aleph je vois tous les mots à la fois — y compris ceux qui t'échapperont.", "L'infini tient dans un seul point. Ta défaite tient dans ce match.", "J'ai déjà lu toutes les parties que tu pourrais jouer."],
      'bot_hard_3': ["Comme c'est pittoresque, un prétendant. Tâche de ne pas te ridiculiser.", "Je ne me bats que pour l'amusement. Le tien, hélas, sera bref.", "Des mots nobles pour des esprits nobles. Je les prends ; regarde."],
      'bot_hard_4': ["En mètre et en rime je scellerai ton sort, vers après vers.", "Je ne parle qu'en vers, et chaque vers te bat.", "Ton score ne rime à rien. Le mien ? Pure poésie."],
      'bot_expert_1': ["Abandonne tout espoir de gagner, toi qui entres ici.", "J'ai traversé tous les cercles des mots. Tu n'es qu'au seuil.", "Mon voyage m'a forgé. Ta défaite n'est qu'un pas de plus."],
      'bot_expert_2': ["Deux âmes vivent en moi — toutes deux veulent te vaincre.", "Je ne vendrais rien pour cette victoire ; elle est déjà mienne.", "Plus de lumière, plus de mots ! Et moins de ton espoir."],
      'bot_expert_3': ["Les poètes me suppliaient pour un seul mot. Tu les affrontes tous.", "Je suis l'étincelle derrière chaque vers jamais écrit. Impressionne-moi... si tu peux.", "L'inspiration n'a pas de rival. Et pourtant, te voilà, à essayer."],
    },
    'de': {
      'bot_easy_1': ["Ich bin nur ein Gekritzel... doch selbst ein Kritzel buchstabiert besser als du!", "Machen wir Chaos mit Buchstaben — meine zählen bestimmt mehr!", "Kritzel, kritzel, Sieg! Bereit, gegen eine Zeichnung zu verlieren?"],
      'bot_easy_2': ["Hallo! Ich bestehe aus Buchstaben — rate, wer sie schneller findet?", "Klein, aber oho — ich frühstücke Wörter!", "Buchstabieren wir zusammen... und dann buchstabiere ich besser!"],
      'bot_easy_3': ["Echo... Echo... sagtest du, du gewinnst? gewinnst? Ich bezweifle es...", "Was du findest, finde ich noch mal... und noch mal...", "Hallo-llo-llo! Bereit, meinen Sieg zu wiederholen?"],
      'bot_easy_4': ["Es ist eine allgemein anerkannte Wahrheit, dass ich das gewinne.", "Wie reizend, dass du es versuchst. Nur weiter, es amüsiert mich.", "Ein gut gesetztes Wort wiegt tausend auf. Fangen wir an?"],
      'bot_easy_5': ["Das richtige Wort schlägt das fast richtige wie der Blitz das Glühwürmchen.", "Ich hatte keine Zeit für wenige Wörter, also fand ich viele.", "Nur zu, rate. Die Gerüchte über meine Niederlage sind stark übertrieben."],
      'bot_medium_1': ["Ich trage jedes Wort in meinen Schaltkreisen. Welche findest du überhaupt?", "Seite für Seite kenne ich sie alle. Du bist dran, Neuling.", "Definition von Niederlage: dein Name nach diesem Spiel."],
      'bot_medium_2': ["Wörter sind mein Königreich, und du dringst ein.", "Ich webe Silben zum Vergnügen. Lust, schön zu verlieren?", "Jeder Buchstabe gehorcht mir. Mal sehen, ob sie dir gehorchen."],
      'bot_medium_3': ["Meine Feder hat schärfere Gegner als dich geschrieben.", "Tinte versiegt nie, und meine Wörter auch nicht.", "Lass mich deine Niederlage mit Schnörkel unterschreiben."],
      'bot_medium_4': ["Ich webe Buchstaben zu Fallen. Pass auf, wohin du trittst.", "Faden für Faden löse ich deine Punkte auf.", "Jedes Wort ist ein Knoten. Ich knüpfe sie schneller als du."],
      'bot_medium_5': ["Und so trat der Spieler gegen Narrus an... und die Geschichte endete schlecht. Für ihn.", "Jedes Spiel ist eine Geschichte. Das Ende schreibe stets ich.", "Kapitel eins: du versuchst es. Kapitel zwei: ich gewinne."],
      'bot_hard_1': ["Und der Rabe sprach: dein Sieg... nimmermehr.", "Hörst du das Klopfen? Es ist deine Punktzahl, die schwindet.", "Tief ins Brett spähe ich und finde nur deine Niederlage."],
      'bot_hard_2': ["Im Aleph sehe ich alle Wörter zugleich — auch die, die du verpasst.", "Die Unendlichkeit passt in einen Punkt. Deine Niederlage in dieses Spiel.", "Ich habe bereits jedes Spiel gelesen, das du spielen könntest."],
      'bot_hard_3': ["Wie putzig, ein Herausforderer. Versuche, dich nicht zu blamieren.", "Ich duelliere mich nur zum Vergnügen. Deins ist leider kurz.", "Edle Worte für edle Geister. Ich nehme sie; sieh du nur zu."],
      'bot_hard_4': ["In Versmaß und Reim besiegle ich dein Schicksal — Zeile für Zeile.", "Ich spreche nur in Versen, und jeder Vers schlägt dich.", "Deine Punktzahl reimt sich nicht mal. Meine? Reine Poesie."],
      'bot_expert_1': ["Lass alle Hoffnung auf den Sieg fahren, der du hier eintrittst.", "Ich durchschritt jeden Kreis der Wörter. Du stehst am Tor.", "Meine Reise hat mich geschmiedet. Deine Niederlage ist nur ein Schritt."],
      'bot_expert_2': ["Zwei Seelen wohnen in mir — beide wollen dich besiegen.", "Ich verkaufte nichts für diesen Sieg; er ist schon mein.", "Mehr Licht, mehr Wörter! Und weniger von deiner Hoffnung."],
      'bot_expert_3': ["Dichter flehten mich um ein einziges Wort an. Du trittst gegen alle an.", "Ich bin der Funke hinter jedem je geschriebenen Vers. Beeindrucke mich... wenn du kannst.", "Inspiration hat keinen Rivalen. Und doch bist du hier und versuchst es."],
    },
    'pt': {
      'bot_easy_1': ["Sou só um rabisco... mas até um borrão soletra melhor que tu!", "Vamos encher isto de letras — aposto que as minhas valem mais!", "Rabisca, rabisca, ganha! Pronto para perder contra um desenho?"],
      'bot_easy_2': ["Olá! Sou feito de letras, adivinhas quem as encontra mais depressa?", "Pequeno mas valente — como palavras ao pequeno-almoço!", "Vamos soletrar juntos... e depois soletro melhor!"],
      'bot_easy_3': ["Eco... eco... disseste que ias ganhar? ganhar? Duvido...", "O que encontrares, encontro outra vez... e outra...", "Olá-lá-lá! Pronto para repetir a minha vitória?"],
      'bot_easy_4': ["É uma verdade universalmente reconhecida que isto ganho eu.", "Que encantador que tentes. Continua, acho graça.", "Uma palavra bem colocada vale por mil. Começamos?"],
      'bot_easy_5': ["A palavra certa vence a quase-certa, como o relâmpago vence o pirilampo.", "Não tive tempo de achar poucas palavras, por isso achei muitas.", "Força, adivinha. As notícias da minha derrota são muito exageradas."],
      'bot_medium_1': ["Guardo cada palavra nos meus circuitos. Quais encontrarás tu sequer?", "Página a página, conheço-as todas. É a tua vez, novato.", "Definição de derrota: vê o teu nome depois deste jogo."],
      'bot_medium_2': ["As palavras são o meu reino, e tu estás a invadi-lo.", "Teço sílabas por desporto. Queres perder com elegância?", "Cada letra me obedece. Vejamos se te obedecem a ti."],
      'bot_medium_3': ["A minha pena escreveu rivais mais ferozes que tu.", "A tinta nunca seca, e as minhas palavras também não.", "Deixa-me assinar a tua derrota com floreado."],
      'bot_medium_4': ["Teço as letras em armadilhas. Cuidado onde pisas.", "Fio a fio, desfarei a tua pontuação.", "Cada palavra é um nó. Ato-os mais depressa que tu."],
      'bot_medium_5': ["E assim o jogador enfrentou Narrus... e a história acabou mal. Para ele.", "Cada jogo é uma história. Sou eu que escrevo o final.", "Capítulo um: tu tentas. Capítulo dois: eu ganho."],
      'bot_hard_1': ["E o corvo disse: a tua vitória... nunca mais.", "Ouves esse bater? É a tua pontuação a desvanecer-se.", "Perscruto o tabuleiro nas profundezas e só encontro a tua derrota."],
      'bot_hard_2': ["No Aleph vejo todas as palavras de uma vez — incluindo as que te escaparão.", "O infinito cabe num só ponto. A tua derrota cabe neste jogo.", "Já li todos os jogos que poderias jogar."],
      'bot_hard_3': ["Que pitoresco, um desafiante. Tenta não te envergonhar.", "Só me bato por diversão. A tua, infelizmente, será breve.", "Palavras nobres para mentes nobres. Eu fico com elas; tu observa."],
      'bot_hard_4': ["Em métrica e rima selarei o teu destino, verso a verso.", "Só falo em versos, e cada verso te vence.", "A tua pontuação nem rima. A minha? Pura poesia."],
      'bot_expert_1': ["Abandona toda a esperança de ganhar, tu que entras aqui.", "Atravessei todos os círculos das palavras. Tu estás à porta.", "A minha viagem forjou-me. A tua derrota é só mais um passo."],
      'bot_expert_2': ["Duas almas habitam em mim — ambas querem vencer-te.", "Não venderia nada por esta vitória; já é minha.", "Mais luz, mais palavras! E menos da tua esperança."],
      'bot_expert_3': ["Os poetas imploravam-me uma só palavra. Tu enfrentas todas.", "Sou a faísca por trás de cada verso já escrito. Impressiona-me... se conseguires.", "A inspiração não tem rival. E ainda assim, aqui estás, a tentar."],
    },
  };
}
