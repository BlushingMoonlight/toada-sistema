# A base técnica do Toada

Escrito em 20/11/2026. A pasta `conhecimento/` guarda os **protocolos** de nutrição, treino, exames, medidas e
micronutrientes, e o **catálogo de exercícios**. É a base que o motor e a Dani usam (DEC-051, DEC-053), escrita para
ser **revisada e assinada** por um nutricionista (CRN), por um profissional de educação física (CREF) e, nos valores
críticos dos exames, por um médico (CRM) (DEC-058).

**Tudo começa como rascunho.** Um protocolo só vale para o motor com `estado: aprovado`, assinado. Enquanto isso, o
motor usa as regras fixas de `docs/fluxo/motor.md`, que são o mesmo conteúdo do rascunho.

## As regras que ficam por cima de tudo

- **Os limites fixos** de `docs/pesquisa/ciencia.md` ("Limites que o app nunca ultrapassa", 1 a 14): piso de calorias,
  déficit máximo, ritmo de perda e de ganho, proteína, gordura, água, sal, corrida, carga, energia disponível, teto de
  suplemento e o longão de 14 a 17. **Nenhum protocolo passa por cima deles**, nem aprovado. Eles protegem a pessoa
  até de um erro no protocolo (DEC-051).
- **As mensagens fixas de segurança** (DEC-011; rascunhos em `docs/design/voz.md`, seção 7, e `docs/fluxo/ia.md`,
  seção 9), que não são geradas pela IA.
- **As regras de 14 a 17 anos** (DEC-012): sem perda de peso nem déficit, sem peso-alvo, sem sal, sem foto do corpo,
  sem dose de suplemento, sem leitura de exame pela Dani, e a configuração mais protetiva.

## As pastas

| Pasta | O que tem | Quem assina |
| --- | --- | --- |
| `nutricao/` | Necessidades por objetivo e idade, distribuição por refeição, equivalentes e substituições, periodização (treino, descanso, prova), hidratação e sódio, suplementos, energia disponível, condições especiais, adolescentes | CRN |
| `treino/` | Avaliação inicial, divisões por dias, volume e intensidade, progressão e deload, corrida, bike, treino concorrente, adolescentes, contraindicações, análise de corrida e bike com o relógio (os padrões de risco também com o médico, DEC-082) | CREF (e CRM nos padrões de risco) |
| `exames/` | O que o Toada faz com cada marcador, os valores críticos, a leitura do laudo, 14 a 17 | CRN e CRM (os valores críticos, CRM) |
| `medidas/` | Os pontos de medida e o guia, a estimativa de gordura, a bioimpedância, as dobras, quando "mudou", os testes, 14 a 17 | CREF e CRN |
| `micronutrientes/` | Os grupos da semana, os nutrientes do Modo profissional, as referências, a ligação com os exames, vegetarianos, gestação, 14 a 17 | CRN |
| `exercicios.json` | O catálogo: músculos, equipamento, nível, padrão de movimento, região que carrega, substitutos, contraindicações e como fazer | CREF |

O modelo do cabeçalho está em [MODELO.md](MODELO.md).

## O cabeçalho de cada protocolo

Cada arquivo começa com um cabeçalho entre `---`:

- `id` (igual ao caminho: `nutricao/necessidades.md` → `nutricao.necessidades`) e `versao`;
- `titulo`, `area` e `assina` (CRN, CREF ou CRM);
- `vale_para`: objetivos, níveis, faixa etária (18+ e/ou 14-17) e condições;
- `modo_profissional`: `sim` quando o item só aparece com a chave ligada (DEC-052); nunca de 14 a 17;
- `estado` (`rascunho`, `em revisão`, `aprovado`), `aprovado_por` (nome e registro) e `aprovado_em` (AAAA-MM-DD);
- `decisoes` (as DEC) e `fontes`;
- `parametros`: os números que o motor usa. Os que têm limite fixo têm nomes combinados (ex.: `deficit_max_pct_gasto`,
  `proteina_max_g_kg`, `ul_zinco_mg_14_17`) e são conferidos pelo verificador;
- `exercicios`: os ids do catálogo citados.

## Como o profissional revisa e assina

Cada revisão é um **pull request**, como tudo no projeto. O Jean leva o protocolo ao profissional (Q-155) e o
profissional pode ler pelo GitHub ou pelo arquivo que o Jean mandar.

```mermaid
flowchart LR
    R["rascunho<br/>(0.x)"] --> V["em revisão<br/>(o profissional lê e comenta)"]
    V -->|"pede mudança"| R
    V -->|"aprova"| A["aprovado<br/>(1.0.0, assinado)"]
    A -->|"qualquer mudança ou 1 ano"| V
```

1. **Rascunho → em revisão.** Um PR muda `estado` para `em revisão`. O profissional comenta no PR ou devolve o
   arquivo com as marcas; o Claude ajusta no mesmo PR.
2. **Aprovar.** No PR de aprovação, o cabeçalho ganha `estado: aprovado`, `aprovado_por` (nome e número do registro:
   "CRN-3 12345", "CREF 012345-G/SP", "CRM/SP 123456") e `aprovado_em`, e a versão passa a `1.0.0`. O próprio
   profissional confirma no PR (comentário) ou numa declaração que o Jean guarda fora do repositório.
3. **Mudar um aprovado.** Toda mudança volta a `em revisão`, sobe a versão e pede nova assinatura. Uma vez por ano,
   todo protocolo aprovado volta a `em revisão` (DEC-058). A área do administrador avisa 30 dias antes.
4. **Os valores críticos dos exames** passam pelo médico (Q-153); a interpretação nutricional, pelo CRN.

O verificador **bloqueia** um protocolo aprovado sem o registro de quem assina, e um número que passe dos limites
fixos, em qualquer estado.

## Como um protocolo vira regra no motor

```mermaid
flowchart LR
    G["conhecimento/ no GitHub"] -->|"Merge na main"| ACT["Action 'Publicar no banco e no n8n'"]
    ACT --> W04["workflow 04<br/>Publicar conhecimento"]
    W04 --> T["tabelas protocolos,<br/>trechos_protocolo, exercicios"]
    T -->|"só estado: aprovado"| M["motor (34, 40, 44...)"]
    T -->|"busca nos aprovados"| D["a Dani (workflow 24)"]
    M --> S["conferência de segurança<br/>(limites fixos, workflow 21)"]
```

- Os `parametros` viram os números do motor; o texto vira os trechos que a Dani busca e cita
  (`docs/fluxo/arquitetura.md`, "A base técnica").
- Cada número que o motor gera guarda o `protocolo_usado` (id e versão), que a tela "Por que este número" mostra.
- **Antes do Merge** de qualquer mudança de protocolo, a Action "Rodar os cenários" roda as personas de
  `docs/fluxo/cenarios.md` (DEC-067). Na Fase 2, os cenários são conferidos à mão.

## O verificador

`node scripts/verificar_conhecimento.mjs`. A Action "Verificar conhecimento" roda o mesmo em todo PR que mexe em
`conhecimento/`. Ele confere:

1. o cabeçalho (campos, `id` igual ao caminho, versão, estado e assinatura de quem aprovou);
2. que nenhum número de `parametros` passe dos limites fixos de `ciencia.md`;
3. as regras de 14 a 17 (nenhum déficit, peso-alvo, sal, foto do corpo, teste de carga máxima, dose de suplemento,
   leitura de exame pela Dani nem bioimpedância);
4. que item do Modo profissional não valha de 14 a 17;
5. que todo exercício citado exista no catálogo, e que o catálogo esteja completo.
