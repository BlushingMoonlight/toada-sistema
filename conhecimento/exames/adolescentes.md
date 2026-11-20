---
id: exames.adolescentes
versao: 0.1.0
titulo: Exames de 14 a 17 anos
area: exames
assina: CRN, CRM
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 14-17
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-065, DEC-012, DEC-035, DEC-064, DEC-056, DEC-052, DEC-051, DEC-010
fontes:
  - docs/pesquisa/exames-laboratoriais.md (seção 9 e a tabela "Cada marcador", coluna 14 a 17)
  - docs/pesquisa/micronutrientes.md (seção 9)
  - docs/pesquisa/regulacao.md (seção 5)
  - docs/fluxo/arvore.md (E7 e R7)
  - docs/fluxo/motor.md (peça 11)
  - Statistics Canada, CALIPER (https://www150.statcan.gc.ca/n1/pub/82-624-x/2016001/article/14637-eng.htm)
  - Lancet Haematology 2024, hemoglobina por idade (https://pubmed.ncbi.nlm.nih.gov/38432242/)
parametros:
  leitura_exame_dani: nao
  dose_suplemento: nao
  deficit_por_exame: nao
  peso_alvo_por_exame: nao
  quem_envia: responsavel
  adolescente_envia_sozinho: nao
  hormonios_aceitos: nao
  faixa_mostrada_so_se_da_idade: sim
  sugestao_comida_por_exame: nao
  ligacao_exame_peso_corpo: nao
  valor_critico_avisa_responsavel: sim
  arquivo_apagado_apos_salvar: sim
exercicios:
---

# Exames de 14 a 17 anos

**Rascunho para revisão do CRN e do CRM.** Não vale para o motor até `estado: aprovado` (DEC-051). As regras de 14 a 17
(DEC-012) ficam por cima de tudo.

**Entrega:** a área fica **desenhada no esqueleto e fora da primeira entrega dessa faixa** (DEC-065, Q-123; DEC-010).
Quando entrar, entra por este protocolo.

## Para quem vale

Adolescentes de 14 a 17 anos com o vínculo do responsável (DEC-035), e o próprio responsável, na Área do responsável
(R7).

## As regras

### 1. Quem envia

- **Só o responsável vinculado** envia o exame, pela Área do responsável › Exames do adolescente (R7). O adolescente
  **não envia** sozinho (DEC-065, Q-123).
- O caminho é o mesmo de E7a ([leitura-e-confirmacao.md](leitura-e-confirmacao.md)): do PDF, só as linhas de
  resultado; da foto, só a tabela; o **responsável** confirma cada valor; o arquivo é apagado depois de "Salvar".
- Antes do primeiro envio, o consentimento próprio dos exames, dado pelo responsável (texto do Jean, DEC-036).

### 2. A Dani não lê o exame

- A Dani **não lê, não explica e não comenta** o exame com o adolescente: sem texto fixo por marcador, sem lado a lado
  com os grupos, sem conversa sobre os valores (DEC-064, Q-149; DEC-065; `ia.md`, seção 6, item 14).
- Se o adolescente perguntar sobre o exame dele, a resposta é fixa (rascunho): "Sobre o seu exame, quem pode conversar
  com você é o seu pediatra. Se quiser, mostre o resultado para o seu responsável também."
- Pergunta geral ("o que é ferritina?") segue a regra de qualquer pergunta geral, sem os valores dele no meio
  (proposta; ver "Para o revisor").

### 3. A faixa: só a da idade

- Faixas de adulto **não servem** para vários marcadores: a fosfatase alcalina sobe no estirão; a creatinina é menor; a
  hemoglobina muda com idade e sexo (CALIPER) [secundário]. As faixas pediátricas variam muito entre laboratórios
  [secundário].
- O app mostra "dentro" ou "fora" **só quando a faixa do laudo é da idade** (o laudo diz a faixa etária, ou traz a faixa
  separada por idade). Sem faixa da idade, sem "dentro" nem "fora" (`arvore.md`, R7).
- Contexto do revisor, nunca usado como corte: hemoglobina no percentil 5, de 12 a 17 anos, 12,2 g/dL nas meninas e
  12,8 g/dL nos meninos [secundário]. Há valores próprios de lipídios para crianças e adolescentes (consenso 2016; SBP)
  [secundário].

### 4. O que não existe nesta faixa

| Não existe | Por quê |
| --- | --- |
| Testosterona e estradiol | Não são aceitos: a IA não os devolve e o servidor descarta antes da confirmação (DEC-065, Q-127) |
| Exame ligado a peso ou corpo | DEC-012; `arvore.md`, R7 |
| Sugestão de comida ou de suplemento por exame | DEC-012, DEC-056; nem com o Modo profissional ligado (DEC-052) |
| Miligramas de nutrientes | DEC-064, Q-149 |
| Tirar ou pôr déficit por causa do exame | De 14 a 17 nunca há déficit (DEC-012) |
| O lado a lado do exame com os grupos | A Dani não lê exame; os grupos aparecem sem ligação com o exame (DEC-064, Q-149) |

### 5. Valor crítico

- A mesma lista de [valores-criticos.md](valores-criticos.md), como **proposta**: as listas dos laboratórios têm faixas
  por idade [secundário], e a revisão médica (Q-153) precisa dizer se os cortes de adulto valem de 14 a 17.
- A mesma conferência a mais ("confira este número no papel"), feita pelo responsável.
- Confirmado: a mesma mensagem fixa (`ia.md`, 9.2) e o mesmo `alerta_seguranca` (motivo "exame crítico"), e o
  **responsável é avisado junto com o adolescente** (`arvore.md`, R7). A pausa vale para o que existe nessa faixa: as
  metas (que já não têm déficit nem sal) e a progressão do treino.
- O alerta sai com "Já tive atendimento" (do adolescente ou do responsável) ou com um exame novo, confirmado, com o
  mesmo marcador fora do corte (proposta, como em adultos).

### 6. Fora da faixa da idade, não crítico

- Não pausa nada. O responsável vê o valor com a faixa da idade e a indicação: "Este valor ficou fora da faixa do
  laboratório para a idade. Vale levar ao pediatra ou hebiatra."
- A regra de [fora-da-faixa.md](fora-da-faixa.md) (TFG, glicemia, HbA1c) **não** se aplica: não há déficit a tirar, e a
  TFG de adolescente usa outra fórmula. Proposta: com glicemia de jejum de 126 mg/dL ou mais, ou HbA1c de 6,5% ou mais,
  a indicação ao pediatra vem com a frase mais firme ("Vale marcar uma consulta com o pediatra logo") (ver "Para o
  revisor").

## Os limites fixos por cima

- As regras de 14 a 17 (DEC-012): sem perda de peso nem déficit, sem peso-alvo, sem sal, sem foto do corpo, sem dose de
  suplemento, **sem leitura de exame pela Dani**, a configuração mais protetiva.
- **Limite 13** (teto de suplemento): os tetos da faixa, para o que o adolescente já registra (zinco 34 mg, DEC-068,
  Q-160). Este protocolo não sugere nada.
- O IMC por idade (DEC-066) segue a peça 12 do motor; o exame nunca é ligado a ele.

## De 14 a 17 anos

Este protocolo é todo da faixa de 14 a 17.

## Quando indica um profissional

- **Pediatra ou hebiatra:** sempre, para qualquer exame.
- **Nutricionista:** para a comida.
- **Médico na hora** (pronto-socorro; SAMU 192 se houver sintoma): valor crítico.

## O que muda no Modo profissional

Nada. Nenhum item do Modo profissional vale de 14 a 17 (DEC-052).

## Fontes

- `docs/pesquisa/exames-laboratoriais.md`, seção 9 e a coluna "14 a 17" da tabela "Cada marcador".
- `docs/pesquisa/micronutrientes.md`, seção 9; `docs/pesquisa/regulacao.md`, seção 5 (LGPD, art. 14; ECA Digital).
- [Statistics Canada, CALIPER](https://www150.statcan.gc.ca/n1/pub/82-624-x/2016001/article/14637-eng.htm);
  [CALIPER na Croácia](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC7271758/);
  [Lancet Haematology 2024](https://pubmed.ncbi.nlm.nih.gov/38432242/);
  [SBP, dislipidemia na criança e no adolescente](https://www.sbp.com.br/fileadmin/user_upload/22336c-GPA_-_Dislipidemia_Crianca_e_Adoles.pdf)
  [todos secundário].
- DEC-012, DEC-035, DEC-064 (Q-149), DEC-065 (Q-123, Q-127), DEC-068 (Q-160).

## Para o revisor

1. **"A Dani não lê o exame" e a leitura do laudo pela IA:** o R7 usa o mesmo passo de E7a, em que a IA transcreve o
   laudo para o **responsável** conferir. Este rascunho entende que a transcrição para o responsável é permitida e que
   "não ler" quer dizer não explicar nem comentar com o adolescente. Se a regra for não mandar o laudo de adolescente à
   IA de jeito nenhum, o responsável digita os valores. Decidir (e talvez DEC).
2. **Valores críticos de 14 a 17:** os cortes de adulto valem? As listas têm faixas por idade [secundário] (Q-153).
3. **O adolescente vê os exames** que o responsável enviou? `arvore.md` (R7) não diz. Proposta: vê a lista e os valores,
   sem texto da Dani; o crítico ele recebe sempre. Ligado à Q-065 (o que o responsável vê).
4. **Como saber que a faixa é da idade:** proposta, o laudo dizer a faixa etária ou separar por idade. Confirmar.
5. **Glicemia e HbA1c altas de 14 a 17:** proposta de frase mais firme ao pediatra (seção 6). E se o app deve perguntar
   de novo `condicoes_saude` ao responsável.
6. **Pergunta geral sobre um marcador** feita pelo adolescente ("o que é ferritina?"): proposta, resposta geral sem os
   valores dele. Ou a resposta fixa do pediatra para tudo que for exame? Decidir.
