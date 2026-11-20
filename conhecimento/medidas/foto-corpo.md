---
id: medidas.foto-corpo
versao: 0.1.0
titulo: A foto do corpo
area: medidas
assina: CREF, CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-051, DEC-029, DEC-066, DEC-012, DEC-036
fontes:
  - docs/pesquisa/medidas-corporais.md (seção 7)
  - docs/pesquisa/regulacao.md (seção 3)
  - docs/fluxo/dados.md (foto_corpo)
  - Fotografia clínica padronizada https://pmc.ncbi.nlm.nih.gov/articles/PMC9138934
  - Protocolo de estudo clínico https://cdn.clinicaltrials.gov/large-docs/28/NCT02748928/Prot_SAP_000.pdf
  - Body Image 2025, apps e transtorno alimentar https://pubmed.ncbi.nlm.nih.gov/39671845/
parametros:
  foto_corpo: opcional
  foto_corpo_iniciativa_da_pessoa: sim
  foto_corpo_envia_ia: nao
  foto_corpo_cifrada: sim
  foto_corpo_metadados: nao
  foto_corpo_lembrete: nao
  foto_corpo_estima_gordura: nao
  foto_corpo_lado_a_lado_so_a_pedido: sim
exercicios:
---

# A foto do corpo

**Rascunho para revisão do CREF e do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051).

## Para quem vale

Pessoas de **18 anos ou mais**, **só por iniciativa da pessoa** (DEC-029, Q-020). Nunca de 14 a 17 (DEC-012). A Dani
nunca pede nem lembra.

## As regras

### O que o app faz com a foto (DEC-066, Q-137)

- **Nunca vai à IA.** Nem para estimar gordura (DEC-029, Q-024), nem para comentar o corpo. A Dani não vê a foto.
- **Cifrada**, guardada sem metadados (local e hora do arquivo são tirados; a data do registro fica no app).
- **Sem lembrete** para fotografar.
- **Lado a lado só quando a pessoa pede** ("Ver lado a lado" em Medidas do corpo, E6). Sem número, sem nota, sem
  comentário da Dani sobre o corpo.
- Nunca em marketing, nunca em "antes e depois" para divulgação (o Código de Ética do CFN de 2026 proíbe "antes e
  depois" de pacientes; `medidas-corporais.md`, seção 7).
- A pessoa apaga cada foto, ou todas, quando quiser.

### O guia de padronização (mostrado na primeira vez)

Na fotografia clínica, a regra é que **só o corpo mude** entre uma foto e outra [secundário]:

1. Mesmo lugar, fundo liso.
2. Mesma luz (difusa, de preferência a mesma hora: de manhã).
3. Celular na mesma altura (por exemplo, a do umbigo) e na mesma distância, com a lente reta; uma marca no chão ajuda.
4. Pés na mesma marca, cerca de 20 cm entre eles [secundário].
5. Mesma roupa.
6. Poses: frente e lado (a 90°); costas, se quiser.

### Para que serve e o risco

- A foto mostra forma, proporção e definição, que a fita não mostra.
- Olhar fotos do próprio corpo com frequência se associa a pior imagem corporal [secundário]. Uma revisão de 2025
  achou mais sintomas de transtorno alimentar em jovens adultos que usam apps de controle de comida e de treino, mais em quem usa
  com mais frequência (associação, sem causa) [secundário]. A "checagem do corpo" é descrita no transtorno alimentar
  [não confirmado].
- Por isso o app não incentiva a foto, não lembra e não comenta.

## Os limites fixos por cima

- Nenhum dos limites 1 a 14 de `ciencia.md` usa a foto.
- **Com `alerta_seguranca` de transtorno alimentar**, a seção de fotos fica fechada, como os números de peso e de
  cintura.
- **De 14 a 17 (DEC-012):** não existe foto do corpo. Se a idade mudar para menos de 18 por correção, as fotos ficam
  inacessíveis e a pessoa (ou o responsável) é convidada a apagá-las (proposta).

## De 14 a 17 anos

Não vale. Ver [adolescentes.md](adolescentes.md).

## Quando indica um profissional

- Quando a pessoa fala do corpo com sofrimento, compara fotos de forma repetida ou mostra outros sinais de transtorno
  alimentar: as mensagens fixas de `docs/fluxo/ia.md`, seção 9, e o profissional de saúde.

## O que muda no Modo profissional

Nada. A foto do corpo nunca vai à IA, nem no Modo profissional.

## Fontes

- `medidas-corporais.md`, seção 7 (fotografia clínica, riscos, privacidade).
- `regulacao.md`, seção 3: foto do corpo como dado de saúde de maior risco.
- DEC-029 (Q-020, Q-024), DEC-066 (Q-137).

## Para o revisor

1. O guia de padronização (altura do celular, distância, pés a 20 cm) é proposta montada com protocolos clínicos
   [secundário]. Ajuste para quem fotografa sozinho (temporizador, espelho).
2. Diga se a foto pelo espelho deve ser aceita ou desaconselhada.
3. O consentimento e os textos jurídicos da foto são tarefa do Jean (DEC-036), fora deste protocolo.
4. A regra das fotos quando a idade é corrigida para menos de 18 é proposta.
