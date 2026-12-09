---
id: exames.leitura-e-confirmacao
versao: 0.1.0
titulo: A leitura do laudo, a confirmação de cada valor e o que fica guardado
area: exames
assina: CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-065, DEC-051, DEC-029, DEC-036, DEC-064
fontes:
  - docs/pesquisa/exames-laboratoriais.md (seções 3, 4 e 8, e a Conferência de 19/11/2026)
  - docs/fluxo/arvore.md (E7 e E7a)
  - docs/fluxo/dados.md (seção 11, exame_laboratorial e resultado_exame)
  - docs/fluxo/motor.md (peça 6 e peça 11)
  - Labcorp, tabela de conversão SI (https://www.labcorp.com/resource/si-unit-conversion-table)
  - Manual MSD, calculadora SI (https://www.merckmanuals.com/medical-calculators/SI_chem-es.htm)
  - arXiv 2610.00795 e CCLM 2025 (erros de leitura do GPT-4o em laudos)
parametros:
  leitura_exame_dani: sim
  pdf_texto_le_sem_ia_visao: sim
  pdf_envia_so_linhas_resultado: sim
  foto_envia_so_tabela: sim
  confirmacao_cada_valor: sim
  conferencia_extra_valor_critico: sim
  arquivo_apagado_apos_salvar: sim
  guarda_medico_cpf_pedido_convenio: nao
  hormonios_com_faixa_texto_linha_tempo: nao
  fator_glicose_mg_dl_para_mmol_l: 0.0555
  fator_creatinina_mg_dl_para_umol_l: 88.4
  fator_vitamina_d_ng_ml_para_nmol_l: 2.496
  fator_colesterol_mg_dl_para_mmol_l: 0.0259
  fator_triglicerideos_mg_dl_para_mmol_l: 0.0113
  fator_b12_pg_ml_para_pmol_l: 0.738
  fator_hemoglobina_g_dl_para_g_l: 10
  fator_plaquetas_mm3_para_10e9_l: 0.001
  potassio_valor_possivel_min_mmol_l: 1
  potassio_valor_possivel_max_mmol_l: 10
  teste_antes_de_lancar_laudos: 30
exercicios:
---

# A leitura do laudo, a confirmação de cada valor e o que fica guardado

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

Este protocolo diz o que a IA lê no laudo, como o servidor confere, como a pessoa confirma cada valor, o que fica
guardado e como as unidades são tratadas. Ele não interpreta nenhum valor: isso está em
[marcadores.md](marcadores.md), [valores-criticos.md](valores-criticos.md) e [fora-da-faixa.md](fora-da-faixa.md).

## Para quem vale

- Pessoas de 18 anos ou mais que enviam um exame de sangue **por iniciativa própria**, na área Exames (E7), entrega 4.
  A Dani nunca pede exame (DEC-065, Q-119).
- De 14 a 17 anos, o fluxo é outro (só o responsável envia): [adolescentes.md](adolescentes.md).
- Antes do primeiro envio, a pessoa aceita o **consentimento próprio dos exames** (o que vai à IA, quem recebe, em que
  país, que o arquivo é apagado). O texto é tarefa jurídica do Jean (DEC-036, Q-156).

## As regras

### 1. O caminho do laudo

```mermaid
flowchart TD
    A["Enviar exame (E7)"] --> B{"PDF ou foto?"}
    B -->|"PDF com texto"| C["O servidor tira o texto do PDF,<br/>sem IA de visão"]
    C --> D["Só as linhas de resultado<br/>vão à IA (sem cabeçalho)"]
    B -->|"Foto"| E["A pessoa enquadra só a tabela<br/>(ou recorta no aparelho)"]
    E --> F["A imagem da tabela vai à IA"]
    B -->|"PDF sem texto (escaneado)"| E
    D --> G["A IA devolve só o que leu,<br/>com o trecho de origem e a certeza"]
    F --> G
    G --> H["O servidor confere por regra fixa"]
    H --> I["A pessoa confere cada valor (E7a)"]
    I -->|"valor na regra de crítico"| J["Conferência a mais:<br/>'confira este número no papel'"]
    I --> K["Salvar"]
    J --> K
    K --> L["Só o confirmado vira resultado_exame"]
    K --> M["O arquivo é apagado"]
    L --> N["Valores críticos (motor, peça 11)"]
```

### 2. O que vai à IA

- **PDF com texto** (o baixado do site do laboratório): o servidor tira o texto **sem IA de visão** e manda à IA só as
  **linhas de resultado**. O cabeçalho (nome, nascimento, CPF ou RG, médico e registro, convênio, número do pedido)
  fica de fora (DEC-065, Q-122). É o caminho preferido: erra menos e não manda imagem para fora do Brasil.
- **Foto**: só a **tabela de resultados**. A pessoa enquadra só a tabela, ou recorta no aparelho antes de enviar.
- **PDF sem texto (escaneado)**: segue o caminho da foto (proposta; ver "Para o revisor").
- A IA é só o Claude, da Anthropic (DEC-186), sem pedido de **retenção zero**: a API apaga o que recebe em até 30
  dias, a não ser o conteúdo sinalizado pela política de uso dela ou o que a lei pedir, e não usa para treino
  [Central de Privacidade da Anthropic, lida em 09/12/2026]. Nunca vai o laudo inteiro: do exame, só as linhas de
  resultado, sem o cabeçalho (nome, CPF, nascimento); da bioimpedância, só a tabela. Nada pela Files API (nada guardado
  lá). A transferência vale só pelo consentimento do art. 33, VIII (DEC-167, DEC-172); sem ele,
  nada vai à IA.

### 3. O que a IA devolve

A IA **só transcreve**. Ela não interpreta, não completa e não diz o que o valor quer dizer. Para cada valor lido:

| Campo | O que é |
| --- | --- |
| Marcador | O nome como está no laudo e, se reconhecido, o marcador da lista fechada ([marcadores.md](marcadores.md)); se não, "outro" |
| Valor | O número como está no laudo, com o sinal "<" ou ">" quando houver ("< 0,5" fica "< 0,5", nunca "0,5") |
| Unidade | A unidade da linha ou do cabeçalho da coluna |
| Faixa do laudo | O texto da faixa como está, e o mínimo e o máximo quando der para separar |
| Sinal do laudo | H, L, asterisco, "valor crítico", "comunicado ao médico", quando houver |
| Trecho de origem | A linha do laudo de onde saiu o valor |
| Certeza | "Certo" ou "conferir"; na dúvida, "conferir" |

Mais a **data da coleta** e o **laboratório**. A IA nunca inventa um marcador que não está no laudo, nunca usa a coluna
"resultado anterior" e nunca preenche uma unidade que não está escrita.

### 4. Os erros esperados (a IA marca "conferir" e o servidor confere)

Da pesquisa (seção 4, opinião): "1.000" e "1,000"; plaquetas "250.000" lidas como 250; a coluna "resultado anterior" ou
um número da faixa no lugar do valor; o valor do marcador de cima na linha de baixo; a unidade inventada quando ela está
no cabeçalho; marcador "completado" que não estava no laudo; "< 0,5" virar "0,5"; datas de coletas diferentes
misturadas. Num estudo, o GPT-4o achou só **51,9%** dos erros de formato e foi o menos estável entre execuções
[secundário]. Por isso a confirmação da pessoa é obrigatória.

### 5. A conferência do servidor (regra fixa)

Antes de a pessoa ver, o servidor confere:

1. **Unidade conhecida** para o marcador (tabela da seção 7). Unidade desconhecida: o valor vem marcado "conferir" e não
   passa pela conversão.
2. **Valor possível para a vida.** Potássio entre **1 e 10 mmol/L** (exemplo da pesquisa, seção 4). Os outros
   marcadores: faixa possível a definir pelo revisor (proposta na seção "Para o revisor"). Fora do possível: "conferir".
3. **Data da coleta** não futura. Duas datas de coleta no mesmo laudo: a pessoa escolhe a coleta, e cada coleta vira
   um exame separado (proposta).
4. **Valor na regra de crítico** ([valores-criticos.md](valores-criticos.md)): marca para a conferência a mais.
5. **Hormônios** (testosterona, estradiol): guardados sem faixa, sem texto e sem linha do tempo (DEC-065, Q-127).

### 6. A confirmação pela pessoa (E7a)

- A pessoa vê primeiro a data da coleta e o laboratório; depois **cada valor, um por vez**, com o marcador, a unidade,
  a faixa do laudo e o trecho de onde saiu. Para cada um: "Confere" ou mudar.
- O que a IA não leu com certeza vem marcado.
- **O que não for confirmado não entra.** Não fica guardado em lugar nenhum, nem o valor que a IA leu e a pessoa
  corrigiu (cenário 14, variante B).
- **Valor na regra de crítico:** uma conferência a mais ("confira este número no papel"). Confirmado, o alerta sai na
  hora ([valores-criticos.md](valores-criticos.md)).
- **"Salvar"** só com cada valor conferido. Toques a partir de E7: "Enviar exame" 1, PDF ou foto 1, o arquivo 1, data
  e laboratório 1, um por valor, "Salvar" 1 (+1 por valor crítico) ([arvore.md](../../docs/fluxo/arvore.md), E7a).

### 7. As unidades e as conversões

O valor é **guardado como está no laudo**, com a unidade do laudo. A conversão serve para duas coisas: a conferência
do servidor e a comparação com a lista de valores críticos, que está na unidade comum no Brasil. A conta usa o fator
sem arredondar antes de comparar.

| Marcador | Comum no Brasil | Outra | Conta | Marca |
| --- | --- | --- | --- | --- |
| Glicose | mg/dL | mmol/L | mg/dL × 0,0555 = mmol/L (≈ ÷ 18) | [confirmado] |
| Creatinina | mg/dL | µmol/L | mg/dL × 88,4 = µmol/L | [confirmado] |
| Vitamina D (25-OH) | ng/mL | nmol/L | ng/mL × 2,496 = nmol/L (≈ × 2,5) | [confirmado] |
| Colesterol (total, LDL, HDL) | mg/dL | mmol/L | mg/dL × 0,0259 = mmol/L (≈ ÷ 38,67) | [confirmado] |
| Triglicerídeos | mg/dL | mmol/L | mg/dL × 0,0113 = mmol/L (≈ ÷ 88,57) | [confirmado] |
| Vitamina B12 | pg/mL | pmol/L | pg/mL × 0,738 = pmol/L | [confirmado] |
| Hemoglobina | g/dL | g/L | g/dL × 10 = g/L | [confirmado] |
| Ferritina | ng/mL | µg/L | igual | [confirmado] |
| Potássio, sódio | mEq/L | mmol/L | igual | [confirmado] |
| Plaquetas | /mm³ | × 10⁹/L | /mm³ ÷ 1.000 = × 10⁹/L | [confirmado] |
| Cálcio total | mg/dL | mmol/L | mg/dL × 0,2495 = mmol/L | [não confirmado; conta pela massa molar, fora da pesquisa] |
| Magnésio | mg/dL | mmol/L ou mEq/L | mg/dL × 0,4114 = mmol/L; mEq/L = mmol/L × 2 | [não confirmado; conta pela massa molar, fora da pesquisa] |
| HbA1c | % | mmol/mol | 6,5% = 48 mmol/mol | [não confirmado] |

- **A linha do tempo** de um marcador junta só resultados **da mesma unidade**. Se o laboratório ou a unidade mudou, o
  app avisa que a faixa mudou (pesquisa, seção 3).
- **Sem faixa no laudo:** o valor aparece sem "dentro" nem "fora". A faixa é **sempre a do laudo**; o Toada não tem
  tabela própria de faixa normal (pesquisa, seção 3). A única tabela fixa é a de valores críticos.

### 8. O que fica guardado e o que é apagado

| Fica (por resultado) | Fica (por exame) | Não fica |
| --- | --- | --- |
| Marcador, valor, unidade, faixa do laudo (texto, mínimo, máximo), sinal do laudo, crítico sim ou não, "confirmado pela pessoa" com a data | Data da coleta, laboratório, quem enviou | O arquivo (PDF ou foto), **apagado logo depois de "Salvar"** (Q-121); nome, CPF ou RG, médico, número do pedido, convênio; os valores lidos e não confirmados |

- A pessoa vê, corrige e apaga cada resultado e o exame inteiro (LGPD, art. 18): "Corrigir" e "Apagar este valor" em
  E7b; "Apagar exame" em E7.
- Corrigir um valor roda de novo a conferência de crítico.

### 9. O teste antes de lançar

Como o teste das 50 fotos do prato (DEC-016): **30 laudos inventados**, de laboratórios diferentes, PDF e foto,
contando o erro por campo (marcador, valor, unidade, faixa, data). Proposta da pesquisa (seção 4); o critério de
aprovação fica para o revisor e para o Jean.

## Os limites fixos por cima

- Nenhum limite numérico de `ciencia.md` (1 a 14) corta este protocolo diretamente. Por cima dele ficam: a lista de
  valores críticos ([valores-criticos.md](valores-criticos.md)), as mensagens fixas (DEC-011) e as regras de 14 a 17
  (DEC-012).
- **Só o número confirmado entra no motor** (motor, peça 6). Nada que a IA leu e a pessoa não confirmou muda meta,
  alerta ou texto.

## De 14 a 17 anos

Este protocolo não vale. Ver [adolescentes.md](adolescentes.md): só o responsável envia, sem hormônios, e a Dani não
lê nem comenta o exame com o adolescente.

## Quando indica um profissional

A leitura não indica ninguém por si. A indicação vem de [marcadores.md](marcadores.md) (texto por marcador),
[valores-criticos.md](valores-criticos.md) (médico na hora) e [fora-da-faixa.md](fora-da-faixa.md).

## O que muda no Modo profissional

Nada na leitura, na confirmação nem na guarda. O Modo profissional só acrescenta a sugestão de comida por exame
([exame-e-ingestao-profissional.md](exame-e-ingestao-profissional.md)).

## Fontes

- `docs/pesquisa/exames-laboratoriais.md`, seções 3 (faixa do laudo), 4 (leitura e unidades) e 8 (guarda), e a
  Conferência de 19/11/2026 (fatores de unidade confirmados; linha da B12 acrescentada).
- [Labcorp, tabela de conversão SI](https://www.labcorp.com/resource/si-unit-conversion-table) e
  [Manual MSD](https://www.merckmanuals.com/medical-calculators/SI_chem-es.htm) [confirmado].
- [arXiv 2610.00795](https://arxiv.org/pdf/2610.00795) e
  [CCLM 2025](https://www.degruyterbrill.com/document/doi/10.1515/cclm-2025-0089/html) [secundário].
- A Central de Privacidade da Anthropic (lida em 09/12/2026) e a DEC-186.
- DEC-065 (Q-121, Q-122, Q-127), DEC-029 (a foto do prato apagada), DEC-036 (tarefas jurídicas do Jean).

## Para o revisor

1. **Conversões de cálcio, magnésio e HbA1c** [não confirmado]: não estão nas fontes da pesquisa. Os fatores vêm da
   massa molar (cálcio 40,08; magnésio 24,305) e da equação NGSP/IFCC. Conferir antes de valer.
2. **Faixa de valor possível** por marcador: a pesquisa só dá o potássio (1 a 10 mmol/L). Proposta para os outros, a
   decidir: glicose 10 a 2.000 mg/dL; sódio 90 a 200 mmol/L; hemoglobina 2 a 25 g/dL; plaquetas 1 a 3.000 × 10⁹/L;
   cálcio total 3 a 20 mg/dL; magnésio 0,3 a 15 mg/dL. Todos **proposta, sem fonte**. Fora do possível, o valor só vem
   marcado "conferir"; nunca é descartado sozinho.
3. **PDF escaneado** (sem texto): a proposta é tratar como foto (só a tabela). Confirmar.
4. **Duas coletas no mesmo laudo:** a proposta é separar em dois exames. Confirmar.
5. **Linha do tempo em unidades diferentes:** hoje só junta a mesma unidade. Converter para mostrar junto é possível com
   os fatores confirmados; decidir se vale.
6. **Contexto da coleta** (proposta da pesquisa, seção 2, **fora do fluxo atual**): perguntar "treinou forte nos 3
   dias antes da coleta?" e "usa creatina ou biotina?" e guardar junto. Não interpreta; dá contexto ao profissional.
   Mudaria E7a (um toque a mais), então precisa de DEC antes.
7. O critério de aprovação do **teste dos 30 laudos** (erro aceitável por campo).
