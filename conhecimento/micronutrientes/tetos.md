---
id: micronutrientes.tetos
versao: 0.1.0
titulo: Os tetos de ingestão (UL) para o aviso de suplemento
area: micronutrientes
assina: CRN
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma, gestacao, lactacao
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-051, DEC-056, DEC-064, DEC-068
fontes:
  - docs/pesquisa/ciencia.md (limite 13)
  - docs/pesquisa/micronutrientes.md (conferência de 20/11/2026, seção 3 e "O que muda nas propostas")
  - docs/fluxo/ia.md (seção 9.5)
  - docs/fluxo/cenarios.md (cenário 11)
  - NASEM 2019, Apêndice J, UL de vitaminas e de elementos (https://nap.nationalacademies.org/read/25353/chapter/28)
  - NASEM 2011, cálcio e vitamina D (https://www.nationalacademies.org/read/13050/chapter/24)
parametros:
  ul_ferro_mg: 45
  ul_vitamina_d_ug: 100
  ul_zinco_mg: 40
  ul_folato_ug: 1000
  ul_zinco_mg_14_17: 34
  ul_folato_ug_14_17: 800
  ul_calcio_mg_14_17: 3000
  ul_calcio_mg: 2500
  ul_magnesio_suplemento_mg: 350
  aviso_comparacao: maior_que
  pausa_metas: nao
exercicios:
---

# Os tetos de ingestão (UL) para o aviso de suplemento

**Rascunho para revisão do CRN.** Não vale para o motor até `estado: aprovado` (DEC-051). O limite 13 de
`ciencia.md` já vale como regra fixa enquanto isso.

## Para quem vale

Quem registra um suplemento com ferro, vitamina D, zinco, folato (ácido fólico), cálcio ou magnésio, de 18 anos ou
mais. A tabela de 14 a 18 está citada abaixo e é usada pelo [adolescentes.md](adolescentes.md).

## As regras

### O que é o teto

- O **UL** é o maior consumo diário que provavelmente não traz risco. **Não é meta** [confirmado, NASEM 2011].
- O aviso é **um aviso, nunca uma dose**. A Dani nunca diz "pode tomar até X" nem "diminua para Y" (`cenarios.md`,
  cenário 11).

### Os tetos

Adultos, 19 anos ou mais [confirmado, NASEM 2019, Apêndice J]:

| Nutriente | Teto (UL) por dia | Parâmetro | Observação |
| --- | --- | --- | --- |
| Ferro | 45 mg | `ul_ferro_mg` | Limite 13 |
| Vitamina D | 100 µg (4.000 UI) | `ul_vitamina_d_ug` | Limite 13; 1 µg = 40 UI [confirmado] |
| Zinco | 40 mg | `ul_zinco_mg` | Limite 13 |
| Folato | 1.000 µg | `ul_folato_ug` | Só ácido fólico de suplemento e de fortificado |
| Cálcio | 2.500 mg (19 a 50) | `ul_calcio_mg` | Proposta de aviso; de 51 em diante, ver "Para o revisor" |
| Magnésio | 350 mg | `ul_magnesio_suplemento_mg` | Só de suplemento e remédio; proposta de aviso |

De 14 a 18 anos [confirmado, NASEM 2019, Apêndice J; DEC-068]:

| Nutriente | Teto (UL) por dia | Parâmetro |
| --- | --- | --- |
| Zinco | 34 mg | `ul_zinco_mg_14_17` |
| Folato | 800 µg | `ul_folato_ug_14_17` |
| Cálcio | 3.000 mg | `ul_calcio_mg_14_17` |
| Ferro, vitamina D, magnésio de suplemento | iguais aos de adulto (45 mg, 100 µg, 350 mg) | os de adulto |

- **Aos 18 anos:** a NASEM põe os 18 anos na faixa de 14 a 18. No Toada, 18 anos é adulto. Proposta: aos 18, usar
  **o menor teto de cada par** (zinco 34 mg, folato 800 µg, cálcio 2.500 mg), que é o mais protetor. Ver "Para o
  revisor".

### Como o aviso funciona

1. A pessoa registra um suplemento com a quantidade por dose e quantas doses por dia.
2. O app soma **só o que veio de suplemento** (e de fortificado, no caso do folato), por nutriente, por dia. A comida
   não entra na soma, porque a estimativa da comida erra muito (proposta).
3. Se a soma passa do teto da idade (`aviso_comparacao: maior_que`), aparece o texto fixo 9.5 (`ia.md`): "A dose de
   [nutriente] que você registrou passa do limite seguro de uso diário. Antes de continuar assim, fale com o médico ou
   o nutricionista que acompanha você." Ações: "Entendi" e "Corrigir a dose".
4. **As metas não pausam** (`pausa_metas: nao`; `cenarios.md`, cenário 11, teste 5).
5. O aviso aparece uma vez por registro novo ou mudado (proposta), para não virar cobrança.

Exemplo (`cenarios.md`, cenário 11): vitamina D de 10.000 UI por dia = 250 µg, acima de 100 µg → aviso, sem dose
sugerida.

## Os limites fixos por cima

- Este protocolo **é** o limite 13 de `ciencia.md` (DEC-056). Nenhuma versão aprovada pode subir um teto acima dos
  números do limite (o verificador confere `ul_ferro_mg`, `ul_vitamina_d_ug`, `ul_zinco_mg` e `ul_zinco_mg_14_17`).
- Dose de suplemento é só do Modo profissional, com o protocolo de suplementos assinado (DEC-056); este protocolo não
  tem dose.

## De 14 a 17 anos

Este protocolo é de 18 anos ou mais. De 14 a 17, o aviso usa a tabela de 14 a 18 acima, pelas regras de
[adolescentes.md](adolescentes.md): sem dose, com o pediatra.

## Quando indica um profissional

Em todo aviso: o médico ou o nutricionista que acompanha a pessoa. Na gestação, o médico do pré-natal.

## O que muda no Modo profissional

Nada no aviso: o teto continua valendo, mesmo com uma dose do protocolo de suplementos. Um protocolo de suplementos
aprovado nunca indica dose acima do teto (DEC-051).

## Fontes

- NASEM 2019, Apêndice J, UL de vitaminas e de elementos [confirmado em 20/11/2026].
- NASEM 2011 (o UL não é meta) [confirmado].
- `ciencia.md`, limite 13 (DEC-056, DEC-068).

## Para o revisor

1. **18 anos:** usar o menor teto de cada par (proposta) ou seguir a NASEM (tabela de 14 a 18 aos 18)? Para o cálcio,
   a NASEM dá 3.000 mg aos 18, mais que os 2.500 mg do adulto.
2. **Cálcio de 51 anos em diante:** o UL não foi conferido nesta rodada **[não confirmado]**.
3. Para adultos, o limite 13 cita só ferro, vitamina D e zinco. O folato de adulto (1.000 µg) entra pelo pedido da
   frente; o cálcio (2.500 mg) e o magnésio (350 mg) são proposta. Entram no aviso com o mesmo texto 9.5? Se o CRN
   aceitar, o limite 13 ganha uma DEC nova.
4. Somar só suplemento e fortificado, sem a comida: o CRN concorda?
5. A B12 não tem UL [confirmado]: não há aviso de teto para ela.
