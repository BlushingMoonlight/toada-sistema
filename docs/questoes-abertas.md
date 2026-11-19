# Questões abertas

O que falta o Jean decidir, juntado de todos os documentos. Cada documento também termina com as suas questões, no
lugar em que elas aparecem.

Como funciona:

- cada questão tem um número (`Q-NNN`), o documento de onde veio e, quando dá, uma sugestão;
- quando o Jean responde, a resposta vira uma decisão (`DEC-NNN` em [decisoes.md](decisoes.md)) e a questão sai
  daqui, no mesmo PR;
- a lista completa da Fase 1 está na Issue "Fase 1 — índice".

Próximo número livre: **Q-068**.

Entre parênteses, os documentos de onde a questão veio (`docs/pesquisa/` ou `docs/fluxo/`). Cada um tem as
suas questões no fim, com mais contexto.

## Em aberto (Fase 1, 19/11/2026)

### A. Produto e negócio

- **Q-003** Modelo de negócio e preço: grátis com plano pago? Teste grátis? Quanto? Referências: R$ 49,90 a R$ 99,90 por ano. (visao, concorrentes)
- **Q-004** Como cobrar (Pix, cartão) sendo um site? (concorrentes)
- **Q-006** Consultar advogado de proteção de dados e saúde antes do lançamento? A pesquisa recomenda que sim, e com a idade mínima de 14 anos (DEC-012) o revisor recomenda fortemente. (regulacao)
- **Q-007** O Boora vai ter recurso social (treinar junto)? Isso aproxima do app "Boora" que já existe. (marca)

### B. Nome e marca

- **Q-063** Qual é o nome próprio da IA? Fazer uma pesquisa curta de nomes (disponibilidade, conflito com marcas, som em português)? (DEC-008)
- **Q-009** Domínio principal: .com.br ou .app? (marca, tecnico, arquitetura)
- **Q-010** Usar sempre um subtítulo nas lojas ("Boora: …")? (marca)
- **Q-011** Pedir a marca no INPI como pessoa física ou com CNPJ? Com um agente de propriedade industrial ou sozinho? (marca)

### C. Regulação e segurança

- **Q-064** Como aferir a idade além da autodeclaração (ECA Digital e Decreto 12.880/2026)? Num site, não há o sinal de idade da loja de apps. Levar ao advogado junto com a Q-006. (DEC-012, regulacao, entrada)
- **Q-065** Vínculo com o responsável: vale para todos de 14 a 16 anos (a leitura ampla do art. 24 do ECA Digital) ou só para redes sociais? O que o responsável vê: a proposta é configurações, consentimentos, avisos, tempo de uso e exclusão, mas não a conversa nem os registros de comida e peso, a menos que o adolescente compartilhe. (DEC-012, regulacao, entrada, arvore)
- **Q-066** Adolescentes: sem sugestão de sal (só água) e proteína com teto menor? As equações de energia do NASEM 2023 para 14 a 18 anos entram na segunda rodada (Q-032). (DEC-012, motor, ciencia)
- **Q-013** Quem é o encarregado de dados (DPO): interno ou serviço externo? (regulacao)
- **Q-014** Gravidez, doença renal, insulina: o app aceita essas pessoas com funções limitadas ou recusa? (regulacao)
- **Q-015** O "ajuste de sal" fica só como informação geral? (regulacao)
- **Q-016** Quem escreve e revisa as mensagens fixas de segurança e a lista de palavras de risco? (ia, motor)
- **Q-017** A tela de triagem no começo está boa? (entrada)
- **Q-018** Confirmar a vigência da Res. CFN 856/2026 e acompanhar o PL 2338/2023. (regulacao)

### D. Dados

- **Q-019** Foto do prato: guardar ou apagar depois da estimativa? A sugestão é apagar. (dados, tecnico)
- **Q-020** Fotos do corpo entram? A sugestão é: só para 18 ou mais, por iniciativa da pessoa; nunca de 14 a 17 (DEC-012). (dados, regulacao)
- **Q-021** Biotipo só para o tom do personal, fora dos números? (dados)
- **Q-022** Ciclo menstrual: registrar ou deixar fora? (dados)
- **Q-023** "Sexo usado nos cálculos", com "prefiro não dizer"? (dados)
- **Q-024** % de gordura: pedir? De qual método? Estimar por foto agora ou esperar validação? (ciencia)

### E. Ciência e motor

- **Q-027** Quanto da caloria do treino volta para a meta do dia: 0, 50, 75 ou 100%? (ciencia, motor, jornadas)
- **Q-028** Usar só fatores de rotina baixos (1,2 a 1,4) e deixar o ajuste da semana corrigir? (motor)
- **Q-029** Ajuste pelo peso: começa depois de quantas semanas, e com que máximo por semana? (motor)
- **Q-030** Pisos de 1.200 e 1.500 kcal fixos, ou sobem com o gasto em repouso? (ciencia)
- **Q-031** Foto: a IA dá as calorias direto, ou só reconhece os itens e a base calcula (proposta)? (motor)
- **Q-032** Segunda rodada de pesquisa para conferir os números não confirmados (Compendium, PubMed Central, SBME, sono, deload)? Precisa liberar esses sites na rede da sessão. (ciencia)

### F. Começo e telas

