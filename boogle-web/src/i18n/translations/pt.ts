import type { Translations } from '../types'

export const pt: Translations = {
  seo: {
    title: 'LETRIXA — Jogo de palavras grátis online com amigos',
    description: 'Jogos de palavras grátis em português: una as letras para formar palavras, multijogador online com amigos, duelos 1v1, desafio diário e ligas. Premium sem anúncios.',
    keywords: 'jogos de palavras, jogo de palavras grátis, jogos de palavras online, jogos de palavras para jogar com amigos, jogo de letras para formar palavras, jogo de palavras online multiplayer, jogos de formar palavras grátis, jogos de palavras gratuito, caça palavras, boggle',
  },
  daily: {
    nameLabel: 'O teu nome',
    nameHint: 'Guardado só neste dispositivo.',
    navCta: 'Joga o desafio diário web',
    loading: 'A carregar o tabuleiro…',
    timeLabel: 'Tempo',
    pointsLabel: 'Pontos',
    wordsLabel: 'Palavras',
    tap: 'Tocar',
    drag: 'Arrastar',
    sound: 'Som',
    muted: 'Silêncio',
    themeLight: 'Modo claro',
    themeDark: 'Modo escuro',
    home: '← Início',
    hiddenLabel: 'Palavra oculta · 7 letras',
    hiddenBonusNow: 'bónus atual {b}',
    hiddenNextIn: 'Outra letra em {s}s (o bónus desce para {b}).',
    hiddenNoMore: 'Já não há letras para revelar.',
    submit: 'Enviar',
    clear: 'Limpar',
    finishNow: 'Terminar agora',
    restart: 'Reiniciar (só protótipo)',
    msgMin3: 'Mínimo 3 letras.',
    msgAlready: '{w} já a tinhas.',
    msgNotInDict: '{w} não está no dicionário.',
    msgHidden: 'A palavra oculta! +{p} e +{b} de bónus.',
    msgSevenNotHidden: '{w}: 7 letras, mas não é a oculta. +{p}',
    msgPlain: '{w} +{p}',
    helpTap: 'Toca em letras contíguas e carrega em Enviar (ou toca de novo na última).',
    helpDrag: 'Arrasta sobre letras contíguas e solta.',
    foundTitle: 'Encontradas · {n} de {total}',
    foundNone: 'Ainda nenhuma.',
    endSummary: '{n} de {total} palavras · máximo possível {max}',
    endHiddenYes: 'palavra oculta encontrada',
    endHiddenNo: 'não encontraste {w}',
    endMissed: 'As melhores que te escaparam',
    endPitch: 'Na app tens 1 vs 1 em tempo real, tabuleiros 4×4 a 6×6, sequência diária, ELO e ligas privadas.',
    boardTitle: 'Classificação de hoje',
    boardPlayer: 'Jogador',
    boardPoints: 'Pts',
    boardYou: 'Tu',
    boardSample: 'Dados de exemplo: o ranking real precisa de servidor.',
  },
  nav: { privacy: 'Privacidade', terms: 'Termos', download: 'Baixar' },
  footer: { privacy: 'Política de privacidade', terms: 'Termos', contact: 'Contato' },
  hero: {
    badge: 'Disponível no Google Play',
    titleLine1: 'Jogo de palavras grátis.',
    titleLine2: 'Jogue com amigos.',
    desc: 'O jogo de letras para formar palavras estilo Boggle: una as letras no tabuleiro, multijogador online em tempo real, duelos 1v1, modo contra bots, desafio diário e ligas privadas. 12 idiomas, 100 conquistas, ranking global.',
    ctaSecondary: 'Descobrir mais',
    scrollCue: 'Deslize',
  },
  playStore: { label: 'DISPONÍVEL NO', googlePlay: 'Google Play' },
  stats: { languages: 'idiomas', achievements: 'conquistas', levels: 'níveis', words: 'palavras' },
  modes: {
    kicker: 'Modos de jogo',
    titleStart: 'Seis formas ',
    titleHighlight: 'de jogar',
    lead: 'Sozinho, contra bots, contra o relógio ou contra seus amigos. Você escolhe como competir.',
    list: [
      {
        tag: 'Contra desconhecidos · ELO',
        title: '1 vs 1 em tempo real',
        desc: 'Emparelhamos você na hora com um adversário do seu nível, ao vivo. Cada partida aumenta ou diminui seu ELO e seu nível.',
        features: ['Emparelhamento por ELO', 'Partida ao vivo', 'Do Bronze à Lenda'],
      },
      {
        tag: 'Até 8 jogadores',
        title: 'Multijogador',
        desc: 'Crie uma sala com código QR. Compartilhe com seus amigos e compita em 5 rodadas com tabuleiro compartilhado e ranking ao vivo.',
        features: ['Salas privadas com QR', '5 rodadas sincronizadas', 'Ranking em tempo real'],
      },
      {
        tag: 'Desafio assíncrono 1v1',
        title: 'Duelo',
        desc: 'Desafie um amigo: compartilhe um link, joguem o mesmo tabuleiro quando quiserem e as pontuações são comparadas.',
        features: ['Compartilhar por link', 'Mesmo tabuleiro', 'Até 6 dias para responder'],
      },
      {
        tag: '17 rivais · 4 níveis',
        title: 'Modo Bot',
        desc: 'Jogue sozinho contra 17 oponentes com personalidade própria, do Fácil ao Especialista. Suba de nível (1 a 100) ganhando pontos contra cada bot.',
        features: ['Do Fácil ao Especialista', 'Progressão por nível', 'Estrelas e conquistas'],
      },
      {
        tag: 'Uma palavra por dia',
        title: 'Desafio diário',
        desc: 'Uma palavra oculta de 7 letras. 5 tentativas para acertar. Mantenha sua sequência diária e compartilhe seu resultado.',
        features: ['Mesmo desafio global', 'Sequência diária', 'Compartilhar resultado'],
      },
      {
        tag: 'Pratique sozinho',
        title: 'Modo solo',
        desc: 'Tabuleiros 4×4, 5×5 e 6×6 no modo clássico, infinito ou explorador. No seu ritmo, melhore suas estatísticas.',
        features: ['3 modos · 3 tamanhos', 'Sem pressão de tempo', 'Dicas e palavras bônus'],
      },
    ],
  },
  showcase: {
    badge: 'Feito para o celular',
    titleStart: 'Design moderno, ',
    titleHighlight: 'controles intuitivos',
    desc: 'Arraste para conectar letras ou toque uma a uma. Mascote personalizado, efeitos sonoros, vibração, animações caprichadas. Uma experiência refinada que respeita o seu tempo.',
    items: [
      'Tempos de carregamento ultrarrápidos',
      'Sem login obrigatório — comece na hora',
      'Pagamento único opcional para premium (não é assinatura)',
    ],
  },
  features: {
    kicker: 'Recursos',
    titleLine1: 'Tudo o que você precisa',
    titleLine2: 'e nada de sobra',
    lead: 'Sem enrolação. Sem truques. Só palavras, competição e diversão.',
    list: [
      { title: 'Ranking global', desc: 'Cada partida mexe no seu ELO. Suba de nível, do Bronze à Lenda, a cada temporada.' },
      { title: 'Amigos', desc: 'Adicione amigos, veja o ELO deles e desafie-os quando quiser.' },
      { title: 'Ligas privadas', desc: 'Crie sua liga (premium) de 7, 14 ou 30 dias. Compartilhe o código com seu grupo.' },
      { title: '12 idiomas', desc: 'Espanhol, inglês (US/UK), francês, alemão, italiano, português (BR/PT), holandês, indonésio, turco e polonês. Dicionários reais.' },
      { title: '100 conquistas · 15 nv.', desc: 'Um sistema de progressão que recompensa cada palavra encontrada.' },
      { title: 'Sem login forçado', desc: 'Comece a jogar na hora. Crie conta apenas se quiser sincronizar.' },
      { title: 'Premium pagamento único', desc: 'Não é assinatura. Um único pagamento remove anúncios e libera as ligas privadas.' },
    ],
  },
  premium: {
    badge: 'Pagamento único · Não é assinatura',
    titleLine1: 'Sem anúncios.',
    titleLine2: 'Crie suas próprias ligas.',
    desc: 'Um único pagamento remove os anúncios para sempre e libera a criação de ligas privadas de 7, 14 ou 30 dias para desafiar seu grupo de amigos.',
  },
  faq: {
    kicker: 'Perguntas',
    title: 'Perguntas frequentes',
    lead: 'Se tiver mais alguma, escreva para nós.',
    items: [
      { q: 'É grátis?', a: 'Sim. O app é grátis com anúncios. O plano premium é um pagamento único (não é assinatura) e remove os anúncios + libera ligas privadas.' },
      { q: 'Preciso criar conta?', a: 'Não. Comece a jogar na hora. Se quiser sincronizar suas estatísticas entre dispositivos ou subir no ranking global, você pode se cadastrar.' },
      { q: 'Em quais idiomas está?', a: 'Espanhol, inglês (US e UK), francês, alemão, italiano, português (Brasil e Portugal), holandês, indonésio, turco e polonês. Cada idioma tem seu próprio dicionário.' },
      { q: 'Funciona sem internet?', a: 'O modo prática, o desafio diário e o modo contra bots funcionam offline depois de baixar o dicionário. O multijogador em tempo real e os duelos exigem conexão.' },
      { q: 'Vai ter versão para iPhone?', a: 'Por enquanto só Android. iOS está em avaliação para versões futuras.' },
      { q: 'Como a pontuação é calculada?', a: 'Cada palavra soma pontos conforme o tamanho: 3 letras = 1 pt, 4 = 3, 5 = 5, 6 = 7, 7 = 10 e 8 ou mais = 15 pts. Quanto maior a palavra, mais pontos.' },
    ],
  },
  finalCta: {
    titleStart: 'Pronto para ',
    titleHighlight: 'encontrar palavras?',
    desc: 'Baixe LETRIXA grátis no seu Android. Sem login, sem espera, sem enrolação.',
    releaseNote: 'Já disponível no Google Play.',
  },
  notFound: {
    title: 'Página não encontrada',
    desc: 'Parece que esta página se perdeu no tabuleiro...',
    button: 'Voltar ao início →',
  },
  duel: {
    title: 'Você foi desafiado no LETRIXA',
    descAndroid: 'Abrindo o desafio… Se você não tem o LETRIXA instalado, levamos você ao Google Play.',
    descDesktop: 'Abra este desafio pelo app LETRIXA no seu celular Android para jogar o mesmo tabuleiro.',
    download: 'Baixar LETRIXA',
    challengeLabel: 'Desafio:',
  },
  join: {
    title: 'Você foi convidado para um jogo LETRIXA',
    descAndroid: 'Abrindo o jogo… Se o LETRIXA não estiver instalado, levamos você ao Google Play.',
    descDesktop: 'Entre pelo app LETRIXA no seu celular Android digitando este código.',
    download: 'Baixar LETRIXA',
    codeLabel: 'Código:',
  },
  friend: {
    title: 'Um pedido de amizade no LETRIXA',
    descAndroid: 'Abrindo o LETRIXA… Aceite o pedido no app para ficarem amigos. Se não tiver instalado, levamos você ao Google Play.',
    descDesktop: 'Alguém quer ser seu amigo no LETRIXA. Abra este link no seu Android com o LETRIXA instalado para aceitar.',
    download: 'Baixar LETRIXA',
    codeLabel: 'Código:',
  },
  legal: {
    back: '← Voltar ao início',
    lastUpdated: 'Última atualização: 1 de janeiro de 2026 · Versão 1.0.0',
    deleteAccount: {
      title: `Excluir conta`,
      sections: [
        { title: `No app (recomendado)`, body: `Abra LETRIXA → Configurações → Excluir conta e confirme. A exclusão é imediata e irreversível.` },
        { title: `Por e-mail (se você já desinstalou o app)`, body: `Escreva para letrixagame@gmail.com do seu e-mail, informando seu nome de jogador (por ex. «MANU-3K7»). Processaremos a solicitação em até 30 dias.` },
        { title: `O que é excluído`, body: `- Seu perfil (nome, avatar, identificador do dispositivo e, para usuários premium, sua conta de acesso).
- Estatísticas, conquistas, histórico de partidas e ELO.
- Amigos, ligas privadas, duelos e dados de matchmaking.
- Seu status premium e os dispositivos associados.` },
        { title: `Retenção`, body: `A exclusão é permanente e não pode ser desfeita. Os backups que possam conter esses dados são eliminados em até 90 dias. Os registros que a lei nos obriga a manter (por ex. comprovantes de compra) são mantidos apenas pelo período legalmente exigido.` },
      ],
    },
    privacy: {
      title: 'Política de Privacidade',
      sections: [
        {
          title: '1. Informações que coletamos',
          body: `LETRIXA é um jogo de palavras que respeita sua privacidade. Coletamos apenas as informações mínimas necessárias para que o jogo funcione corretamente.

Informações armazenadas localmente no seu dispositivo:
- Nome do jogador e avatar selecionado
- Estatísticas de jogo (palavras encontradas, pontuações, sequências)
- Conquistas desbloqueadas
- Preferências de idioma, áudio e configuração
- Progresso do tutorial
- Resultados do desafio diário

Informações processadas no servidor (Supabase):
- ID do jogador e nome público (necessários para multijogador e ranking)
- Participação em salas e ligas ativas
- Pontuações diárias e por temporada
- Se você vincular conta premium: e-mail associado ao Google Sign-In e status da compra premium

NÃO coletamos:
- Número de telefone
- Localização GPS
- Dados de contatos
- Outras informações pessoais identificáveis`,
        },
        {
          title: '2. Como usamos suas informações',
          body: `Usamos as informações coletadas exclusivamente para:
- Fornecer a funcionalidade do jogo (salvar progresso, estatísticas)
- Permitir partidas multijogador em tempo real
- Calcular ranking, temporadas e ligas personalizadas
- Validar a assinatura premium com o Google Play Billing
- Mostrar anúncios não personalizados (Google AdMob) a usuários não premium

NÃO usamos suas informações para:
- Publicidade personalizada sem seu consentimento explícito
- Venda a terceiros
- Perfilamento comportamental fora do jogo
- Marketing por e-mail`,
        },
        {
          title: '3. Armazenamento de dados',
          body: `Armazenamento local: nome, avatar, estatísticas, conquistas e preferências ficam no seu dispositivo. Se você desinstalar o app, esses dados são excluídos.

Armazenamento no servidor (Supabase, UE/US):
- Salas e rodadas ativas: excluídas após 24 horas de inatividade
- Jogadores free: se não jogarem por 100 dias seguidos, são excluídos
- Jogadores premium: mantidos enquanto a assinatura estiver ativa
- Pontuações diárias/temporadas: agregadas; seu nome público é visível no ranking`,
        },
        {
          title: '4. Compartilhamento de informações',
          body: `NÃO vendemos nem alugamos suas informações pessoais a terceiros.

O nome público que você escolheu é visível para outros jogadores em:
- Salas multijogador das quais você participa
- Ranking global e por temporada
- Ligas personalizadas em que você está inscrito

Compartilhar resultados nas redes sociais (botão "Compartilhar") é voluntário e controlado por você.`,
        },
        {
          title: '5. Serviços de terceiros',
          body: `LETRIXA utiliza os seguintes serviços:

Supabase (backend, autenticação premium, multijogador, ranking):
- https://supabase.com/privacy

Google Sign-In (apenas para vincular conta premium):
- https://policies.google.com/privacy

Google Play Billing (compras premium):
- https://policies.google.com/privacy

Google AdMob (anúncios não personalizados para usuários não premium):
- https://policies.google.com/privacy

Google Firebase (análise de uso e relatórios de falhas/Crashlytics, apenas se você aceitar a análise; pode processar um identificador de instalação e seu endereço IP):
- https://firebase.google.com/support/privacy

Você pode redefinir ou limitar o identificador de publicidade (AD_ID) nas Configurações do seu dispositivo Android.

Notificações locais: geradas no seu dispositivo, não enviamos dados a servidores externos.`,
        },
        {
          title: '6. Direitos do usuário (GDPR)',
          body: `Se você estiver na União Europeia, tem os seguintes direitos:
- Acesso: ver seus dados na seção Perfil
- Retificação: alterar seu nome/avatar no Perfil
- Exclusão: exclua sua conta e TODOS os seus dados (perfil, estatísticas, partidas, ELO, amigos, ligas, premium) em Configurações → Excluir conta, ou em https://www.letrixa.app/delete-account se você já desinstalou o app
- Portabilidade: exportar estatísticas pelo Perfil
- Oposição: desativar notificações em Configurações; recusar publicidade personalizada na janela GDPR

Fora da UE você tem direitos equivalentes: Califórnia (CCPA/CPRA), Turquia (KVKK) e Indonésia (Lei de Proteção de Dados n.º 27/2022).

Para exercer esses direitos: letrixagame@gmail.com`,
        },
        {
          title: '7. Segurança',
          body: `Tomamos medidas razoáveis para proteger suas informações:
- Conexão HTTPS com todos os serviços
- Dados locais protegidos pelo sistema de segurança do seu dispositivo
- Tokens de sessão rotacionados regularmente
- Tabelas com Row Level Security (RLS) no Supabase`,
        },
        {
          title: '8. Usuários menores de idade',
          body: `LETRIXA é apropriado para todas as idades. Não coletamos intencionalmente informações pessoais de menores de 13 anos (16 em alguns países da UE).

Se você é pai/mãe/responsável e acredita que seu filho nos forneceu informações pessoais, contate-nos em letrixagame@gmail.com para removê-las.`,
        },
        {
          title: '9. Alterações nesta política',
          body: `Podemos atualizar esta Política de Privacidade ocasionalmente. Avisaremos sobre mudanças importantes por meio de um aviso no app e, se afetarem seus direitos, uma nova solicitação de consentimento.`,
        },
        {
          title: '10. Contato',
          body: `Se tiver dúvidas sobre esta Política de Privacidade ou sobre como tratamos seus dados:

E-mail: letrixagame@gmail.com
Web: https://www.letrixa.app/

Desenvolvedor: Manuel López
Local: Ponferrada, Espanha`,
        },
      ],
    },
    terms: {
      title: 'Termos e Condições',
      sections: [
        {
          title: '1. Aceitação dos termos',
          body: `Ao baixar, instalar ou usar o LETRIXA, você aceita estes Termos e Condições. Se não concordar, não use o aplicativo.

Estes termos constituem um acordo legal entre você (o "Usuário") e o LETRIXA (o "Aplicativo").`,
        },
        {
          title: '2. Descrição do serviço',
          body: `LETRIXA é um jogo de palavras gratuito (com compras premium opcionais) que oferece:
- Modo Prática individual
- Modo Multijogador em tempo real
- Modo Duelo (desafio assíncrono 1v1)
- Modo contra Bots (um jogador, 17 oponentes)
- Desafio Diário
- Ranking global e temporadas
- Ligas personalizadas (premium)
- Sistema de conquistas e estatísticas
- Suporte a 12 idiomas

O aplicativo é fornecido "como está" e nos reservamos o direito de modificar, suspender ou descontinuar qualquer aspecto do serviço a qualquer momento.`,
        },
        {
          title: '3. Uso permitido',
          body: `É permitido:
- Jogar sozinho ou com amigos
- Compartilhar seus resultados nas redes sociais
- Usar o app em vários dispositivos
- Participar do desafio diário e do ranking global

NÃO é permitido:
- Usar bots ou ferramentas automáticas
- Tentar hackear ou explorar vulnerabilidades
- Compartilhar conteúdo ofensivo
- Se passar por outros jogadores
- Vender ou transferir sua conta ou dados`,
        },
        {
          title: '4. Compras premium',
          body: `LETRIXA oferece uma compra premium pelo Google Play Billing:
- Sem anúncios
- Acesso à criação de ligas personalizadas
- Outras funções premium anunciadas no app

As compras são processadas pelo Google Play e regidas pelos termos do Google Play. Os reembolsos seguem a política do Google Play.`,
        },
        {
          title: '5. Propriedade intelectual',
          body: `Todos os direitos do LETRIXA — design, código, logos, gráficos, nome e mecânicas — pertencem ao desenvolvedor (Manuel López) e são protegidos por leis de propriedade intelectual.

Dicionários de palavras: provêm de fontes públicas e de código aberto.`,
        },
        {
          title: '6. Conteúdo do usuário',
          body: `Resultados compartilhados: ao compartilhar seu resultado do Desafio Diário você mantém todos os direitos sobre seu conteúdo e nos concede permissão para exibir estatísticas anônimas. Você é responsável pelo conteúdo que compartilha.

Não somos responsáveis por como as redes sociais usam seu conteúdo compartilhado.`,
        },
        {
          title: '7. Modo Multijogador e ligas',
          body: `Seja respeitoso com os outros jogadores. Não use nomes ofensivos. As salas expiram após 24 horas de inatividade. Não garantimos 100% de disponibilidade do servidor.

Conduta proibida: linguagem ofensiva, tentativas de interromper partidas, uso de exploits ou hacks. A violação pode resultar na remoção do seu acesso ao multijogador.`,
        },
        {
          title: '8. Limitação de responsabilidade',
          body: `LETRIXA é fornecido "COMO ESTÁ", sem garantias de qualquer tipo.

NÃO somos responsáveis por perda de dados por desinstalação, interrupções do serviço multijogador, incompatibilidades com dispositivos, perda de sequências ou estatísticas por erros técnicos, nem por danos indiretos ou consequentes.`,
        },
        {
          title: '9. Privacidade',
          body: `Sua privacidade é importante. Leia nossa Política de Privacidade para entender quais dados coletamos, como os usamos e seus direitos sob o GDPR. A Política de Privacidade é parte integrante destes Termos: https://www.letrixa.app/privacy`,
        },
        {
          title: '10. Modificações',
          body: `Reservamo-nos o direito de modificar estes Termos a qualquer momento. Avisaremos sobre mudanças importantes por meio de aviso no app e atualização da data "Última atualização". O uso continuado após as mudanças constitui aceitação dos novos termos.`,
        },
        {
          title: '11. Rescisão',
          body: `Você pode parar de usar o LETRIXA a qualquer momento desinstalando o app. Podemos suspender seu acesso se você violar estes termos, ou descontinuar o serviço com aviso prévio.

A desinstalação apaga todos os seus dados locais. Para excluir também os dados associados no servidor, escreva para letrixagame@gmail.com.`,
        },
        {
          title: '12. Resolução de disputas',
          body: `Estes termos são regidos pelas leis da Espanha. Qualquer disputa será resolvida nos tribunais de Ponferrada, Espanha. Antes de recorrer aos tribunais, tentaremos resolver disputas por meio de mediação de boa-fé.`,
        },
        {
          title: '13. Independência das cláusulas',
          body: `Se alguma parte destes Termos for considerada inválida ou inaplicável, o restante permanece em pleno vigor e efeito.`,
        },
        {
          title: '14. Contato',
          body: `Para dúvidas sobre estes Termos e Condições:

E-mail: letrixagame@gmail.com
Web: https://www.letrixa.app/

Desenvolvedor: Manuel López
Local: Ponferrada, Espanha`,
        },
      ],
    },
  },
}
