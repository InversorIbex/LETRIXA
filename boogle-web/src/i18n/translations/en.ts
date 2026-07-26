import type { Translations } from '../types'

export const en: Translations = {
  seo: {
    title: 'LETRIXA — Free Word Games to Play with Friends, No Ads',
    description: 'Play free word games online: connect letters to find words, 1v1 multiplayer duels with friends, a daily word puzzle and private leagues. Ad-free premium, 12 languages.',
    keywords: 'word games, free word games, word games to play with friends, word games online free, multiplayer word game, daily word game, word games without ads, free word game apps, word games for adults, multiplayer word games android, word puzzle, boggle',
  },
  daily: {
    nameLabel: 'Your name',
    nameHint: 'Saved on this device only.',
    navCta: 'Play the daily web challenge',
    loading: 'Loading board…',
    timeLabel: 'Time',
    pointsLabel: 'Points',
    wordsLabel: 'Words',
    tap: 'Tap',
    drag: 'Drag',
    sound: 'Sound',
    muted: 'Muted',
    themeLight: 'Light mode',
    themeDark: 'Dark mode',
    home: '← Home',
    hiddenLabel: 'Hidden word · 7 letters',
    hiddenBonusNow: 'current bonus {b}',
    hiddenNextIn: 'Another letter shows in {s}s (bonus drops to {b}).',
    hiddenNoMore: 'No more letters left to reveal.',
    submit: 'Submit',
    clear: 'Clear',
    finishNow: 'Finish now',
    restart: 'Reset (prototype only)',
    msgMin3: 'At least 3 letters.',
    msgAlready: 'You already had {w}.',
    msgNotInDict: '{w} is not in the dictionary.',
    msgHidden: 'The hidden word! +{p} and +{b} bonus.',
    msgSevenNotHidden: '{w}: 7 letters, but not the hidden one. +{p}',
    msgPlain: '{w} +{p}',
    helpTap: 'Tap adjacent letters and press Submit (or tap the last one again).',
    helpDrag: 'Drag across adjacent letters and release.',
    foundTitle: 'Found · {n} of {total}',
    foundNone: 'None yet.',
    endSummary: '{n} of {total} words · best possible {max}',
    endHiddenYes: 'hidden word found',
    endHiddenNo: 'you didn\'t find {w}',
    endMissed: 'The best ones you missed',
    endPitch: 'The app has real-time 1v1, 4×4 to 6×6 boards, daily streaks, ELO and private leagues.',
    boardTitle: 'Today\'s ranking',
    boardPlayer: 'Player',
    boardPoints: 'Pts',
    boardYou: 'You',
    boardSample: 'Sample data: the real ranking needs a server.',
  },
  nav: { privacy: 'Privacy', terms: 'Terms', download: 'Download' },
  footer: { privacy: 'Privacy policy', terms: 'Terms', contact: 'Contact' },
  hero: {
    badge: 'Available on Google Play',
    titleLine1: 'Free word games.',
    titleLine2: 'Play with friends.',
    desc: 'The Boggle-style word puzzle where you connect letters to find words: real-time online multiplayer, 1v1 duels, bot mode, a daily word challenge and private leagues. 12 languages, 100 achievements, global ranking.',
    ctaSecondary: 'Discover more',
    scrollCue: 'Scroll',
  },
  playStore: { label: 'GET IT ON', googlePlay: 'Google Play' },
  stats: { languages: 'languages', achievements: 'achievements', levels: 'levels', words: 'words' },
  modes: {
    kicker: 'Game modes',
    titleStart: 'Six ways ',
    titleHighlight: 'to play',
    lead: 'Solo, against bots, against the clock or against your friends. You choose how to compete.',
    list: [
      {
        tag: 'Against strangers · ELO',
        title: 'Real-time 1v1',
        desc: 'We instantly match you with an opponent at your level and you play live. Every match raises or lowers your ELO and moves you up the ranks.',
        features: ['ELO matchmaking', 'Live game', 'From Bronze to Legend'],
      },
      {
        tag: 'Up to 8 players',
        title: 'Multiplayer',
        desc: 'Create a room with a QR code. Share it with your friends and compete over 5 rounds with a shared board and a live ranking.',
        features: ['Private QR rooms', '5 synced rounds', 'Real-time ranking'],
      },
      {
        tag: 'Async 1v1 challenge',
        title: 'Duel',
        desc: 'Challenge a friend: share a link, play the same board whenever you want and your scores are compared.',
        features: ['Share by link', 'Same board', 'Up to 6 days to reply'],
      },
      {
        tag: '17 rivals · 4 levels',
        title: 'Bot Mode',
        desc: 'Play solo against 17 opponents, each with their own personality, from Easy to Expert. Level up (1 to 100) by earning points against each bot.',
        features: ['Easy to Expert', 'Level progression', 'Stars and achievements'],
      },
      {
        tag: 'One word a day',
        title: 'Daily Challenge',
        desc: 'One hidden 7-letter word. 5 tries to guess it. Keep your daily streak alive and share your result.',
        features: ['Same global challenge', 'Daily streak', 'Share your result'],
      },
      {
        tag: 'Practice solo',
        title: 'Solo Mode',
        desc: '4×4, 5×5 and 6×6 boards in classic, infinite or explorer mode. At your own pace, improve your stats.',
        features: ['3 modes · 3 sizes', 'No time pressure', 'Hints and bonus words'],
      },
    ],
  },
  showcase: {
    badge: 'Designed for mobile',
    titleStart: 'Modern design, ',
    titleHighlight: 'intuitive controls',
    desc: 'Drag to connect letters or tap them one by one. Custom mascot, sound effects, haptics, polished animations. A refined experience that respects your time.',
    items: [
      'Ultra-fast loading times',
      'No mandatory login — start instantly',
      'Optional one-time premium payment (no subscription)',
    ],
  },
  features: {
    kicker: 'Features',
    titleLine1: 'Everything you need',
    titleLine2: 'and nothing you don’t',
    lead: 'No nonsense. No tricks. Just words, competition and fun.',
    list: [
      { title: 'Global ranking', desc: 'Every match moves your ELO. Climb the ranks from Bronze to Legend, season by season.' },
      { title: 'Friends', desc: 'Add friends, see their ELO and challenge them anytime.' },
      { title: 'Private leagues', desc: 'Create your league (premium) for 7, 14 or 30 days. Share the code with your group.' },
      { title: '12 languages', desc: 'Spanish, English (US/UK), French, German, Italian, Portuguese (BR/PT), Dutch, Indonesian, Turkish and Polish. Real dictionaries.' },
      { title: '100 achievements · 15 lv.', desc: 'A progression system that rewards every word you find.' },
      { title: 'No forced login', desc: 'Start playing instantly. Create an account only if you want to sync.' },
      { title: 'One-time premium', desc: 'Not a subscription. A single payment removes ads and unlocks private leagues.' },
    ],
  },
  premium: {
    badge: 'One-time payment · Not a subscription',
    titleLine1: 'No ads.',
    titleLine2: 'Create your own leagues.',
    desc: 'A single payment removes ads forever and unlocks the creation of private 7, 14 or 30-day leagues to challenge your group of friends.',
  },
  faq: {
    kicker: 'Questions',
    title: 'Frequently asked questions',
    lead: 'If you have any more, write to us.',
    items: [
      { q: 'Is it free?', a: 'Yes. The app is free with ads. The premium plan is a one-time payment (not a subscription) and removes ads + unlocks private leagues.' },
      { q: 'Do I need an account?', a: 'No. Start playing instantly. If you want to sync your stats across devices or climb the global ranking, you can sign up.' },
      { q: 'What languages is it in?', a: 'Spanish, English (US and UK), French, German, Italian, Portuguese (Brazil and Portugal), Dutch, Indonesian, Turkish and Polish. Each language has its own dictionary.' },
      { q: 'Does it work offline?', a: 'Practice mode, the daily challenge and bot mode work offline once the dictionary is downloaded. Real-time multiplayer and duels require a connection.' },
      { q: 'Will there be an iPhone version?', a: 'For now Android only. iOS is under evaluation for future versions.' },
      { q: 'How is the score calculated?', a: 'Each word scores points based on its length: 3 letters = 1 pt, 4 = 3, 5 = 5, 6 = 7, 7 = 10 and 8 or more = 15 pts. The longer the word, the more it scores.' },
    ],
  },
  finalCta: {
    titleStart: 'Ready to ',
    titleHighlight: 'find words?',
    desc: 'Download LETRIXA free on your Android. No login, no waiting, no nonsense.',
    releaseNote: 'Now available on Google Play.',
  },
  notFound: {
    title: 'Page not found',
    desc: 'Looks like this page got lost on the board...',
    button: 'Back to home →',
  },
  duel: {
    title: 'You’ve been challenged on LETRIXA',
    descAndroid: 'Opening the challenge… If you don’t have LETRIXA installed, we’ll take you to Google Play.',
    descDesktop: 'Open this challenge from the LETRIXA app on your Android phone to play the same board.',
    download: 'Download LETRIXA',
    challengeLabel: 'Challenge:',
  },
  join: {
    title: 'You’ve been invited to a LETRIXA game',
    descAndroid: 'Opening the game… If you don’t have LETRIXA installed, we’ll take you to Google Play.',
    descDesktop: 'Join from the LETRIXA app on your Android phone by entering this code.',
    download: 'Download LETRIXA',
    codeLabel: 'Code:',
  },
  friend: {
    title: 'A friend request on LETRIXA',
    descAndroid: 'Opening LETRIXA… Accept the request in the app to become friends. If you don’t have it installed, we’ll take you to Google Play.',
    descDesktop: 'Someone wants to be your friend on LETRIXA. Open this link on your Android phone with LETRIXA installed to accept.',
    download: 'Download LETRIXA',
    codeLabel: 'Code:',
  },
  legal: {
    back: '← Back to home',
    lastUpdated: 'Last updated: January 1, 2026 · Version 1.0.0',
    deleteAccount: {
      title: `Delete account`,
      sections: [
        { title: `In the app (recommended)`, body: `Open LETRIXA → Settings → Delete account and confirm. Deletion is immediate and irreversible.` },
        { title: `By email (if you already uninstalled the app)`, body: `Email letrixagame@gmail.com from your address, stating your player name (e.g. "MANU-3K7"). We will process the request within 30 days.` },
        { title: `What gets deleted`, body: `- Your profile (name, avatar, device identifier and, for premium users, your sign-in account).
- Stats, achievements, match history and ELO.
- Friends, private leagues, duels and matchmaking data.
- Your premium status and associated devices.` },
        { title: `Retention`, body: `Deletion is permanent and cannot be undone. Backups that may contain this data are purged within 90 days. Records we are legally required to keep (e.g. purchase receipts) are retained only for the legally required period.` },
      ],
    },
    privacy: {
      title: 'Privacy Policy',
      sections: [
        {
          title: '1. Information we collect',
          body: `LETRIXA is a word game that respects your privacy. We only collect the minimum information needed for the game to work properly.

Information stored locally on your device:
- Player name and selected avatar
- Game statistics (words found, scores, streaks)
- Unlocked achievements
- Language, audio and configuration preferences
- Tutorial progress
- Daily challenge results

Information processed on the server (Supabase):
- Player ID and public name (needed for multiplayer and ranking)
- Membership in active rooms and leagues
- Daily and seasonal scores
- If you link a premium account: email associated with Google Sign-In and premium purchase status

We do NOT collect:
- Phone number
- GPS location
- Contact data
- Additional personally identifiable information`,
        },
        {
          title: '2. How we use your information',
          body: `We use the collected information exclusively to:
- Provide game functionality (save progress, statistics)
- Enable real-time multiplayer matches
- Calculate ranking, seasons and custom leagues
- Validate the premium subscription against Google Play Billing
- Show non-personalized ads (Google AdMob) to non-premium users

We do NOT use your information for:
- Personalized advertising without your explicit consent
- Sale to third parties
- Behavioral profiling outside the game
- Email marketing`,
        },
        {
          title: '3. Data storage',
          body: `Local storage: name, avatar, statistics, achievements and preferences are stored on your device. If you uninstall the app, that data is deleted.

Server storage (Supabase, EU/US):
- Active rooms and rounds: deleted after 24 hours of inactivity
- Free players: if they don't play for 100 consecutive days, they are deleted
- Premium players: kept while the subscription is active
- Daily/seasonal scores: aggregated; your public name is visible in the ranking`,
        },
        {
          title: '4. Sharing information',
          body: `We do NOT sell or rent your personal information to third parties.

The public name you chose is visible to other players in:
- Multiplayer rooms you join
- Global and seasonal ranking
- Custom leagues you are enrolled in

Sharing results on social media (the "Share" button) is voluntary and controlled by you.`,
        },
        {
          title: '5. Third-party services',
          body: `LETRIXA uses the following services:

Supabase (backend, premium authentication, multiplayer, ranking):
- https://supabase.com/privacy

Google Sign-In (only to link a premium account):
- https://policies.google.com/privacy

Google Play Billing (premium purchases):
- https://policies.google.com/privacy

Google AdMob (ads for non-premium users; may use the device advertising identifier, AD_ID, and your IP address for ad measurement and frequency capping). We show personalized ads only if you accept in Google's consent message; otherwise non-personalized:
- https://policies.google.com/privacy

Google Firebase (usage analytics and crash reports/Crashlytics), only if you accept analytics in the consent dialog; may process an installation identifier and your IP address:
- https://firebase.google.com/support/privacy

You can reset or limit the advertising identifier (AD_ID) in your Android device Settings.

Local notifications: generated on your device, we do not send data to external servers.`,
        },
        {
          title: '6. User rights (GDPR)',
          body: `If you are located in the European Union, you have the following rights:
- Access: view your data in the Profile section
- Rectification: change your name/avatar in Profile
- Erasure: delete your account and ALL your data (profile, stats, matches, ELO, friends, leagues, premium) from Settings → Delete account, or at https://www.letrixa.app/delete-account if you already uninstalled the app
- Portability: export statistics from Profile
- Objection: disable notifications in Settings; withdraw ads/analytics consent in the consent dialogs

Outside the EU you have equivalent rights: California (CCPA/CPRA — we do not sell your data for money, but advertising identifiers may count as "sharing"; you can opt out in the US privacy message), Turkey (KVKK) and Indonesia (Personal Data Protection Law No. 27/2022).

To exercise any of these rights: letrixagame@gmail.com`,
        },
        {
          title: '7. Security',
          body: `We take reasonable measures to protect your information:
- HTTPS connection with all services
- Local data protected by your device's security system
- Session tokens rotated regularly
- Tables with Row Level Security (RLS) in Supabase`,
        },
        {
          title: '8. Minors',
          body: `LETRIXA is appropriate for all ages. We do not knowingly collect personal information from children under 13 (16 in some EU countries).

If you are a parent/guardian and believe your child has provided us with personal information, contact us at letrixagame@gmail.com to delete it.`,
        },
        {
          title: '9. Changes to this policy',
          body: `We may update this Privacy Policy occasionally. We will notify you of important changes through an in-app notice and, if they affect your rights, a new consent request.`,
        },
        {
          title: '10. Contact',
          body: `If you have questions about this Privacy Policy or how we handle your data:

Email: letrixagame@gmail.com
Web: https://www.letrixa.app/

Developer: Manuel López
Location: Ponferrada, Spain`,
        },
      ],
    },
    terms: {
      title: 'Terms and Conditions',
      sections: [
        {
          title: '1. Acceptance of the terms',
          body: `By downloading, installing or using LETRIXA, you accept these Terms and Conditions. If you do not agree, do not use the application.

These terms constitute a legal agreement between you (the "User") and LETRIXA (the "Application").`,
        },
        {
          title: '2. Service description',
          body: `LETRIXA is a free word game (with optional premium purchases) that offers:
- Solo Practice mode
- Real-time Multiplayer mode
- Duel mode (async 1v1 challenge)
- Bot mode (single player, 17 opponents)
- Daily Challenge
- Global ranking and seasons
- Custom leagues (premium)
- Achievement and statistics system
- Support for 12 languages

The application is provided "as is" and we reserve the right to modify, suspend or discontinue any aspect of the service at any time.`,
        },
        {
          title: '3. Permitted use',
          body: `It is allowed to:
- Play solo or with friends
- Share your results on social media
- Use the app on multiple devices
- Take part in the daily challenge and global ranking

It is NOT allowed to:
- Use bots or automated tools
- Attempt to hack or exploit vulnerabilities
- Share offensive content
- Impersonate other players
- Sell or transfer your account or data`,
        },
        {
          title: '4. Premium purchases',
          body: `LETRIXA offers a premium purchase through Google Play Billing:
- No ads
- Access to creating custom leagues
- Other premium features announced in the app

Purchases are processed by Google Play and are governed by Google Play's terms. Refunds follow Google Play's policy.`,
        },
        {
          title: '5. Intellectual property',
          body: `All rights to LETRIXA — design, code, logos, graphics, name and mechanics — belong to the developer (Manuel López) and are protected by intellectual property laws.

Word dictionaries: come from public and open-source sources.`,
        },
        {
          title: '6. User content',
          body: `Shared results: by sharing your Daily Challenge result you retain all rights to your content and grant us permission to display anonymous statistics. You are responsible for the content you share.

We are not responsible for how social networks use your shared content.`,
        },
        {
          title: '7. Multiplayer mode and leagues',
          body: `Be respectful to other players. Do not use offensive names. Rooms expire after 24 hours of inactivity. We do not guarantee 100% server availability.

Prohibited conduct: offensive language, attempts to disrupt matches, use of exploits or hacks. Violation may result in the removal of your access to multiplayer.`,
        },
        {
          title: '8. Limitation of liability',
          body: `LETRIXA is provided "AS IS" without warranties of any kind.

We are NOT responsible for data loss due to uninstallation, multiplayer service interruptions, device incompatibilities, loss of streaks or statistics due to technical errors, or indirect or consequential damages.`,
        },
        {
          title: '9. Privacy',
          body: `Your privacy is important. Read our Privacy Policy to understand what data we collect, how we use it and your rights under GDPR. The Privacy Policy is an integral part of these Terms: https://www.letrixa.app/privacy`,
        },
        {
          title: '10. Modifications',
          body: `We reserve the right to modify these Terms at any time. We will notify you of important changes through an in-app notice and by updating the "Last updated" date. Continued use after the changes constitutes acceptance of the new terms.`,
        },
        {
          title: '11. Termination',
          body: `You can stop using LETRIXA at any time by uninstalling the app. We may suspend your access if you violate these terms, or discontinue the service with prior notice.

Uninstalling deletes all your local data. To also delete the associated server data, write to letrixagame@gmail.com.`,
        },
        {
          title: '12. Dispute resolution',
          body: `These terms are governed by the laws of Spain. Any dispute will be resolved in the courts of Ponferrada, Spain. Before going to court, we will try to resolve disputes through good-faith mediation.`,
        },
        {
          title: '13. Severability',
          body: `If any part of these Terms is deemed invalid or unenforceable, the rest remains in full force and effect.`,
        },
        {
          title: '14. Contact',
          body: `For questions about these Terms and Conditions:

Email: letrixagame@gmail.com
Web: https://www.letrixa.app/

Developer: Manuel López
Location: Ponferrada, Spain`,
        },
      ],
    },
  },
}
