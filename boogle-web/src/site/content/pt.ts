import type { SiteContent } from '../types'

export const pt: SiteContent = {
  promo: {
    badge: 'PUBLICIDADE ELIMINADA',
    strip: 'Entre até 31 de dezembro e seja Premium grátis para sempre.',
    title: 'Adeus, anúncios. E Premium grátis para sempre.',
    desc: 'O LETRIXA não tem mais publicidade: nem banners nem anúncios entre as partidas. E todos que entrarem até 31 de dezembro — antigos e novos jogadores — são usuários Premium grátis para sempre, sem pagar e sem cadastro. Quem chegar depois terá que comprar.',
    points: ['Ligas privadas', 'Salas de até 10 jogadores', 'Multijogador ilimitado', 'Nome sem sufixo', 'Bots exclusivos', 'Backup na nuvem'],
    cta: 'Baixar grátis no Google Play',
  },
  ui: {
    skipToContent: 'Pular para o conteúdo',
    menu: 'Menu',
    language: 'Idioma',
    navGames: 'Menu principal',
    navHowToPlay: 'Como jogar',
    downloadTpl: 'Baixar {app}',
    playBadgeTop: 'Disponível no',
    discoverTpl: 'Conhecer {app}',
    joinWaitlist: 'Entrar na lista de espera',
    statusFree: 'Grátis no Google Play',
    statusBeta: 'Em teste fechado',
    statusNew: 'Novo',
    breadcrumbHome: 'Início',
    onThisPage: 'Nesta página',
    faqTitle: 'Perguntas frequentes',
    relatedTitle: 'Continue explorando',
    footerTagline: 'Jogos de palavras grátis para Android: encontre palavras, desafie seus amigos e suba no ranking.',
    footerGames: 'Jogos',
    footerGuides: 'Guias',
    footerLegal: 'Legal',
    browserDemo: 'Teste um tabuleiro no navegador',
    privacy: 'Política de privacidade',
    terms: 'Termos',
    deleteAccount: 'Excluir conta',
    contact: 'Contato',
    legalDesc: {
      privacy: 'Como o LETRIXA coleta, usa e protege seus dados: o que fica no seu celular, o que guardamos nos nossos servidores e seus direitos pela LGPD e pelo RGPD.',
      terms: 'Termos e condições de uso do LETRIXA: uso permitido, compras Premium, regras do multijogador e limitação de responsabilidade.',
      deleteAccount: 'Como excluir sua conta do LETRIXA e todos os dados dela, pelo app ou por e-mail, e o que exatamente é apagado.',
    },
    notFoundTitle: 'Página não encontrada',
    notFoundDesc: 'Esta página se perdeu em algum lugar do tabuleiro. Volte ao início ou escolha seu idioma.',
    notFoundCta: 'Voltar ao início',
  },

  home: {
    title: 'Palavras cruzadas e jogos de palavras grátis | Wexel e LETRIXA',
    description: 'Jogos de palavras grátis para Android: Wexel, palavras cruzadas com roda de letras e desafio diário; LETRIXA, tabuleiro tipo Boggle com duelos e ELO; e LexiBlitz.',
    eyebrow: 'Jogos de palavras · Android',
    h1: 'Palavras cruzadas e jogos de palavras grátis',
    lead: 'Três jogos e três jeitos de brincar com as palavras. Wexel é o nosso jogo de palavras cruzadas: ligue as letras de uma roda para preencher a grade, sem anúncios e sem internet. LETRIXA é um tabuleiro de letras tipo Boggle com partidas 1 contra 1 em tempo real. LexiBlitz é pura velocidade: letras obrigatórias, letras proibidas e um relógio que não perdoa.',
    wexel: {
      kind: 'Palavras cruzadas',
      tagline: 'Deslize o dedo pela roda. Preencha a cruzadinha.',
      desc: 'Ligue as letras de uma roda de seis ou sete para formar palavras e completar pequenas palavras cruzadas. Sem dicas escritas e sem cronômetro: a pista é a própria roda. Grátis, sem anúncios e sem internet.',
      points: ['450 palavras cruzadas grátis em 45 mundos', 'Desafio diário: uma palavra de 7 letras em 5 tentativas', 'A Forja roguelike, duelos 1 contra 1 com ELO e salas com amigos', 'Sem anúncios, sem compras e sem conta'],
    },
    letrixa: {
      tagline: 'Encontre palavras no tabuleiro. Vença seus amigos.',
      desc: 'Ligue letras vizinhas para formar palavras antes que o tempo acabe: sozinho, contra 17 bots ou contra jogadores de verdade, em 12 versões de idioma.',
      points: ['Pareamento 1 contra 1 em tempo real com ELO', 'Salas privadas e duelos por link', 'Uma palavra de 7 letras todos os dias'],
    },
    lexiblitz: {
      tagline: 'Forme palavras rápido. Vença a rodada.',
      desc: 'Cada rodada revela letras que você deve usar em ordem e letras que não pode usar. Encadeie palavras válidas e rápidas para liberar o multiplicador Vórtice.',
      points: ['300 fases de campanha', 'Arena em tempo real e torneios diários', '7 idiomas, cada um com seu dicionário'],
    },
    compareTitle: 'Qual jogo de palavras combina com você?',
    compareLead: 'Os três são grátis. O que muda é o ritmo e o tipo de desafio.',
    compareRows: [
      { label: 'Como se joga', letrixa: 'Ligar letras vizinhas num tabuleiro 4×4, 5×5 ou 6×6', lexiblitz: 'Digitar palavras que sigam as regras de letras de cada rodada', wexel: 'Você desliza o dedo por uma roda de letras para preencher uma cruzadinha' },
      { label: 'Ritmo', letrixa: 'De 1 a 2 minutos por tabuleiro, ou sem relógio', lexiblitz: 'Rodadas de poucos segundos; palavras rápidas valem o dobro', wexel: 'Sem cronômetro: cada cruzadinha no seu ritmo' },
      { label: 'Com outras pessoas', letrixa: '1 contra 1 ranqueado, salas com amigos e duelos por link', lexiblitz: 'Arena em tempo real, salas privadas e duelos por turnos', wexel: 'Duelos 1 contra 1 com ELO, salas de até 5 e a Forja ao vivo' },
      { label: 'Desafio diário', letrixa: 'Descobrir uma palavra de 7 letras em 5 tentativas', lexiblitz: 'O mesmo desafio para todo mundo, com sequência', wexel: 'Uma palavra de 7 letras em 5 tentativas, com sequência' },
      { label: 'Idiomas', letrixa: '12 versões de idioma', lexiblitz: '7 idiomas', wexel: '5 idiomas' },
    ],
    compareAvailability: 'Disponibilidade',
    guidesTitle: 'Aprenda LETRIXA: regras, modos e dicas',
    learnTitle: 'Aprenda a jogar: regras, modos e dicas',
    learnLead: 'Guias dos três jogos: as palavras cruzadas do Wexel, a tabela de pontos do LETRIXA e as regras de letras do LexiBlitz.',
    wexelGuides: [
      { title: 'Palavras cruzadas grátis com o Wexel', desc: 'Como resolver uma cruzadinha sem dicas, só com a roda de letras, e o que são os níveis dourados.' },
      { title: 'O desafio diário do Wexel', desc: 'Uma palavra de sete letras, cinco tentativas e a mesma para todo mundo a cada dia.' },
      { title: 'A Forja, o modo roguelike', desc: 'Rodadas com jogadas contadas, pontos por letra e uma melhoria para escolher entre uma rodada e outra.' },
    ],
    lexiGuides: [
      { title: 'Como jogar LexiBlitz', desc: 'Letras azuis em ordem, vermelhas proibidas, o Vórtice e a letra dourada.' },
      { title: 'Modos de jogo do LexiBlitz', desc: 'Campanha, Arena em tempo real, torneios, desafio diário, salas e cartas de poder.' },
      { title: 'Perguntas frequentes do LexiBlitz', desc: 'Preço, idiomas, jogar com amigos e desafio diário.' },
    ],
    whyTitle: 'Feitos para quem ama palavras',
    why: [
      { title: 'Dicionários de verdade em cada idioma', desc: 'Cada idioma tem a sua própria lista de palavras e distribuição de letras, então você sempre joga no idioma que realmente fala.' },
      { title: 'Grátis e sem assinaturas', desc: 'Os três jogos são gratuitos. Wexel e LETRIXA não têm anúncios, e o Premium do LETRIXA é um pagamento único, nunca uma mensalidade.' },
      { title: 'Independentes e feitos na Espanha', desc: 'Wexel, LETRIXA e LexiBlitz são criados e desenvolvidos por um desenvolvedor independente de Ponferrada (Espanha) e atualizados com frequência.' },
    ],
    faq: [
      { q: 'O que é o Wexel?', a: 'Um jogo de palavras cruzadas com roda de letras: você desliza o dedo por seis ou sete letras para formar as palavras que preenchem uma pequena cruzadinha. Tem 450 níveis em português, um desafio diário, a Forja e duelos 1 contra 1, e funciona sem internet.' },
      { q: 'Wexel, LETRIXA e LexiBlitz são grátis?', a: 'Sim. O Wexel é grátis de verdade: sem anúncios, sem compras e sem assinaturas. O LETRIXA é grátis no Google Play e não tem mais anúncios; além disso, quem entrar antes de 31 de dezembro ganha o Premium grátis para sempre. O LexiBlitz também é totalmente grátis.' },
      { q: 'Dá para jogar no iPhone ou no computador?', a: 'Ainda não. Por enquanto, os três jogos são apps para Android e não há versão para iOS.' },
      { q: 'Com qual jogo eu começo?', a: 'Se você gosta de palavras cruzadas e de jogar com calma, comece pelo Wexel. Se gosta de procurar palavras escondidas em um tabuleiro, experimente o [LETRIXA](page:letrixa). Se prefere reflexos e rodadas curtas, o LexiBlitz. Com os três você pode desafiar seus amigos.' },
      { q: 'Em quais idiomas dá para jogar?', a: 'O Wexel está em português (Brasil e Portugal), inglês (EUA e Reino Unido), espanhol, francês e italiano. O LETRIXA tem 12 versões de idioma: espanhol, inglês (EUA e Reino Unido), francês, alemão, italiano, português (Brasil e Portugal), holandês, indonésio, turco e polonês. O LexiBlitz está em espanhol, inglês, alemão, francês, italiano, português e turco.' },
    ],
    ctaTitle: 'Escolha um jogo e comece a jogar',
    ctaDesc: 'Nenhum obriga você a se cadastrar para jogar. Comece pelas palavras cruzadas do Wexel ou descubra o LETRIXA e o LexiBlitz.',
  },

  letrixa: {
    title: 'LETRIXA: jogo de formar palavras com letras, grátis e online',
    description: 'Forme palavras com letras em tabuleiros de 4×4 a 6×6, como um caça-palavras contra o relógio. Partidas 1 contra 1 com ELO, salas com amigos, 17 bots e palavra do dia.',
    eyebrow: 'Jogo de palavras grátis para Android',
    h1: 'LETRIXA: o jogo de palavras estilo Boggle para jogar com amigos',
    lead: 'Ligue letras vizinhas para formar palavras antes que o tempo acabe. Treine sozinho ou contra bots, suba no ELO em partidas 1 contra 1 em tempo real e mantenha sua sequência com uma nova palavra de 7 letras por dia.',
    stats: [
      { value: '12', label: 'idiomas' },
      { value: '100', label: 'conquistas' },
      { value: '17', label: 'bots' },
      { value: '11', label: 'ligas ELO' },
    ],
    howTitle: 'Como jogar LETRIXA',
    howLead: 'As regras cabem em três passos. As regras completas, a tabela de pontos e dicas estão no nosso [guia do jogo tipo Boggle](page:howToPlay).',
    howSteps: [
      { title: 'Ligue as letras', desc: 'Toque ou arraste sobre letras que se encostam: na horizontal, na vertical ou na diagonal. Cada casa só pode ser usada uma vez por palavra.' },
      { title: 'Forme palavras válidas', desc: 'As palavras precisam ter pelo menos três letras e estar no dicionário do idioma em que você joga. As válidas acendem em verde.' },
      { title: 'Busque palavras longas', desc: 'Uma palavra de 3 letras vale 1 ponto; uma de 8 vale 15. Palavras longas compensam, então fique de olho em prefixos e terminações.' },
    ],
    modesTitle: 'Seis jeitos de jogar',
    modesLead: 'Sozinho, contra bots, contra o relógio ou contra pessoas de verdade. Você escolhe como competir.',
    modes: [
      { tag: 'Ranqueada · ELO', title: '1 contra 1 em tempo real', desc: 'Encontramos um adversário do seu nível e vocês jogam ao vivo, rodada a rodada. Cada partida mexe no seu ELO.', guide: 'competitive' },
      { tag: 'Até 4 jogadores (10 com Premium)', title: 'Salas com amigos', desc: 'Crie uma sala, compartilhe o código ou o QR e joguem de 1 a 5 rodadas no mesmo tabuleiro, com placar ao vivo.', guide: 'friends' },
      { tag: '1 contra 1 assíncrono', title: 'Duelos', desc: 'Desafie um amigo com um link. Vocês jogam o mesmo tabuleiro quando puderem e vence a maior pontuação.', guide: 'friends' },
      { tag: '17 adversários', title: 'Modo bot', desc: 'Enfrente 17 bots com personalidade própria, do fácil ao especialista, e ganhe até três estrelas contra cada um.', guide: 'offline' },
      { tag: 'Uma palavra por dia', title: 'Desafio diário', desc: 'Descubra a palavra secreta de 7 letras em cinco tentativas. É a mesma para todo mundo que joga no seu idioma.', guide: 'daily' },
      { tag: 'Treino', title: 'Modo solo', desc: 'Modos Clássico, Infinito e Explorador em tabuleiros 4×4, 5×5 e 6×6, no seu ritmo.', guide: 'howToPlay' },
    ],
    featuresTitle: 'Tudo o que envolve o jogo',
    features: [
      { title: 'Ranking global e por idioma', desc: 'Suba de Iniciado a Lenda ao longo de 11 ligas. As temporadas duram três meses e o top 3 de cada idioma ganha uma insígnia.' },
      { title: 'Lista de amigos', desc: 'Adicione amigos com um link, veja o ELO deles e desafie para um duelo quando quiser.' },
      { title: 'Ligas privadas', desc: 'Um jogador Premium cria a liga e seus amigos entram com um código de 6 caracteres, mesmo na versão gratuita.' },
      { title: '100 conquistas e 15 níveis', desc: 'Desbloqueie conquistas por palavras, sequências, duelos e bots, e suba de nível conforme encontra mais palavras.' },
      { title: 'Sem cadastro obrigatório', desc: 'Comece a jogar na hora. Você só precisa de conta para comprar o Premium e sincronizar seu progresso.' },
      { title: 'Toque ou arraste', desc: 'Escolha como selecionar as letras, com efeitos sonoros, vibração e um botão de dica quando você empacar.' },
    ],
    premiumTitle: 'Premium: um pagamento só, sem assinatura',
    premiumDesc: 'O LETRIXA é grátis e sem anúncios. Se quiser mais, o Premium é um pagamento único (4,99 € na zona do euro) que vale por cinco anos. Quem entrar até 31 de dezembro tem grátis para sempre.',
    premiumPoints: ['Multijogador ilimitado (grátis: 15 partidas por dia)', 'Salas de até 10 jogadores', 'Criar ligas privadas', 'Bots exclusivos', 'Progresso salvo na nuvem'],
    languagesTitle: 'Jogue em 12 versões de idioma',
    languagesDesc: 'Cada versão tem seu próprio dicionário e sua distribuição de letras, então os tabuleiros ficam naturais em cada idioma. Os rankings também são separados por idioma.',
    faq: [
      { q: 'O LETRIXA é grátis?', a: 'Sim. O LETRIXA é gratuito para baixar e jogar, sem anúncios. O Premium é um pagamento único opcional que libera extras por cinco anos, mas quem entrar até 31 de dezembro tem grátis para sempre.' },
      { q: 'Preciso criar uma conta?', a: 'Não. Você pode começar a jogar na hora. A conta só é necessária para comprar o Premium e manter seu progresso entre aparelhos.' },
      { q: 'O LETRIXA funciona sem internet?', a: 'O treino, o modo bot e o desafio diário funcionam sem conexão. O 1 contra 1, as salas, os duelos e os rankings precisam de internet. Veja mais no guia do [jogo de palavras sem internet](page:offline).' },
      { q: 'Tem versão para iPhone?', a: 'Ainda não. Por enquanto o LETRIXA está disponível só para Android, no Google Play.' },
      { q: 'Como a pontuação é calculada?', a: 'Cada palavra vale pontos pelo tamanho: 3 letras = 1 ponto, 4 = 3, 5 = 5, 6 = 7, 7 = 10 e 8 ou mais = 15.' },
      { q: 'O LETRIXA é a mesma coisa que Boggle?', a: 'Não. O LETRIXA é um jogo original inspirado no formato clássico de grade de letras, com multijogador online, ranking ELO e dicionários em 12 versões de idioma. Não tem relação com Boggle nem com a Hasbro.' },
    ],
    ctaTitle: 'Pronto para encontrar palavras?',
    ctaDesc: 'Baixe o LETRIXA grátis no Android e desafie seus amigos hoje mesmo.',
  },

  guides: {
    howToPlay: {
      title: 'Jogo tipo Boggle online: regras e dicas | LETRIXA',
      description: 'Como jogar um jogo tipo Boggle online: regras, pontuação, tabuleiros de 4×4 a 6×6 e dicas para achar mais palavras. Grátis e com amigos no LETRIXA.',
      crumb: 'Regras e dicas',
      card: { title: 'Como jogar um jogo tipo Boggle', desc: 'Regras, tabela de pontos, tamanhos de tabuleiro e dicas para achar mais palavras.' },
      eyebrow: 'Regras · pontos · dicas',
      h1: 'Como jogar um jogo tipo Boggle online',
      lead: 'Se você já jogou o clássico dos dados com letras, conhece a ideia: encontrar o máximo de palavras numa grade de letras antes que o tempo acabe. Veja como funciona no LETRIXA, com adversários online e dicionários em 12 versões de idioma.',
      sections: [
        {
          id: 'o-que-e',
          h2: 'O que é um jogo tipo Boggle?',
          body: [
            'É um caça-palavras com um truque: as palavras não estão escondidas em linha reta. Você mesmo as monta ligando letras que se encostam num tabuleiro quadrado. Quanto mais palavras você encontra, e quanto mais longas elas são, mais pontos faz.',
            'O LETRIXA leva esse formato para o celular. Nada de chacoalhar dados, nada de ampulheta e nada de discussão sobre se a palavra vale: o jogo confere cada palavra no dicionário na hora.',
          ],
        },
        {
          id: 'regras',
          h2: 'As regras',
          body: ['Todos os tabuleiros seguem as mesmas regras simples:'],
          list: [
            'Ligue letras vizinhas: na horizontal, na vertical ou na **diagonal**.',
            'Use cada casa **só uma vez** na mesma palavra.',
            'As palavras precisam ter **pelo menos 3 letras**.',
            'Só valem palavras do dicionário do idioma em que você está jogando.',
            'Toque as letras uma a uma ou arraste o dedo sobre elas, como preferir.',
          ],
        },
        {
          id: 'pontuacao',
          h2: 'Pontuação: por que palavras longas importam',
          body: ['Os pontos crescem bem mais rápido que o tamanho da palavra, então uma única palavra longa pode valer mais que várias curtas.'],
          table: {
            head: ['Tamanho da palavra', 'Pontos'],
            rows: [['3 letras', '1'], ['4 letras', '3'], ['5 letras', '5'], ['6 letras', '7'], ['7 letras', '10'], ['8 letras ou mais', '15']],
          },
        },
        {
          id: 'tabuleiros',
          h2: 'Tamanhos de tabuleiro e modos de treino',
          body: [
            'No modo solo você escolhe um tabuleiro 4×4, 5×5 ou 6×6. No modo Clássico o tempo depende do tamanho: 1 minuto no 4×4, 1 minuto e meio no 5×5 e 2 minutos no 6×6. Tabuleiros maiores escondem mais palavras, e mais longas.',
          ],
          list: [
            '**Clássico**: tempo limitado com palavras bônus.',
            '**Infinito**: sem relógio, e você troca de tabuleiro quando quiser.',
            '**Explorador**: tente encontrar todas as palavras possíveis do tabuleiro.',
          ],
        },
        {
          id: 'diferencas',
          h2: 'O que muda em relação ao jogo de tabuleiro?',
          body: ['A essência é a mesma, mas jogar online permite coisas que uma caixa de papelão não consegue:'],
          list: [
            'Partidas 1 contra 1 em tempo real contra jogadores do seu nível, com [ranking ELO](page:competitive).',
            'Salas privadas e duelos por link para [jogar com amigos](page:friends), estejam onde estiverem.',
            'Um [desafio diário de palavras](page:daily) com sequência e ranking de temporada.',
            '17 bots para treinar, até [sem conexão com a internet](page:offline).',
            'Dicionários em 12 versões de idioma.',
          ],
        },
        {
          id: 'dicas',
          h2: 'Dicas para encontrar mais palavras',
          list: [
            'Procure começos e terminações comuns em português — DES-, RE-, -AR, -ADO, -ÇÃO, -MENTE — e monte a partir deles.',
            'Não esqueça as diagonais: são as ligações que mais passam despercebidas.',
            'Achou uma palavra curta? Tente aumentá-la. Uma palavra de 4 letras pode esconder outra de 6.',
            'As vogais são as pontes do tabuleiro: se travar, comece por elas.',
            'Use o botão de dica quando não enxergar mais nada: ele mostra uma palavra que está no tabuleiro.',
          ],
        },
      ],
      faq: [
        { q: 'Palavras na diagonal valem?', a: 'Sim. Letras que se tocam pelos cantos também são vizinhas, então as ligações na diagonal são válidas.' },
        { q: 'Posso usar a mesma letra duas vezes numa palavra?', a: 'Só se essa letra aparecer em duas casas diferentes. A mesma casa não pode ser repetida dentro da mesma palavra.' },
        { q: 'É grátis?', a: 'Sim, o LETRIXA é grátis para Android. [Veja tudo o que o LETRIXA oferece](page:letrixa).' },
      ],
      note: 'Boggle é uma marca registrada da Hasbro. O LETRIXA é um jogo independente e não tem vínculo nem aprovação da Hasbro.',
    },

    friends: {
      title: 'Jogo de palavras para jogar com amigos online | LETRIXA',
      description: 'Jogo de palavras multijogador para jogar com amigos: salas privadas com código ou QR, duelos por link, lista de amigos e ligas privadas. Grátis no Android.',
      crumb: 'Jogar com amigos',
      card: { title: 'Jogar um jogo de palavras com amigos', desc: 'Salas privadas, duelos por link, lista de amigos e ligas privadas.' },
      eyebrow: 'Multijogador · salas · duelos',
      h1: 'Um jogo de palavras multijogador para jogar com amigos',
      lead: 'Estejam no mesmo sofá ou em países diferentes, o LETRIXA oferece três formas de jogar com quem você conhece: salas ao vivo, duelos que cada um joga quando pode e ligas privadas.',
      sections: [
        {
          id: 'salas',
          h2: 'Salas ao vivo com código ou QR',
          body: [
            'Crie uma sala, escolha o número de rodadas (de 1 a 5) e compartilhe o código. Se seus amigos estiverem do seu lado, basta escanear o QR na sua tela.',
            'Todo mundo joga o mesmo tabuleiro ao mesmo tempo e a classificação é atualizada ao vivo. As salas criadas por jogadores gratuitos comportam até 4 pessoas; com Premium, até 10.',
          ],
        },
        {
          id: 'duelos',
          h2: 'Duelos: jogue quando for melhor para você',
          body: [
            'Não conseguem jogar juntos? Mande um duelo. Você compartilha um link ou código, cada um joga o mesmo tabuleiro quando puder e vence a maior pontuação.',
            'Um duelo fica aberto por até uma semana, e os duelos também somam pontos de temporada.',
          ],
        },
        {
          id: 'lista-de-amigos',
          h2: 'Sua lista de amigos',
          body: [
            'Convide amigos com um link: quando eles abrem e aceitam, vocês aparecem na lista um do outro. Dali você vê o ELO deles, confere o ranking entre amigos e desafia para um duelo.',
          ],
        },
        {
          id: 'ligas',
          h2: 'Ligas privadas para a sua turma',
          body: [
            'Para grupos que jogam sempre, uma liga privada cria uma classificação só de vocês por 7, 14 ou 30 dias. Um jogador Premium cria a liga e compartilha um código de 6 caracteres; qualquer um pode entrar, mesmo na versão gratuita.',
          ],
        },
        {
          id: 'como-comecar',
          h2: 'Como começar a jogar com amigos',
          ordered: true,
          list: [
            'Instale o LETRIXA no seu celular Android. É grátis.',
            'Entre no multijogador e crie uma sala, ou lance um duelo.',
            'Mande o código, o QR ou o link para seus amigos.',
            'Joguem o mesmo tabuleiro e comparem as pontuações.',
          ],
        },
      ],
      faq: [
        { q: 'Meus amigos precisam do app?', a: 'Sim, todo mundo joga no app LETRIXA para Android. Se alguém abrir seu link de convite sem o app instalado, é levado ao Google Play para baixá-lo.' },
        { q: 'Podemos jogar em idiomas diferentes?', a: 'Cada sala é jogada no seu próprio idioma. Se o seu app estiver em outro, o LETRIXA avisa antes de você entrar e a partida usa o idioma da sala.' },
        { q: 'Existe limite de partidas?', a: 'Jogadores gratuitos podem jogar 15 partidas multijogador por dia. O Premium remove o limite. Quer mais competição? Experimente as [partidas 1 contra 1 com ELO](page:competitive).' },
      ],
    },

    competitive: {
      title: 'Jogo de palavras competitivo: 1 contra 1 com ELO | LETRIXA',
      description: 'Partidas de palavras 1 contra 1 em tempo real: pareamento por ELO, 11 ligas de Iniciado a Lenda, temporadas de três meses e ranking por idioma.',
      crumb: '1 contra 1 e ELO',
      card: { title: 'Partidas 1 contra 1 competitivas com ELO', desc: 'Pareamento, pontuação ELO, 11 ligas e temporadas.' },
      eyebrow: 'Ranqueada · tempo real',
      h1: 'Um jogo de palavras competitivo: 1 contra 1 online com ELO',
      lead: 'Quer mais que partidas casuais? No modo ranqueado do LETRIXA você enfrenta pessoas reais do seu nível, cada partida conta e sua pontuação decide a liga em que você joga.',
      sections: [
        {
          id: 'pareamento',
          h2: 'Pareamento 1 contra 1 em tempo real',
          body: [
            'Escolha o formato da partida e o LETRIXA encontra um jogador de nível parecido procurando a mesma coisa. Vocês jogam o mesmo tabuleiro ao vivo, rodada a rodada, com as duas pontuações na tela, e você pode mandar uma reação para o adversário.',
          ],
        },
        {
          id: 'elo',
          h2: 'Como funciona o ELO',
          body: [
            'Todo mundo começa com 1000 de ELO. Vencer alguém mais forte rende mais pontos do que vencer alguém mais fraco, e perder para um adversário com pontuação menor custa mais. O número de rodadas da partida também influencia quanto o seu ELO se move.',
            'Só as partidas multijogador mudam o seu ELO. Se a conexão cair no fim de uma partida, o resultado é registrado quando você se reconectar.',
          ],
        },
        {
          id: 'ligas',
          h2: '11 ligas, de Iniciado a Lenda',
          body: ['Seu ELO coloca você em uma destas onze ligas, da mais baixa à mais alta:'],
          ordered: true,
          list: ['Iniciado', 'Aprendiz', 'Bronze', 'Prata', 'Ouro', 'Safira', 'Rubi', 'Diamante', 'Mestre', 'Grão-Mestre', 'Lenda'],
        },
        {
          id: 'temporadas',
          h2: 'Temporadas de três meses e insígnias',
          body: [
            'Os rankings funcionam em temporadas de três meses. Quando uma temporada termina, os três melhores de cada idioma ganham uma insígnia exclusiva.',
          ],
        },
        {
          id: 'rankings',
          h2: 'Ranking global e por idioma',
          body: [
            'Existe um ranking global e um para cada idioma, então você se compara com quem joga com o mesmo dicionário. O [desafio diário](page:daily) também tem seu próprio ranking de temporada.',
          ],
        },
        {
          id: 'bots',
          h2: 'Aqueça contra os bots',
          body: [
            'Antes de uma partida ranqueada, treine contra 17 bots com personalidade própria, do fácil ao especialista. As partidas contra bots não mudam o seu ELO, mas somam pontos de temporada, e dá para jogá-las [sem internet](page:offline).',
          ],
        },
      ],
      faq: [
        { q: 'O 1 contra 1 é grátis?', a: 'Sim. Jogadores gratuitos podem jogar 15 partidas multijogador por dia; com Premium é ilimitado.' },
        { q: 'Vou enfrentar alguém do meu nível?', a: 'O pareamento dá prioridade a jogadores com ELO parecido que escolheram o mesmo formato.' },
        { q: 'Também posso jogar com quem eu conheço?', a: 'Claro. Salas privadas e duelos não passam pelo pareamento: veja como [jogar com amigos](page:friends).' },
      ],
    },

    daily: {
      title: 'Palavra do dia de 7 letras, estilo Wordle | LETRIXA',
      description: 'Adivinhe a palavra do dia de 7 letras em cinco tentativas, no estilo Wordle. A mesma para todos no seu idioma, com sequência diária e ranking da temporada. Grátis.',
      crumb: 'Desafio diário',
      card: { title: 'O desafio diário de palavras', desc: 'Uma palavra de 7 letras por dia, cinco tentativas e ranking de temporada.' },
      eyebrow: 'Uma palavra por dia',
      h1: 'Palavra do dia: adivinhe a palavra de 7 letras, estilo Wordle',
      lead: 'Todo dia o LETRIXA esconde uma palavra de 7 letras. Você tem cinco tentativas para encontrá-la e, quanto mais rápido, mais pontos ganha. Leva poucos minutos, e é a mesma palavra para todo mundo que joga no seu idioma.',
      sections: [
        {
          id: 'como-funciona',
          h2: 'Como funciona o desafio diário',
          body: [
            'Forme uma palavra de 7 letras e envie. Depois de cada tentativa, as letras mostram se estão no lugar certo ou se estão na palavra, mas em outra posição, então cada tentativa aproxima você da resposta. São cinco tentativas.',
            'A palavra muda à meia-noite e é a mesma para todos que jogam no seu idioma, o que facilita comparar resultados com os amigos.',
          ],
        },
        {
          id: 'pontos',
          h2: 'Como os pontos são calculados',
          body: [
            'Sua pontuação depende da tentativa em que você acerta, mais um bônus de tempo de até 35 pontos que cai 7 a cada minuto e some depois de cinco minutos. O máximo é 135 pontos.',
          ],
          table: {
            head: ['Acerto na…', 'Pontos base'],
            rows: [['1ª tentativa', '100'], ['2ª tentativa', '80'], ['3ª tentativa', '60'], ['4ª tentativa', '40'], ['5ª tentativa', '20']],
          },
        },
        {
          id: 'sequencia',
          h2: 'Sequências e lembretes',
          body: [
            'Jogue todo dia para aumentar sua sequência. Há conquistas para sequências de 3 a 180 dias, e você pode programar um lembrete diário para não perder nenhuma palavra.',
          ],
        },
        {
          id: 'ranking',
          h2: 'Um ranking de temporada para o desafio',
          body: [
            'Os pontos do desafio diário se somam durante toda a temporada. No final, os três melhores de cada idioma recebem uma insígnia, então a constância vale mais que um dia de sorte. As temporadas funcionam como no [1 contra 1 com ELO](page:competitive).',
          ],
        },
        {
          id: 'compartilhar',
          h2: 'Compartilhe o resultado sem dar spoiler',
          body: [
            'Ao terminar, você pode compartilhar uma grade de quadrados coloridos que mostra quantas tentativas precisou, sem revelar a palavra.',
          ],
        },
        {
          id: 'palavras',
          h2: 'Palavras escolhidas com cuidado',
          body: [
            'As palavras do desafio vêm de listas revisadas para cada idioma, não de verbetes aleatórios do dicionário, então nada de abreviações estranhas. Elas seguem uma ordem fixa, e nenhuma se repete por anos.',
          ],
        },
      ],
      faq: [
        { q: 'A que horas a palavra muda?', a: 'À meia-noite, de acordo com a data do seu celular.' },
        { q: 'Dá para jogar o desafio diário sem internet?', a: 'Sim. As listas de palavras vêm dentro do app, então o desafio funciona sem conexão. Veja o que mais dá para [jogar sem internet](page:offline).' },
        { q: 'Posso repetir o desafio do dia?', a: 'Não. Cada desafio diário só pode ser jogado uma vez, para que todos disputem em igualdade.' },
      ],
      note: 'Wordle é uma marca registrada da The New York Times Company. O LETRIXA é um jogo independente e não tem vínculo nem aprovação dela.',
    },

    offline: {
      title: 'Jogo de palavras sem internet: jogue offline | LETRIXA',
      description: 'Jogo de palavras para jogar sem internet: treino em tabuleiros de 4×4 a 6×6, 17 bots do fácil ao especialista e o desafio diário. Grátis para Android.',
      crumb: 'Jogar sem internet',
      card: { title: 'Jogar um jogo de palavras sem internet', desc: 'Modos de treino, 17 bots e o desafio diário sem conexão.' },
      eyebrow: 'Solo · sem conexão',
      h1: 'Um jogo de palavras sem internet para quando não tem sinal',
      lead: 'No avião, no metrô ou só para economizar dados: os dicionários do LETRIXA vêm dentro do app, então você pode continuar encontrando palavras sem conexão com a internet.',
      sections: [
        {
          id: 'sem-conexao',
          h2: 'O que dá para jogar sem conexão',
          body: ['Tudo o que não envolve outros jogadores funciona sem internet:'],
          list: [
            'O **treino solo**, nos modos Clássico, Infinito ou Explorador.',
            'O **modo bot**, contra 17 adversários.',
            'O **[desafio diário](page:daily)**, com sua palavra de 7 letras.',
          ],
        },
        {
          id: 'treino',
          h2: 'Treine no seu ritmo',
          body: [
            'Escolha um tabuleiro 4×4, 5×5 ou 6×6 e um modo. O Clássico adiciona relógio e palavras bônus; o Infinito não tem tempo e deixa você trocar de tabuleiro à vontade; o Explorador desafia você a encontrar todas as palavras do tabuleiro.',
            'É o melhor jeito de aprender combinações de letras comuns antes de jogar contra pessoas. As regras estão no [guia do jogo tipo Boggle](page:howToPlay).',
          ],
        },
        {
          id: 'bots',
          h2: '17 bots com personalidade própria',
          body: [
            'Os bots cobrem quatro níveis de dificuldade, do fácil ao especialista. Vença-os para ganhar até três estrelas contra cada um, subir de nível e desbloquear conquistas. Alguns bots são exclusivos para jogadores Premium.',
          ],
        },
        {
          id: 'com-conexao',
          h2: 'O que precisa de conexão',
          body: [
            'Tudo o que envolve outros jogadores precisa de internet: o 1 contra 1 em tempo real, as salas, os duelos, os amigos e os rankings. Quando a conexão voltar, você pode partir para uma [partida com amigos](page:friends) ou um [1 contra 1 ranqueado](page:competitive).',
          ],
        },
        {
          id: 'dicas',
          h2: 'Como aproveitar melhor o jogo offline',
          list: [
            'Use o modo Explorador para ver quais palavras você deixou passar em cada tabuleiro.',
            'Treine em tabuleiros 6×6 para achar palavras longas, que valem até 15 pontos.',
            'Volte aos bots que você venceu com uma estrela e tente conseguir as três.',
          ],
        },
      ],
      faq: [
        { q: 'Preciso baixar mais alguma coisa?', a: 'Não. Os dicionários já vêm incluídos no app quando você instala.' },
        { q: 'Meu progresso é salvo quando jogo offline?', a: 'Sim. Suas estatísticas e conquistas ficam salvas no celular. Com Premium, também ficam guardadas na nuvem.' },
        { q: 'Jogar offline é grátis?', a: 'Sim. O treino, os bots e o desafio diário são grátis; só alguns bots exclusivos exigem Premium.' },
      ],
    },

    wordPuzzles: {
      title: 'Palavras cruzadas grátis, roda de letras e anagramas | Wexel',
      description: 'Palavras cruzadas com roda de letras, anagramas, caça-palavras e palavra do dia: qual jogo de palavras grátis escolher no Android, sem anúncios e sem internet.',
      crumb: 'Palavras cruzadas e roda de letras',
      card: { title: 'Palavras cruzadas, roda de letras e anagramas', desc: 'Qual jogo escolher se você gosta de palavras cruzadas, caça-palavras, anagramas ou da palavra do dia.' },
      eyebrow: 'Jogos de palavras grátis',
      h1: 'Palavras cruzadas, roda de letras e outros jogos de palavras grátis',
      lead: 'Se você gosta de palavras cruzadas, de caça-palavras ou de adivinhar a palavra do dia, veja aqui qual jogo combina com cada coisa. Todos são grátis para Android, e o Wexel e o LETRIXA funcionam sem internet.',
      sections: [
        {
          id: 'palavras-cruzadas',
          h2: 'Palavras cruzadas grátis com roda de letras',
          body: [
            'No [Wexel](wexel:crosswords) cada nível é uma pequena cruzadinha de cinco a oito palavras que se cruzam. Não há dicas escritas: a pista é uma roda de seis ou sete letras, e todas as palavras da grade se formam com elas. Você desliza o dedo de letra em letra e, se a palavra estiver na grade, ela é preenchida.',
            'São **450 palavras cruzadas** em português, em 45 mundos, sem cronômetro e sem anúncios. A cada dez níveis há um dourado, e as palavras que a grade não pede contam como extra.',
          ],
        },
        {
          id: 'roda-de-letras',
          h2: 'Jogos de roda de letras: mais que palavras cruzadas',
          body: [
            'A [roda de letras](wexel:wheel) vai além. No Wexel também tem **a roda que cresce**, que começa com quatro letras e ganha uma a cada vez que você encontra todas as palavras, e [a Forja](wexel:forge), uma roda roguelike em que você escolhe quais letras colocar e cada palavra pontua pelas suas letras.',
            'E para competir, os duelos do Wexel colocam dois jogadores na mesma cruzadinha: cada palavra é de quem a forma primeiro.',
          ],
        },
        {
          id: 'caca-palavras',
          h2: 'Se você gosta de caça-palavras: procure palavras num tabuleiro',
          body: [
            'No caça-palavras, as palavras ficam escondidas em linha reta. No [LETRIXA](page:letrixa) o tabuleiro vai de 4×4 a 6×6 e as palavras se formam ligando letras vizinhas em qualquer direção, inclusive na diagonal e fazendo curvas, então sempre há mais do que parece. É um [jogo tipo Boggle](page:howToPlay), contra o relógio e contra outras pessoas.',
          ],
        },
        {
          id: 'anagramas',
          h2: 'Anagramas: formar palavras com letras',
          body: [
            'Se você gosta de tirar todas as palavras possíveis de um punhado de letras, os dois jogos servem. No Wexel cada roda esconde várias palavras ao mesmo tempo: de ESCOLAR saem ECO, LAR ou RASO. No LETRIXA as palavras longas valem muito mais que as curtas, então vale a pena procurar prefixos e terminações.',
            'E se você travar com algumas letras, o [buscador de palavras com estas letras](wexel:finder) do Wexel mostra todas as que se formam com elas, de 3 a 7 letras, também com curingas.',
          ],
        },
        {
          id: 'palavra-do-dia',
          h2: 'A palavra do dia de 7 letras, estilo Wordle',
          body: [
            'Os dois têm um desafio diário com a mesma ideia: uma palavra de sete letras e cinco tentativas, com dicas de cor que mostram quais letras estão no lugar certo. No [LETRIXA](page:daily) é a mesma palavra para todos que jogam no seu idioma e soma para um ranking da temporada; no [Wexel](wexel:daily) você a procura numa roda de doze letras.',
            'Não acertou? Toda manhã o Wexel publica a resposta do desafio de ontem na sua [palavra do dia](wexel:blog), com o significado e frases de exemplo.',
          ],
        },
        {
          id: 'qual-escolher',
          h2: 'Qual jogo eu escolho?',
          table: {
            head: ['Se você gosta de…', 'Experimente'],
            rows: [
              ['Palavras cruzadas', 'Wexel'],
              ['Rodas de letras e anagramas', 'Wexel'],
              ['Caça-palavras e procurar palavras', 'LETRIXA'],
              ['Competir 1 contra 1 em tempo real', 'LETRIXA'],
              ['A palavra do dia', 'Wexel e LETRIXA'],
              ['Partidas rápidas, de reflexo', 'LexiBlitz'],
            ],
          },
        },
      ],
      faq: [
        { q: 'São palavras cruzadas com dicas?', a: 'Não. No Wexel a única pista é a roda de letras: todas as palavras da cruzadinha se formam com elas. Por isso cada nível leva um ou dois minutos e não é preciso saber sinônimos difíceis.' },
        { q: 'São grátis e sem anúncios?', a: 'Sim. O Wexel não tem anúncios nem compras, e o LETRIXA não tem mais anúncios. Os dois são grátis no Google Play.' },
        { q: 'Dá para jogar sem internet?', a: 'Sim. As palavras cruzadas e o desafio diário do Wexel, e o modo solo, os bots e o desafio diário do LETRIXA funcionam sem conexão. Veja o que mais dá para [jogar sem internet](page:offline).' },
        { q: 'Em quais idiomas eles estão?', a: 'O Wexel está em português (Brasil e Portugal), inglês, espanhol, francês e italiano. O LETRIXA tem 12 versões de idioma, entre elas alemão, holandês, indonésio, turco e polonês.' },
      ],
      note: 'Boggle é uma marca registrada da Hasbro e Wordle, da The New York Times Company. Wexel e LETRIXA são jogos independentes, sem relação com elas.',
    },
  },
}
