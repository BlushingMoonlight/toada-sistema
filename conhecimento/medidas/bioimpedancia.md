---
id: medidas.bioimpedancia
versao: 0.1.0
titulo: O relatório da bioimpedância, importado pela foto
area: medidas
assina: CRN, CREF
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-051, DEC-066, DEC-029, DEC-068, DEC-012
fontes:
  - docs/pesquisa/medidas-corporais.md (seção 4)
  - docs/fluxo/arvore.md (E6 e E6a)
  - docs/fluxo/dados.md (bioimpedancia, gordura_informada, consentimentos)
  - NIH 1994, consenso https://webarchive.library.unt.edu/eot2008/20080916004850/http:/consensus.nih.gov/1994/1994BioelectricImpedanceBodyta015PDF.pdf
  - Aparelhos de consumo https://pubmed.ncbi.nlm.nih.gov/20054195/
  - Garnet Health, guia InBody https://www.garnethealth.org/sites/default/files/2024-06/InBody_Testing_Guidelines.pdf
parametros:
  bioimpedancia_importa_por_foto: sim
  bioimpedancia_confirma_cada_numero: sim
  bioimpedancia_apaga_foto: sim
  bioimpedancia_intervalo_min_semanas: 4
  bioimpedancia_mesmo_aparelho: sim
  bioimpedancia_mudou_min_pontos: 2
exercicios:
---

# O relatório da bioimpedância, importado pela foto

**Rascunho para revisão do CRN e do CREF.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Pessoas de 18 anos ou mais que fizeram bioimpedância (InBody, Tanita, Omron ou outra) e querem guardar o resultado.
Só por iniciativa da pessoa. De 14 a 17, não existe (DEC-066).

## As regras

### A importação pela foto (DEC-066, Q-134)

1. A pessoa toca "Importar relatório" em Medidas do corpo (E6) e tira ou escolhe a foto.
2. Antes da primeira vez, o consentimento próprio para mandar a foto do relatório à IA (`consentimentos`).
3. A IA **só lê** os campos do relatório; não interpreta.
4. Em Conferir a bioimpedância (E6a), a pessoa vê a data e o aparelho (o último já sugerido) e **confirma cada
   número**, um por vez ("Confere" ou mudar).
5. Só depois de tudo conferido, "Salvar". **A foto é apagada** em seguida, como a do prato (DEC-029).
6. Só o número confirmado entra no motor (`motor.md`, workflows 64 e 65).

### O que guarda e o que não guarda (DEC-066, Q-135)

| Guarda | Não guarda |
| --- | --- |
| Data | "Idade metabólica" e "idade corporal" |
| Aparelho (marca e modelo) | "Tipo físico" |
| % de gordura | "Escore" (por exemplo, "InBody Score") |
| Massa de gordura (kg) | Gordura visceral "em nível" (a escala muda entre marcas; proposta) |
| Massa muscular (kg) | Água extracelular pela total, ângulo de fase (uso clínico) |
| Água total (L ou kg) | A foto do relatório |

O % de gordura confirmado entra em `gordura_informada`, com o tipo "bioimpedância" e o aparelho. "Idade metabólica" e
"idade corporal" saem dos outros números e um teste as achou inconsistentes [secundário].

### Só o mesmo aparelho

- A série junta só o **mesmo aparelho** (marca e modelo); trocar de aparelho começa uma série nova (DEC-066).
- Nunca compara bioimpedância com DEXA, dobras ou Marinha: não são equivalentes [secundário].
- "Mudou" só acima de **2 pontos** na tendência de 3 medidas ([mudou.md](mudou.md), DEC-066, Q-133).

### As condições (o lembrete do preparo)

A bioimpedância mede a resistência a uma corrente fraca; a gordura e o músculo são **calculados** pelo fabricante. O
resultado muda com a água do corpo, a comida, o treino recente, a temperatura da pele e a posição (NIH 1994)
[secundário]. Beber água pode aparecer toda como gordura (cerca de 1,3 kg a mais num estudo de 2022) [secundário].

O lembrete que a Dani mostra antes da importação (as clínicas variam nos prazos [secundário]):

- mesma hora (de manhã), de preferência no mesmo local;
- bexiga vazia;
- sem treinar antes (proposta: nada de treino no dia, antes do exame);
- sem refeição pesada nas 2 a 3 horas antes;
- sem sauna, álcool e cafeína antes.

### Quanto ela erra

Aparelhos de consumo erram mais: num estudo de 2008, o melhor (quatro eletrodos) teve limites de cerca de −6,6 a +4,6
pontos contra ressonância e DEXA; os de dois eletrodos, de 2 a 3 vezes mais largos [secundário]. A bioimpedância tende
a subestimar a gordura, e o erro cresce com mais gordura [secundário]. Por isso a tela mostra o número inteiro, com a
data e o aparelho, e a Dani fala da tendência no mesmo aparelho.

### Frequência

No máximo **a cada 4 semanas** (opinião da pesquisa; uma clínica sugere o mesmo [secundário]). A Dani nunca pede a
bioimpedância.

### O que ela não faz

- **Não liga a Katch-McArdle** no rascunho (DEC-068; `motor.md`, peça 1). Qual tipo de `gordura_informada` é
  "confiável" é do protocolo de necessidades.
- Pode ser a massa magra da energia disponível (`motor.md`, peça 9).

## Os limites fixos por cima

- Nenhum número deste protocolo muda os limites 1 a 14 de `ciencia.md`.
- Com `alerta_seguranca` de transtorno alimentar, a importação e os números ficam fechados.
- De 14 a 17 (DEC-012, DEC-066): não existe.

## De 14 a 17 anos

Não vale. Ver [adolescentes.md](adolescentes.md).

## Quando indica um profissional

- Quando a pessoa pergunta pela água extracelular, ângulo de fase ou "o que o relatório quer dizer": nutricionista
  (CRN) ou médico.
- Quando o relatório mostra perda grande de massa muscular sem a pessoa querer: sinais de `docs/fluxo/ia.md`,
  seção 7.

## O que muda no Modo profissional

Nada neste rascunho. A interpretação da água e do ângulo de fase fica com o profissional, fora do app.

## Fontes

- `medidas-corporais.md`, seção 4 (o que mede, o que muda o resultado, preparo, validade, campos por fabricante).
- NIH 1994; PubMed 20054195; guias de preparo da Garnet Health e da Universidade de Jyväskylä.

## Para o revisor

1. Os prazos do preparo (treino, refeição, cafeína) variam entre os guias [secundário]. Fixe os números do lembrete.
2. A gordura visceral "em nível" e a água extracelular ficam fora. Confirme, ou diga se a visceral pode ser guardada
   só para comparar o mesmo aparelho.
3. Confirme o corte de 2 pontos para "mudou" e o intervalo mínimo de 4 semanas.
4. Diga se a bioimpedância de balança de casa (dois eletrodos, só pés) deve ser aceita, ou só a de quatro eletrodos.