- **Q-035** Conta no fim do começo (proposta) ou no início? Entrar com Apple ou Google também? (entrada)
- **Q-036** Peso obrigatório no começo ou "não sei agora"? (entrada)
- **Q-037** A ordem do calendário "aos poucos" está boa? (entrada)
- **Q-038** A ação principal do Início muda com o momento (treino ou refeição): está bom? (arvore)
- **Q-039** Foto: conferir e "Salvar" (proposta) ou salvar direto com "Desfazer"? Perguntar sempre sobre óleo e molho? (arvore, concorrentes)
- **Q-040** Calorias em faixa ("600 a 800") ou em número? (concorrentes, tecnico)
- **Q-041** Peso do dia ou só a tendência por padrão? (design)
- **Q-042** Sequência de dias seguidos ou só constância semanal? (design)
- **Q-044** O Boora grava corrida com GPS? A proposta é não: registrar depois ou importar. (arvore)
- **Q-045** Os nomes de trabalho das seções: Hoje, Comida, Treino, Evolução, Você. (arvore)
- **Q-067** Ordem de implementação: está boa a ordem proposta em `arvore.md` (entrega 1: conta, Hoje, conversa, comida e água; 2: musculação; 3: corrida, caminhada e bike; 4: evolução e ajuste da semana; 5: voz e integrações)? (DEC-010, arvore)
- **Q-062** Primeira semana antes da conta: um modelo pronto de treino calculado no aparelho, sem IA (proposta: nada sai do aparelho antes da conta), ou uma sessão anônima no servidor, apagada se a conta não for criada (sai sob medida, mas os dados saem antes)? (entrada, motor)

### G. Personal e avisos

- **Q-046** A IA muda metas e treino sozinha ou sempre pede "Aplicar"? A proposta é: só os ajustes pequenos do dia sozinha. (design, ia)
- **Q-047** Registrar sozinho o que a pessoa conta na conversa (com "Desfazer") ou perguntar antes? (ia)
- **Q-048** No máximo 2 avisos por dia, silêncio à noite? (Atenção: o `ia.md` propõe 2 por dia e o `design.md`, 1.) Bom dia diário ligado ou desligado por padrão? (design, ia)
- **Q-049** Quem some: mensagens depois de 2 e 5 dias, e silêncio depois de 7? (design, jornadas)
- **Q-050** Sem avisos ligados: e-mail para quem some, ou nada? Pagar o WhatsApp? (jornadas, tecnico)
- **Q-051** Um tom só (parceiro) ou a pessoa escolhe? "Bravo" ou "parceiro"? (design, concorrentes, ia)
- **Q-052** Resumo da semana no domingo às 19h? (jornadas)

### H. Técnica

- **Q-053** Onde servir o app: no GitHub Pages (hoje) ou pelo Dokploy, na mesma VPS, a partir do repositório `boora`? A pesquisa recomenda o Dokploy: evita a regra do Pages contra uso comercial, deixa `app.` e `api.` no mesmo servidor (a sessão fica mais simples no Safari) e é um lugar só para cuidar. (tecnico, arquitetura, DEC-003)
- **Q-055** Qual IA, e em que país? Ela assina as cláusulas-padrão da ANPD? Testar o Haiku 5.5 contra o Sonnet 5.5 em 50 fotos? (regulacao, arquitetura)
- **Q-056** Integrar o Strava, mesmo com os termos sobre IA? Está desenhado na entrega 5 (DEC-010). (concorrentes, tecnico)
- **Q-057** Pedir autorização à USP para a TBCA ou começar só com TACO e Open Food Facts? Produtos lidos pela foto da tabela nutricional: base própria e envio ao Open Food Facts? (tecnico, jornadas)
- **Q-058** Exclusão de conta: na hora ou depois de alguns dias, para dar tempo de desfazer? (jornadas)
- **Q-059** As faixas de número dos workflows (00 a 69) estão boas? Por onde receber os avisos de falha? (arquitetura)
- **Q-060** Dá para testar num iPhone e num iPad de verdade antes de cada fase? (tecnico)
- **Q-061** Em que país está a VPS da Hostinger? Se for fora do Brasil, o banco com dados de saúde é transferência internacional (LGPD, arts. 33 a 36). (DEC-003, regulacao)

## Respondidas

- **Q-054** Onde hospedar o n8n e o Postgres → Dokploy na VPS da Hostinger (DEC-003).
- **Q-033** Direção de design → Painel do dia, com o tom do Treinador silencioso (DEC-006).
- **Q-034** O que abre primeiro → o Hoje; a conversa a 1 toque, sem ser seção (DEC-007).
- **Q-008** Nome da IA → um nome próprio, a escolher (DEC-008; o nome é a Q-063).
- **Q-001** Público → todos desde o lançamento; o tom se ajusta pela experiência (DEC-009).
- **Q-002** Escopo → tudo no esqueleto, com a ordem de implementação (DEC-010). Junto: Q-025 (voz), Q-026 (integrações) e Q-043 (código de barras no começo).
- **Q-005** Profissionais → sim, mas o desenho não depende deles; limites e mensagens de segurança fixos (DEC-011).
- **Q-012** Idade mínima → 14 anos, com o modo adolescente de 14 a 17 (DEC-012; a aferição é a Q-064 e o responsável, a Q-065).
