# Questões abertas

O que falta o Jean decidir, juntado de todos os documentos. Cada documento também termina com as suas questões, no
lugar em que elas aparecem.

Como funciona:

- cada questão tem um número (`Q-NNN`), o documento de onde veio e, quando dá, uma sugestão;
- quando o Jean responde, a resposta vira uma decisão (`DEC-NNN` em [decisoes.md](decisoes.md)) e a questão sai
  daqui, no mesmo PR;
- a lista completa da Fase 1 está na Issue "Fase 1 — índice".

Próximo número livre: **Q-080**.

Entre parênteses, os documentos de onde a questão veio. Cada um tem as suas questões no fim, com mais contexto.

## Em aberto

As questões de produto da Fase 1 estão zeradas (DEC-032 a DEC-035). Estas são da **Fase 2, etapa 1** (a escolha
visual e o nome da IA). As duas primeiras destravam a etapa 2.

- **Q-072** Qual direção visual: A "Painel calmo", B "Noite de treino", C "Papel quente" ou uma mistura (por exemplo,
  A com o calor de C)? A pesquisa recomenda a A. (`docs/design/direcoes.md`, `docs/pesquisa/design-visual.md`)
- **Q-073** Qual nome para a IA: um dos 3 favoritos (Tuca, Dani, Ari) ou outro da lista? (`docs/pesquisa/nome-ia.md`)
- **Q-074** A IA tem gênero ou é neutra? Com nome neutro, as frases evitam "o" e "a" ("Aqui é Tuca"). (nome-ia)
- **Q-075** A pessoa pode trocar o nome da IA? (nome-ia)
- **Q-076** O app abre no tema do aparelho (claro ou escuro) ou tem um tema padrão? (design-visual)
- **Q-077** Vermelho só para erro e sinal de risco, nunca para comida, peso e treino? A pesquisa recomenda. (design-visual)
- **Q-078** Ícones: Phosphor (mais amigável) ou Lucide (mais neutro)? Os dois são de licença aberta. (design-visual)
- **Q-079** Já existe cor, fonte ou logo da marca Boora que o visual precisa respeitar? (design-visual)

## Tarefas fora do esqueleto (DEC-031)

Não mudam o fluxo; são coisas a fazer.

**Do Jean**
- **Q-061** Ver no painel da Hostinger em que país fica a VPS (LGPD: fora do Brasil, o banco é transferência
  internacional).
- **Q-009** Ver no registro.br se o `boora.com.br` está livre; senão, o `boora.app` ou parecido (DEC-038). O desenho
  não depende disso.
- **Q-060** Testar num iPhone e num iPad de verdade antes de cada entrega.

**Tarefas jurídicas do Jean (DEC-036)**
- **Q-006** Revisão geral de proteção de dados e saúde antes do lançamento (fortemente recomendada pelos 14 anos),
  incluindo o texto da devolução (DEC-034).
- **Q-064** Como aferir a idade além da autodeclaração (ECA Digital e Decreto 12.880/2026).
- **Q-065** O que o responsável pode ver. O Boora já aplica o vínculo de 14 a 17 (DEC-035), mais do que a leitura
  mínima da lei; falta confirmar o limite do que ele vê (a proposta: não vê a conversa nem os registros de comida e
  peso).
- **Q-013** Quem é o encarregado de dados (DPO).
- **Q-016** Quem escreve e revisa as mensagens fixas de segurança e a lista de palavras de risco.
- **Q-018** A vigência da Res. CFN 856/2026 e o PL 2338/2023.
- **Q-011** O pedido da marca no INPI (pessoa física ou CNPJ; com ou sem agente), e a busca do nome escolhido para a
  IA nas classes 9, 41, 42 e 44 (Q-073).
- As cláusulas-padrão da ANPD com a OpenAI (DEC-016) e com o Asaas, se for o caso.

**De pesquisa**
- **Q-063** O nome próprio da IA (pesquisa curta de nomes): `docs/pesquisa/nome-ia.md`, Fase 2.
- **Q-032** Segunda rodada para conferir os números marcados [não confirmado], incluindo o NASEM 2023. O preço da OpenAI
  não entra: o custo real é medido na prática pela área do administrador (DEC-037).
- A pesquisa visual da Fase 2: `docs/pesquisa/design-visual.md`.

## Respondidas

| Questão | Decisão |
| --- | --- |
| Q-001 Público | DEC-009 |
| Q-002 Escopo (e Q-025, Q-026, Q-043) | DEC-010 |
| Q-003 Preço | DEC-013 |
| Q-004 Cobrança | DEC-014 |
| Q-005 Profissionais | DEC-011 |
| Q-007 Social | DEC-017 |
| Q-008 Nome da IA | DEC-008 |
| Q-010 Subtítulo de loja | Saiu da lista (DEC-031) |
| Q-012 Idade mínima | DEC-012 |
| Q-014 Gravidez, renal, insulina | DEC-022 |
| Q-015 e Q-066 Sal | DEC-029 |
| Q-017, Q-035 a Q-039, Q-041, Q-042, Q-044, Q-045, Q-062, Q-067 Começo e telas | DEC-027 |
| Q-019 a Q-021, Q-023, Q-024, Q-027 a Q-032 Dados e motor | DEC-029 |
| Q-022 Ciclo menstrual | DEC-021 |
| Q-033 Direção de design | DEC-006 |
| Q-034 Início | DEC-007 |
| Q-040 Calorias da foto | DEC-019 |
| Q-046 a Q-050, Q-052 A IA e os avisos | DEC-028 |
| Q-051 Tom | DEC-020 |
| Q-053 Onde servir o app | DEC-015 |
| Q-054 Hospedagem | DEC-003 |
| Q-055 IA | DEC-016 |
| Q-056 a Q-058, Q-059 Técnica | DEC-030 (e DEC-018, avisos de falha) |
| Q-068 Teste sem cartão | DEC-032 |
| Q-069 Conta pausada | DEC-033 |
| Q-070 Devolução | DEC-034 |
| Q-071 Responsável aos 17 | DEC-035 |
