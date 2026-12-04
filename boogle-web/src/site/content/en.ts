import type { SiteContent } from '../types'

export const en: SiteContent = {
  promo: {
    badge: 'ADS REMOVED',
    strip: 'Join before 31 December and get Premium free forever.',
    title: 'Goodbye, ads. And free Premium for life.',
    desc: 'LETRIXA no longer shows ads: no banners, no ads between games. And everyone who joins before 31 December — existing and new players — gets Premium free forever, with no payment and no sign-up. Anyone who arrives later will have to buy it.',
    points: ['Private leagues', 'Rooms for up to 10 players', 'Unlimited multiplayer', 'Name without suffix', 'Exclusive bots', 'Cloud backup'],
    cta: 'Download free on Google Play',
  },
  ui: {
    skipToContent: 'Skip to content',
    menu: 'Menu',
    language: 'Language',
    navGames: 'Main menu',
    navHowToPlay: 'How to play',
    downloadTpl: 'Download {app}',
    playBadgeTop: 'Get it on',
    discoverTpl: 'Discover {app}',
    joinWaitlist: 'Join the waitlist',
    statusFree: 'Free on Google Play',
    statusBeta: 'Closed beta',
    statusNew: 'New',
    breadcrumbHome: 'Home',
    onThisPage: 'On this page',
    faqTitle: 'Frequently asked questions',
    relatedTitle: 'Keep exploring',
    footerTagline: 'Free word games for Android: find words, challenge your friends and climb the rankings.',
    footerGames: 'Games',
    footerGuides: 'Guides',
    footerLegal: 'Legal',
    browserDemo: 'Try a board in your browser',
    privacy: 'Privacy policy',
    terms: 'Terms',
    deleteAccount: 'Delete account',
    contact: 'Contact',
    legalDesc: {
      privacy: 'How LETRIXA collects, uses and protects your data: what stays on your phone, what is stored on our servers and your rights under the GDPR.',
      terms: 'Terms and conditions for using LETRIXA: permitted use, Premium purchases, multiplayer rules and limitation of liability.',
      deleteAccount: 'How to delete your LETRIXA account and all its data, from the app or by email, and exactly what gets deleted.',
    },
    notFoundTitle: 'Page not found',
    notFoundDesc: 'This page got lost somewhere on the board. Go back to the home page or pick your language.',
    notFoundCta: 'Back to home',
  },

  home: {
    title: 'Free Crossword & Word Games for Android | Wexel & LETRIXA',
    description: 'Free word games for Android: Wexel, crosswords solved with a letter wheel plus a daily challenge; LETRIXA, a Boggle-style board with ranked duels; and LexiBlitz.',
    eyebrow: 'Word games · Android',
    h1: 'Free crossword and word games for Android',
    lead: 'Three games, three ways to play with words. Wexel is our crossword game: swipe the letters of a wheel to fill in the crossword, with no ads and no internet needed. LETRIXA is a Boggle-style letter board with real-time 1v1 matches. LexiBlitz is all about speed: required letters, banned letters and a ticking clock.',
    wexel: {
      kind: 'Crosswords',
      tagline: 'Swipe across the wheel. Fill in the crossword.',
      desc: 'Link the letters of a six- or seven-letter wheel to build words and complete small crosswords. No clues and no timer: the wheel itself is the hint. Free, with no ads and no internet needed.',
      points: ['450 free crossword puzzles in 45 worlds', 'Daily challenge: one 7-letter word in 5 tries', 'The Forge roguelike, ranked 1v1 duels and rooms with friends', 'No ads, no purchases, no account'],
    },
    letrixa: {
      tagline: 'Find words on the board. Beat your friends.',
      desc: 'Link neighboring letters to build words before time runs out — solo, against 17 bots or against real players, in 12 language versions.',
      points: ['Real-time 1v1 matchmaking with ELO', 'Private rooms and duels by link', 'A 7-letter word challenge every day'],
    },
    lexiblitz: {
      tagline: 'Build words fast. Win the round.',
      desc: 'Every round reveals letters you must use in order and letters you can’t use at all. Chain quick, valid words to unleash the Vortex multiplier.',
      points: ['300 campaign levels', 'Real-time Arena and daily tournaments', '7 languages, each with its own dictionary'],
    },
    compareTitle: 'Which word game is right for you?',
    compareLead: 'All three are free to play. The difference is the pace and the kind of challenge.',
    compareRows: [
      { label: 'How you play', letrixa: 'Link adjacent letters on a 4×4, 5×5 or 6×6 board', lexiblitz: 'Type words that follow each round’s letter rules', wexel: 'Swipe across a letter wheel to fill in a crossword' },
      { label: 'Pace', letrixa: '1 to 2 minutes per board, or no timer at all', lexiblitz: 'Rounds of a few seconds; fast words score double', wexel: 'No timer: every crossword at your own pace' },
      { label: 'With other people', letrixa: 'Ranked 1v1, rooms with friends and duels by link', lexiblitz: 'Real-time Arena, private rooms and turn-based duels', wexel: 'Ranked 1v1 duels, rooms of up to 5 and the live Forge' },
      { label: 'Daily challenge', letrixa: 'Find a 7-letter word in 5 attempts', lexiblitz: 'The same puzzle for everyone, with streaks', wexel: 'One 7-letter word in 5 tries, with streaks' },
      { label: 'Languages', letrixa: '12 language versions', lexiblitz: '7 languages', wexel: '5 languages' },
    ],
    compareAvailability: 'Availability',
    guidesTitle: 'Learn LETRIXA: rules, modes and tips',
    learnTitle: 'Learn to play: rules, modes and tips',
    learnLead: 'Guides for all three games: Wexel’s crosswords, LETRIXA’s scoring table and LexiBlitz’s letter rules.',
    wexelGuides: [
      { title: 'Free crosswords with Wexel', desc: 'How to solve a crossword with no clues, using only the letter wheel, and what golden levels are.' },
      { title: 'Wexel’s daily challenge', desc: 'One seven-letter word, five tries, and the same puzzle for everyone each day.' },
      { title: 'The Forge, a roguelike word game', desc: 'Rounds with limited plays, points per letter and an upgrade to pick between rounds.' },
    ],
    lexiGuides: [
      { title: 'How to play LexiBlitz', desc: 'Blue letters in order, red letters banned, the Vortex and the golden letter.' },
      { title: 'LexiBlitz game modes', desc: 'Campaign, real-time Arena, tournaments, daily challenge, rooms and power cards.' },
      { title: 'LexiBlitz FAQ', desc: 'Price, languages, playing with friends and the daily challenge.' },
    ],
    whyTitle: 'Made for people who love words',
    why: [
      { title: 'Real dictionaries in every language', desc: 'Each language has its own word list and letter distribution, so you always play in the language you actually speak.' },
      { title: 'Free, with no subscriptions', desc: 'All three games are free to play. Wexel and LETRIXA have no ads, and LETRIXA’s Premium is a one-time purchase — never a monthly fee.' },
      { title: 'Independent, made in Spain', desc: 'Wexel, LETRIXA and LexiBlitz are designed and built by an independent developer in Ponferrada, Spain, and updated regularly.' },
    ],
    faq: [
      { q: 'What is Wexel?', a: 'A crossword game with a letter wheel: you swipe across six or seven letters to build the words that fill a small crossword. It has 450 levels in English (700 in Spanish), a daily challenge, the Forge and 1v1 duels, and it works offline.' },
      { q: 'Are Wexel, LETRIXA and LexiBlitz free?', a: 'Yes. Wexel is truly free: no ads, no purchases and no subscriptions. LETRIXA is free on Google Play and no longer has ads; plus, anyone who joins before 31 December gets Premium free forever. LexiBlitz is also completely free to play.' },
      { q: 'Can I play on iPhone or on a computer?', a: 'Not yet. All three games are Android apps for now, and there is no iOS version.' },
      { q: 'Which game should I start with?', a: 'If you like crosswords and a relaxed pace, start with Wexel. If you enjoy hunting for hidden words in a grid, try [LETRIXA](page:letrixa). If you prefer quick reflexes and short rounds, go for LexiBlitz. All three let you challenge your friends.' },
      { q: 'In which languages can I play?', a: 'Wexel is available in English (US and UK), Spanish, Portuguese (Brazil and Portugal), French and Italian. LETRIXA has 12 language versions: Spanish, English (US and UK), French, German, Italian, Portuguese (Brazil and Portugal), Dutch, Indonesian, Turkish and Polish. LexiBlitz is available in Spanish, English, German, French, Italian, Portuguese and Turkish.' },
    ],
    ctaTitle: 'Pick a game and start playing',
    ctaDesc: 'None of them asks you to sign up before you play. Start with Wexel’s crosswords, or discover LETRIXA and LexiBlitz.',
  },

  letrixa: {
    title: 'LETRIXA: Free Word Game – Make Words from Letters Online',
    description: 'Make words from letters on 4×4 to 6×6 boards, like a word search against the clock. Real-time 1v1 with ELO, rooms with friends, 17 bots and a word of the day.',
    eyebrow: 'Free word game for Android',
    h1: 'LETRIXA: the Boggle-style word game you play with friends',
    lead: 'Connect neighboring letters to form words before the clock runs out. Train alone or against bots, climb the ELO ladder in real-time 1v1 matches and keep your streak alive with a new 7-letter word every day.',
    stats: [
      { value: '12', label: 'languages' },
      { value: '100', label: 'achievements' },
      { value: '17', label: 'bots' },
      { value: '11', label: 'ELO leagues' },
    ],
    howTitle: 'How to play LETRIXA',
    howLead: 'The rules fit in three steps. The full rules, scoring table and tips are in our [Boggle-style game guide](page:howToPlay).',
    howSteps: [
      { title: 'Link letters', desc: 'Tap or drag across letters that touch each other — horizontally, vertically or diagonally. Each tile can only be used once per word.' },
      { title: 'Form valid words', desc: 'Words need at least three letters and must be in the dictionary of the language you’re playing. Valid words light up green.' },
      { title: 'Go for long words', desc: 'A 3-letter word is worth 1 point; an 8-letter word is worth 15. Longer words pay off, so look for prefixes and endings.' },
    ],
    modesTitle: 'Six ways to play',
    modesLead: 'Alone, against bots, against the clock or against real people. You choose how to compete.',
    modes: [
      { tag: 'Ranked · ELO', title: 'Real-time 1v1', desc: 'We match you with a player of a similar level and you play live, round by round. Every match moves your ELO rating.', guide: 'competitive' },
      { tag: 'Up to 4 players (10 with Premium)', title: 'Rooms with friends', desc: 'Create a room, share the code or QR and play 1 to 5 rounds on the same board with a live scoreboard.', guide: 'friends' },
      { tag: 'Async 1v1', title: 'Duels', desc: 'Challenge a friend with a link. You both play the same board whenever you can, and the higher score wins.', guide: 'friends' },
      { tag: '17 opponents', title: 'Bot mode', desc: 'Face 17 bots with their own personality, from easy to expert, and win up to three stars against each one.', guide: 'offline' },
      { tag: 'One word a day', title: 'Daily challenge', desc: 'Find the hidden 7-letter word in five attempts. It’s the same word for everyone who plays in your language.', guide: 'daily' },
      { tag: 'Practice', title: 'Solo mode', desc: 'Classic, Infinite or Explorer mode on 4×4, 5×5 and 6×6 boards, at your own pace.', guide: 'howToPlay' },
    ],
    featuresTitle: 'Everything around the game',
    features: [
      { title: 'Global and per-language rankings', desc: 'Climb from Initiate to Legend across 11 leagues. Seasons last three months, and the top 3 in each language earn a badge.' },
      { title: 'Friends list', desc: 'Add friends with a link, see their ELO and challenge them to a duel whenever you like.' },
      { title: 'Private leagues', desc: 'A Premium player creates the league and your friends join with a 6-character code, even on the free version.' },
      { title: '100 achievements and 15 levels', desc: 'Unlock achievements for words, streaks, duels and bots, and level up as you find more words.' },
      { title: 'No forced sign-up', desc: 'Start playing right away. You only need an account to buy Premium and sync your progress.' },
      { title: 'Tap or drag', desc: 'Pick the input style you prefer, with sound effects, haptics and a hint button when you get stuck.' },
    ],
    premiumTitle: 'Premium: one payment, no subscription',
    premiumDesc: 'LETRIXA is free and ad-free. If you want more, Premium is a single payment (€4.99 in the eurozone) that lasts five years. Anyone who joins before 31 December gets it free forever.',
    premiumPoints: ['Unlimited multiplayer (free: 15 games a day)', 'Rooms for up to 10 players', 'Create private leagues', 'Exclusive bots', 'Progress saved in the cloud'],
    languagesTitle: 'Play in 12 language versions',
    languagesDesc: 'Each version has its own dictionary and letter distribution, so the boards feel natural in every language. Rankings are separated by language too.',
    faq: [
      { q: 'Is LETRIXA free?', a: 'Yes. LETRIXA is free to download and play, with no ads. Premium is an optional one-time payment that unlocks extras for five years, but anyone who joins before 31 December gets it free forever.' },
      { q: 'Do I need an account?', a: 'No. You can start playing instantly. An account is only needed to buy Premium and keep your progress across devices.' },
      { q: 'Does LETRIXA work offline?', a: 'Practice, bot mode and the daily challenge can be played without a connection. Real-time 1v1, rooms, duels and rankings need internet. More in our [offline word game guide](page:offline).' },
      { q: 'Is there an iPhone version?', a: 'Not yet. For now LETRIXA is only available on Android, through Google Play.' },
      { q: 'How does scoring work?', a: 'Each word scores by length: 3 letters = 1 point, 4 = 3, 5 = 5, 6 = 7, 7 = 10 and 8 or more = 15.' },
      { q: 'Is LETRIXA the same as Boggle?', a: 'No. LETRIXA is an original game inspired by the classic letter-grid format, with online multiplayer, ELO rankings and dictionaries in 12 language versions. It is not affiliated with Boggle or Hasbro.' },
    ],
    ctaTitle: 'Ready to find some words?',
    ctaDesc: 'Download LETRIXA for free on Android and challenge your friends today.',
  },

  guides: {
    howToPlay: {
      title: 'Boggle-Style Word Game Online: Rules & Tips | LETRIXA',
      description: 'How to play a Boggle-style word game online: rules, scoring, 4×4 to 6×6 boards and tips to find more words. Play free with friends on LETRIXA.',
      crumb: 'Rules and tips',
      card: { title: 'How to play a Boggle-style word game', desc: 'Rules, scoring table, board sizes and tips to find more words.' },
      eyebrow: 'Rules · scoring · tips',
      h1: 'How to play a Boggle-style word game online',
      lead: 'If you’ve ever played the classic letter-cube game, you already know the idea: find as many words as you can in a grid of letters before time runs out. Here’s how it works in LETRIXA, with online opponents and dictionaries in 12 language versions.',
      sections: [
        {
          id: 'what',
          h2: 'What is a Boggle-style game?',
          body: [
            'It’s a word search with a twist: the words aren’t hidden in straight lines. You build them yourself by linking letters that touch each other on a square board. The more words you find — and the longer they are — the more points you score.',
            'LETRIXA takes that format to your phone. There are no dice to shake, no sand timer and no arguing over whether a word counts: the game checks every word against the dictionary instantly.',
          ],
        },
        {
          id: 'rules',
          h2: 'The rules',
          body: ['Every board follows the same simple rules:'],
          list: [
            'Link letters that are next to each other: horizontally, vertically or **diagonally**.',
            'Use each tile **only once** in the same word.',
            'Words must have **at least 3 letters**.',
            'Only words in the dictionary of the language you’re playing count.',
            'Tap the letters one by one or drag your finger across them — whichever you prefer.',
          ],
        },
        {
          id: 'scoring',
          h2: 'Scoring: why long words matter',
          body: ['Points grow much faster than word length, so a single long word can be worth more than several short ones.'],
          table: {
            head: ['Word length', 'Points'],
            rows: [['3 letters', '1'], ['4 letters', '3'], ['5 letters', '5'], ['6 letters', '7'], ['7 letters', '10'], ['8 letters or more', '15']],
          },
        },
        {
          id: 'boards',
          h2: 'Board sizes and practice modes',
          body: [
            'In solo practice you choose a 4×4, 5×5 or 6×6 board. In Classic mode the timer depends on the size: 1 minute for 4×4, 1 minute 30 seconds for 5×5 and 2 minutes for 6×6. Bigger boards hide more words, and longer ones.',
          ],
          list: [
            '**Classic**: a timed round with bonus words.',
            '**Infinite**: no timer, and you can switch boards whenever you like.',
            '**Explorer**: try to find every possible word on the board.',
          ],
        },
        {
          id: 'online',
          h2: 'What’s different from the board game?',
          body: ['The core is the same, but playing online opens up things a cardboard box can’t do:'],
          list: [
            'Real-time 1v1 matches against players of your level, with an [ELO rating](page:competitive).',
            'Private rooms and duels by link to [play with friends](page:friends) wherever they are.',
            'A [daily word challenge](page:daily) with streaks and a season ranking.',
            '17 bots to practice against, even [without an internet connection](page:offline).',
            'Dictionaries in 12 language versions.',
          ],
        },
        {
          id: 'tips',
          h2: 'Tips to find more words',
          list: [
            'Look for common beginnings and endings — RE-, UN-, -ING, -ED, -ER — and build around them.',
            'Don’t forget diagonals: they’re the links most players miss.',
            'When you find a short word, try to extend it. A 4-letter word may hide a 6-letter one.',
            'Vowels are the bridges of the board. When you’re stuck, start from them.',
            'Use the hint button when you’re stuck: it reveals a word that’s on the board.',
          ],
        },
      ],
      faq: [
        { q: 'Do diagonal words count?', a: 'Yes. Letters that touch at the corners are neighbors too, so diagonal links are valid.' },
        { q: 'Can I use the same letter twice in a word?', a: 'Only if that letter appears on two different tiles. A single tile can’t be reused within the same word.' },
        { q: 'Is it free to play?', a: 'Yes, LETRIXA is free on Android. [See everything LETRIXA includes](page:letrixa).' },
      ],
      note: 'Boggle is a registered trademark of Hasbro. LETRIXA is an independent game and is not affiliated with or endorsed by Hasbro.',
    },

    friends: {
      title: 'Word Game to Play with Friends Online | LETRIXA',
      description: 'A multiplayer word game to play with friends: private rooms with a code or QR, duels by link, a friends list and private leagues. Free on Android.',
      crumb: 'Play with friends',
      card: { title: 'Play a word game with friends', desc: 'Private rooms, duels by link, a friends list and private leagues.' },
      eyebrow: 'Multiplayer · rooms · duels',
      h1: 'A multiplayer word game to play with friends',
      lead: 'Whether you’re on the same sofa or in different countries, LETRIXA gives you three ways to play with people you know: live rooms, duels you play in your own time and private leagues.',
      sections: [
        {
          id: 'rooms',
          h2: 'Live rooms with a code or QR',
          body: [
            'Create a room, choose the number of rounds (from 1 to 5) and share the code. Friends sitting next to you can simply scan the QR code on your screen.',
            'Everyone plays the same board at the same time and the ranking updates live. Rooms created by free players hold up to 4 people; Premium players can create rooms for up to 10.',
          ],
        },
        {
          id: 'duels',
          h2: 'Duels: play when it suits you',
          body: [
            'Can’t play at the same time? Send a duel. You share a link or a code, each of you plays the same board whenever you can, and the higher score wins.',
            'A duel stays open for up to a week, and duels also add season points.',
          ],
        },
        {
          id: 'friends-list',
          h2: 'Your friends list',
          body: [
            'Invite friends with a link: when they open it and accept, you both appear in each other’s list. From there you can see their ELO, check the ranking among your friends and challenge them to a duel.',
          ],
        },
        {
          id: 'leagues',
          h2: 'Private leagues for your group',
          body: [
            'For groups that play regularly, a private league adds a leaderboard of your own for 7, 14 or 30 days. A Premium player creates it and shares a 6-character code; anyone can join, even with the free version.',
          ],
        },
        {
          id: 'start',
          h2: 'How to start playing with friends',
          ordered: true,
          list: [
            'Install LETRIXA on your Android phone. It’s free.',
            'Go to multiplayer and create a room, or start a duel.',
            'Send the code, the QR or the link to your friends.',
            'Play the same board and compare your scores.',
          ],
        },
      ],
      faq: [
        { q: 'Do my friends need the app?', a: 'Yes, everyone plays in the LETRIXA app for Android. If a friend opens your invite link without the app installed, they’re taken to Google Play to get it.' },
        { q: 'Can we play in different languages?', a: 'Each room is played in its own language. If your app is set to a different one, LETRIXA warns you before you join and the match uses the room’s language.' },
        { q: 'Is there a limit on games?', a: 'Free players can play 15 multiplayer games a day. Premium removes the limit. Want more competition? Try [ranked 1v1 matches](page:competitive).' },
      ],
    },

    competitive: {
      title: 'Competitive Word Game: Online 1v1 with ELO | LETRIXA',
      description: 'Play ranked 1v1 word matches in real time: matchmaking by ELO, 11 leagues from Initiate to Legend, three-month seasons and per-language rankings.',
      crumb: '1v1 and ELO',
      card: { title: 'Competitive 1v1 word matches with ELO', desc: 'Matchmaking, ELO rating, 11 leagues and seasons.' },
      eyebrow: 'Ranked · real time',
      h1: 'A competitive word game: online 1v1 with ELO',
      lead: 'Looking for more than casual play? In LETRIXA’s ranked mode you face real people of your level, every match counts and your rating decides the league you play in.',
      sections: [
        {
          id: 'matchmaking',
          h2: 'Real-time 1v1 matchmaking',
          body: [
            'Choose your match format and LETRIXA pairs you with a player of a similar level who is looking for the same thing. You play the same board live, round by round, with both scores on screen — and you can send your rival a quick reaction.',
          ],
        },
        {
          id: 'elo',
          h2: 'How the ELO rating works',
          body: [
            'Everyone starts at 1000 ELO. Beating a stronger player earns you more points than beating a weaker one, and losing to a lower-rated player costs more. The number of rounds in the match also scales how much your rating moves.',
            'Only multiplayer matches change your ELO. If you lose your connection when a match ends, the result is recorded when you reconnect.',
          ],
        },
        {
          id: 'leagues',
          h2: '11 leagues, from Initiate to Legend',
          body: ['Your ELO places you in one of eleven leagues, from lowest to highest:'],
          ordered: true,
          list: ['Initiate', 'Apprentice', 'Bronze', 'Silver', 'Gold', 'Sapphire', 'Ruby', 'Diamond', 'Master', 'Grandmaster', 'Legend'],
        },
        {
          id: 'seasons',
          h2: 'Three-month seasons and badges',
          body: [
            'Rankings run in seasons of three months. When a season closes, the top three players in each language earn an exclusive badge.',
          ],
        },
        {
          id: 'rankings',
          h2: 'Global and per-language rankings',
          body: [
            'There’s a global ranking and one for each language, so you compare yourself with people playing the same dictionary. The [daily challenge](page:daily) has its own season ranking too.',
          ],
        },
        {
          id: 'bots',
          h2: 'Warm up against bots',
          body: [
            'Before a ranked match, sharpen your skills against 17 bots with their own personalities, from easy to expert. Bot games don’t change your ELO, but they do add season points — and you can play them [offline](page:offline).',
          ],
        },
      ],
      faq: [
        { q: 'Is ranked 1v1 free?', a: 'Yes. Free players can play 15 multiplayer games a day; Premium makes it unlimited.' },
        { q: 'Will I face someone of my level?', a: 'Matchmaking gives priority to players with a similar ELO who chose the same format.' },
        { q: 'Can I also play with people I know?', a: 'Of course. Private rooms and duels don’t require matchmaking: see how to [play with friends](page:friends).' },
      ],
    },

    daily: {
      title: 'Word of the Day: a 7-Letter Wordle-Style Game | LETRIXA',
      description: 'Guess the 7-letter word of the day in five tries, Wordle-style. The same word for everyone in your language, with daily streaks and a season ranking. Free.',
      crumb: 'Daily challenge',
      card: { title: 'The daily word challenge', desc: 'One 7-letter word a day, five attempts and a season ranking.' },
      eyebrow: 'One word a day',
      h1: 'Word of the day: guess the 7-letter word, Wordle-style',
      lead: 'Every day LETRIXA hides one 7-letter word. You get five attempts to find it, and the faster you do, the more points you earn. It takes a few minutes, and it’s the same word for every player in your language.',
      sections: [
        {
          id: 'how',
          h2: 'How the daily challenge works',
          body: [
            'Form a 7-letter word and submit it. After each attempt, the letters show whether they’re in the right place or in the word but somewhere else, so every try gets you closer. You have five attempts.',
            'The word changes at midnight and it’s the same for everyone who plays in your language, which makes it easy to compare results with friends.',
          ],
        },
        {
          id: 'scoring',
          h2: 'How points are calculated',
          body: [
            'Your score depends on the attempt in which you solve it, plus a time bonus of up to 35 points that drops by 7 every minute and is gone after five minutes. The maximum is 135 points.',
          ],
          table: {
            head: ['Solved on', 'Base points'],
            rows: [['1st attempt', '100'], ['2nd attempt', '80'], ['3rd attempt', '60'], ['4th attempt', '40'], ['5th attempt', '20']],
          },
        },
        {
          id: 'streak',
          h2: 'Streaks and reminders',
          body: [
            'Play every day to build your streak. There are achievements for streaks from 3 to 180 days, and you can set a daily reminder so you never miss a word.',
          ],
        },
        {
          id: 'ranking',
          h2: 'A season ranking for the challenge',
          body: [
            'Daily challenge points add up over the whole season. When it ends, the top 3 players in each language receive a badge, so consistency matters more than one lucky day. Seasons work the same way as in [ranked 1v1](page:competitive).',
          ],
        },
        {
          id: 'share',
          h2: 'Share your result without spoilers',
          body: [
            'When you finish, you can share a grid of colored squares that shows how many attempts you needed — without giving the word away.',
          ],
        },
        {
          id: 'words',
          h2: 'Carefully chosen words',
          body: [
            'Daily words come from curated lists for each language, not from random dictionary entries, so you won’t get obscure abbreviations. They follow a fixed order, so no word repeats for years.',
          ],
        },
      ],
      faq: [
        { q: 'What time does the word change?', a: 'At midnight, according to the date on your phone.' },
        { q: 'Can I play the daily challenge offline?', a: 'Yes. The word lists are built into the app, so the challenge works without a connection. See what else you can [play offline](page:offline).' },
        { q: 'Can I play the same challenge twice?', a: 'No. Each daily challenge can only be played once, so everyone competes on equal terms.' },
      ],
      note: 'Wordle is a registered trademark of The New York Times Company. LETRIXA is an independent game and is not affiliated with or endorsed by it.',
    },

    offline: {
      title: 'Offline Word Game: Play Without Internet | LETRIXA',
      description: 'A word game you can play without internet: solo practice on 4×4 to 6×6 boards, 17 bots from easy to expert and the daily challenge. Free on Android.',
      crumb: 'Play offline',
      card: { title: 'Play a word game offline', desc: 'Practice modes, 17 bots and the daily challenge without a connection.' },
      eyebrow: 'Solo · no connection needed',
      h1: 'An offline word game for when there’s no signal',
      lead: 'On a plane, on the subway or just saving data: LETRIXA’s dictionaries live inside the app, so you can keep finding words without an internet connection.',
      sections: [
        {
          id: 'what-works',
          h2: 'What you can play offline',
          body: ['Everything that doesn’t involve other players works without a connection:'],
          list: [
            '**Solo practice** in Classic, Infinite or Explorer mode.',
            '**Bot mode**, against 17 opponents.',
            'The **[daily challenge](page:daily)**, with its 7-letter word.',
          ],
        },
        {
          id: 'practice',
          h2: 'Practice at your own pace',
          body: [
            'Choose a 4×4, 5×5 or 6×6 board and a mode. Classic adds a timer and bonus words; Infinite has no clock and lets you change boards freely; Explorer challenges you to find every word on the board.',
            'It’s the best way to learn common letter patterns before you play against people. The rules are explained in our [Boggle-style game guide](page:howToPlay).',
          ],
        },
        {
          id: 'bots',
          h2: '17 bots with their own personality',
          body: [
            'The bots cover four difficulty levels, from easy to expert. Beat them to earn up to three stars each, level up with every bot and unlock achievements. Some bots are exclusive to Premium players.',
          ],
        },
        {
          id: 'online',
          h2: 'What needs a connection',
          body: [
            'Anything involving other players needs internet: real-time 1v1, rooms, duels, friends and rankings. When you’re back online, you can jump straight into a [game with friends](page:friends) or a [ranked 1v1](page:competitive).',
          ],
        },
        {
          id: 'tips',
          h2: 'Getting the most out of offline play',
          list: [
            'Use Explorer mode to see which words you missed on each board.',
            'Train on 6×6 boards to spot long words, which score up to 15 points.',
            'Go back to bots you beat with one star and try for all three.',
          ],
        },
      ],
      faq: [
        { q: 'Do I need to download anything extra?', a: 'No. The dictionaries are included in the app when you install it.' },
        { q: 'Is my progress saved when I play offline?', a: 'Yes. Your statistics and achievements are stored on your phone. With Premium they’re also backed up to the cloud.' },
        { q: 'Is offline play free?', a: 'Yes. Practice, bots and the daily challenge are free; only some exclusive bots require Premium.' },
      ],
    },

    wordPuzzles: {
      title: 'Free Crosswords, Word Wheel & Anagram Games | Wexel',
      description: 'Crosswords with a letter wheel, anagrams, word search and a word of the day: which free word game to pick on Android, with no ads and no internet needed.',
      crumb: 'Crosswords & word wheel',
      card: { title: 'Crosswords, word wheel and anagrams', desc: 'Which game to pick if you love crosswords, word searches, anagrams or the word of the day.' },
      eyebrow: 'Free word games',
      h1: 'Crosswords, word wheel and other free word games',
      lead: 'If you love crosswords, word searches or guessing the word of the day, here is which of our games fits each one. They are all free on Android, and Wexel and LETRIXA work offline.',
      sections: [
        {
          id: 'crosswords',
          h2: 'Free crosswords with a letter wheel',
          body: [
            'In [Wexel](wexel:crosswords) every level is a small crossword of five to eight interlocking words. There are no clues: the hint is a wheel of six or seven letters, and every word in the grid is built from them. Swipe from letter to letter and, if the word is in the grid, it fills in.',
            'There are **450 crosswords** in English across 45 worlds (700 in Spanish), with no timer and no ads. Every tenth level is a golden one, and words the grid doesn’t ask for count as extras.',
          ],
        },
        {
          id: 'word-wheel',
          h2: 'Word wheel games: more than crosswords',
          body: [
            'The [word wheel](wexel:wheel) does more than that. Wexel also has **the growing wheel**, which starts with four letters and gains one each time you find all its words, and [the Forge](wexel:forge), a roguelike wheel where you choose which letters go in and every word scores by its letters.',
            'And if you want to compete, Wexel’s duels put two players on the same crossword: each word belongs to whoever makes it first.',
          ],
        },
        {
          id: 'word-search',
          h2: 'If you like word searches: hunt for words on a board',
          body: [
            'In a word search the words hide in straight lines. In [LETRIXA](page:letrixa) the board is 4×4 to 6×6 and words are made by linking neighboring letters in any direction, diagonals and turns included, so there are always more than you think. It is a [Boggle-style word game](page:howToPlay), against the clock and against other people.',
          ],
        },
        {
          id: 'anagrams',
          h2: 'Anagrams: making words from letters',
          body: [
            'If you love squeezing every possible word out of a handful of letters, both games are for you. In Wexel every wheel hides several words at once: PAINTER gives you PINT, NEAT or RAIN. In LETRIXA long words are worth far more than short ones, so it pays to look for prefixes and endings.',
            'And if you get stuck on a set of letters, Wexel’s [word unscrambler](wexel:finder) lists every word you can make with them, 3 to 7 letters long, blanks included.',
          ],
        },
        {
          id: 'word-of-the-day',
          h2: 'The 7-letter word of the day, Wordle-style',
          body: [
            'Both have a daily challenge built on the same idea: one seven-letter word and five tries, with color hints that tell you which letters are in the right place. In [LETRIXA](page:daily) it is the same word for everyone playing in your language and it adds to a season ranking; in [Wexel](wexel:daily) you find it on a wheel of twelve letters.',
            'Missed it? Every morning Wexel posts yesterday’s answer as its [word of the day](wexel:blog), with the meaning and example sentences.',
          ],
        },
        {
          id: 'which-one',
          h2: 'Which game should I pick?',
          table: {
            head: ['If you like…', 'Try'],
            rows: [
              ['Crosswords', 'Wexel'],
              ['Word wheels and anagrams', 'Wexel'],
              ['Word searches and hunting for words', 'LETRIXA'],
              ['Real-time 1v1 competition', 'LETRIXA'],
              ['The word of the day', 'Wexel and LETRIXA'],
              ['Fast games that test your reflexes', 'LexiBlitz'],
            ],
          },
        },
      ],
      faq: [
        { q: 'Are these crosswords with clues?', a: 'No. In Wexel the only hint is the letter wheel: every word in the crossword is built from its letters. That is why each level takes a couple of minutes and you never need to know obscure synonyms.' },
        { q: 'Are they free and ad-free?', a: 'Yes. Wexel has no ads and no purchases, and LETRIXA no longer has ads. Both are free to download on Google Play.' },
        { q: 'Can I play offline?', a: 'Yes. Wexel’s crosswords and daily challenge, and LETRIXA’s solo mode, bots and daily challenge all work without a connection. See what else you can [play offline](page:offline).' },
        { q: 'Which languages are they in?', a: 'Wexel is available in English (US and UK), Spanish, Portuguese, French and Italian. LETRIXA has 12 language versions, including German, Dutch, Indonesian, Turkish and Polish.' },
      ],
      note: 'Boggle is a registered trademark of Hasbro and Wordle of The New York Times Company. Wexel and LETRIXA are independent games, unrelated to either.',
    },
  },
}
