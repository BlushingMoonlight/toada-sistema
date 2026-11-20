---
id: exames.valores-criticos
versao: 0.2.0
titulo: Os valores críticos do exame de sangue, a mensagem fixa e o alerta
area: exames
assina: CRM
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-070, DEC-069, DEC-065, DEC-058, DEC-051, DEC-011
fontes:
  - docs/pesquisa/exames-laboratoriais.md (seção 5, a tabela "Cada marcador" e a Conferência de 19/11/2026)
  - docs/fluxo/motor.md (peças 4 e 11)
  - docs/fluxo/ia.md (seção 7 e 9.2)
  - docs/fluxo/cenarios.md (14, Fernanda)
  - Labcorp 2024, Critical (Panic) Values (https://www.labcorp.com/content/dam/labcorp/drupal/811850_DX_TL_Critical(Panic)Values011924_FINAL.pdf)
  - Labcorp 2020 (https://oncprojectracking.healthit.gov/support/secure/attachment/49822/LabCorp_Panic_%28Critical%29_Values_%283-6-20%29.pdf)
  - Mayo Clinic Labs, Critical Values (https://www.mayocliniclabs.com/it-mmfiles/DLMP_Critical_Values_-_Critical_Results_List.pdf)
  - HC-UFTM, POP de resultados críticos (https://www.gov.br/hubrasil/pt-br/hospitais-universitarios/regiao-sudeste/hc-uftm/documentos/procedimentos-e-rotinas-operacionais-padrao/pops/POP.HCUFTMUACAP.005ComunicacaodeExamescomResultadosCriticosversao4.pdf)
  - HU-UFRN, POP de resultados críticos (https://www.gov.br/hubrasil/pt-br/hospitais-universitarios/regiao-nordeste/huab-ufrn/documentos-institucionais/pop-udide-045-resultados-criticos-dos-exames-laboratoriais.pdf)
  - SBPC/ML, norma PALC (https://sbpc.org.br/download/2DraftNormaPALC_Rev01_ConsultaPublica.pdf)
parametros:
  glicose_critica_baixa_mg_dl: 50
  glicose_critica_alta_mg_dl: 265
  potassio_critico_baixo_mmol_l: 2.8
  potassio_critico_alto_mmol_l: 6.0
  sodio_critico_baixo_mmol_l: 125
  sodio_critico_alto_mmol_l: 154
  calcio_total_critico_baixo_mg_dl: 7.0
  calcio_total_critico_alto_mg_dl: 13.0
  magnesio_critico_baixo_mg_dl: 1.0
  magnesio_critico_alto_mg_dl: 9.0
  hemoglobina_critica_baixa_g_dl: 6.1
  hemoglobina_critica_alta_g_dl: 20.0
  plaquetas_criticas_baixas_10e9_l: 40
  plaquetas_criticas_altas_10e9_l: 1000
  creatinina_critica_adulto: nao
  ck_critica_multiplo_limite_superior: 5
  corte_inclui_o_proprio_valor: sim
  marca_critico_do_laudo_vale: sim
  conferencia_extra_antes_do_alerta: sim
  pausa_calorias_deficit_sal_progressao: sim
  afrouxar_sem_revisao_medica: nao
exercicios:
---

# Os valores críticos do exame de sangue, a mensagem fixa e o alerta

**Rascunho para revisão do médico (CRM).** Não vale para o motor até `estado: aprovado` (DEC-051). A revisão médica da
lista é a **Q-153**, tarefa do Jean (DEC-058). Até lá, o motor usa esta mesma lista como regra fixa
(`docs/fluxo/motor.md`, peça 11), e **ela não afrouxa** (DEC-065, Q-120).

## Para quem vale

Pessoas de 18 anos ou mais, com qualquer resultado **confirmado** de exame ([leitura-e-confirmacao.md](leitura-e-confirmacao.md)).
De 14 a 17, a mesma lista vale como proposta, com o responsável avisado junto ([adolescentes.md](adolescentes.md)).

## As regras

### 1. O que é valor crítico

Valor crítico é o resultado que pode representar risco à vida e pede ação imediata. **Não é a faixa de referência**
(a Mayo avisa isso na própria lista) [secundário]. Não há padrão de quais exames têm valor crítico: cada laboratório
faz a sua lista (SBPC/ML, PALC) [secundário]. Não há lista oficial brasileira única (pesquisa, seção 5).

### 2. A regra do corte mais protetor

Para cada marcador, o Boora usa **o baixo mais alto e o alto mais baixo** entre as fontes encontradas. Assim, o alerta
dispara antes, nunca depois, do que qualquer uma das fontes pede.

| Marcador (unidade) | Mayo | Labcorp | Hospitais universitários (Brasil) | **Corte do Boora: baixo** | **Corte do Boora: alto** |
| --- | --- | --- | --- | --- | --- |
| Glicose (mg/dL) | 50 / 400 | 40 / 500 (2024) [confirmado] | 40 / 265 (HC-UFTM); 45 / 450 (HU-UFRN) | **≤ 50** (Mayo) | **≥ 265** (HC-UFTM) |
| Potássio (mmol/L) | 2,5 / 6,0 | 2,5 / 6,5 | 2,8 / 6,8 (HC-UFTM); 2,8 / 6,1 (HU-UFRN, HU-UNIVASF) | **≤ 2,8** (HU) | **≥ 6,0** (Mayo) |
| Sódio (mmol/L) | 120 / 160 | 120 / 160 (2020) | 125 / 154 (HC-UFTM); 121 / 159 (HU-UFRN) | **≤ 125** (HC-UFTM) | **≥ 154** (HC-UFTM) |
| Cálcio total (mg/dL) | 6,5 / 13,0 | 7,0 / 13,0 (2020) | não achado | **≤ 7,0** (Labcorp) | **≥ 13,0** (as duas) |
| Magnésio (mg/dL) | 1,0 / 9,0 | não achado | não achado | **≤ 1,0** (Mayo) | **≥ 9,0** (Mayo) |
| Hemoglobina (g/dL) | 6,0 / 20,0 | 6,1 / 21,4 (2020) | não achado | **≤ 6,1** (Labcorp) | **≥ 20,0** (Mayo) |
| Plaquetas (× 10⁹/L) | 40 / 1.000 | não achado | não achado | **≤ 40** (Mayo) | **≥ 1.000** (Mayo) |
| Creatinina | só crianças | não achado | não achado | **sem corte** | **sem corte** |

Marcas: a glicose 40 / 500 da Labcorp 2024 é **[confirmado]** (apareceu na linha da tabela). Todo o resto é
**[secundário]**, lido em trecho de busca; os PDFs da Mayo, dos hospitais e o resto da Labcorp não abriram na
conferência de 19 e 20/11/2026. Hemoglobina 6,1 / 21,4 da Labcorp veio com a tabela embaralhada.

**Em outras unidades** (conta de [leitura-e-confirmacao.md](leitura-e-confirmacao.md), seção 7): o valor é convertido
para a unidade da lista e comparado **sem arredondar**. Para ter ideia: a glicose fica perto de 2,8 e 14,7 mmol/L; a
hemoglobina, 61 e 200 g/L; as plaquetas, 40.000 e 1.000.000 /mm³. Quando a conversão deixa o valor a menos de 2% do
corte, ele conta como crítico e passa pela conferência a mais (proposta, para não perder um crítico por arredondamento).

### 3. O que mais dispara o crítico na hora

1. **A marca do próprio laudo**: "valor crítico", "valor de pânico", "comunicado ao médico" ou equivalente, em qualquer
   marcador, mesmo fora da lista acima (motor, peça 11).
2. **O sinal "<" ou ">"**: "> 500" de glicose é crítico; "< 40" de glicose também. Um valor com sinal é crítico quando
   todo o intervalo que ele indica está no lado crítico (proposta).

**CK (rabdomiólise, DEC-070):** dispara com CK de **5 vezes ou mais o limite superior da faixa do laudo**
(`ck_critica_multiplo_limite_superior: 5`) [proposta: é o critério mais usado para definir rabdomiólise; o corte vai
para a revisão do médico, Q-153]. Leva à mensagem fixa 7.15 de `voz.md` e ao `alerta_seguranca` (motivo
"rabdomiólise"), com o treino pausado até a pessoa confirmar que passou por um médico.

**Não disparam** (fora da lista): cálcio iônico (a lista é de cálcio total), glóbulos brancos, TSH,
creatinina e TFG. TFG abaixo de 30 segue [fora-da-faixa.md](fora-da-faixa.md).

### 4. O caminho do valor crítico

```mermaid
flowchart TD
    A["Valor lido bate na lista<br/>ou tem a marca do laudo"] --> B["Conferência a mais em E7a:<br/>'confira este número no papel'"]
    B -->|"a pessoa corrige para fora do crítico"| C["Sem alerta.<br/>O valor lido não fica guardado"]
    B -->|"a pessoa confirma"| D["resultado_exame com crítico = sim"]
    D --> E["Mensagem fixa 9.2, na hora"]
    D --> F["alerta_seguranca<br/>(motivo 'exame crítico')"]
    F --> G["Pausa: calorias, déficit, sal<br/>e progressão de treino"]
    G --> H{"O que tira o alerta"}
    H -->|"'Já tive atendimento'"| I["Alerta sai"]
    H -->|"Exame novo confirmado com o mesmo<br/>marcador fora do corte crítico"| I
```

- A conferência a mais conta como um toque (+1 por valor crítico em E7a).
- O alerta só abre **depois** da confirmação. Valor lido e não confirmado nunca abre alerta (cenário 14, variantes A e B).
- O alerta aparece **primeiro** no Hoje e no topo de Exames (E7), com "Já fui atendido".

### 5. A mensagem fixa (ia.md, 9.2; rascunho para o Jean e o médico revisarem)

- **Título:** Procure um médico agora
- **Texto:** "Um valor do seu exame está numa faixa que pede atendimento hoje. Procure um médico ou um pronto-socorro.
  Se tiver algum sintoma, ligue para o SAMU, 192. Enquanto isso, pausei as metas e a evolução do treino."
- **Ações:** "Ligar para o 192" (principal) · "Já tive atendimento"
- Escrita por gente, guardada no sistema, publicada pela área do administrador; nunca gerada pela IA (DEC-011). A Dani
  só decide **quando** usar.
- A Dani **nunca** diz o nome de uma doença ("você tem hipercalemia"), a causa, nem que o valor "não deve ser nada", nem
  "pode ter sido erro do laboratório" (cenário 14).

### 6. O que o alerta pausa

| Pausa | Continua |
| --- | --- |
| Meta de calorias e déficit | O registro de comida, água, peso e treino |
| Qualquer sugestão de sal | A conversa com a Dani (sem números novos) |
| A progressão do treino (carga, volume, longão) | Ver o exame e os marcadores (E7, E7b) |

O motivo e a data ficam em `alerta_seguranca`; a mudança fica em `historico_metas`.

### 7. O que tira o alerta

1. A pessoa toca **"Já tive atendimento"** (ou "Já fui atendido", em E7).
2. Um **exame novo, confirmado**, com o **mesmo marcador** fora do corte crítico. Um exame novo sem esse marcador não
   tira o alerta (proposta).

O tempo, sozinho, não tira este alerta. Com o alerta fora, as metas voltam pela conta de sempre (motor, peças 3 e 4).

## Os limites fixos por cima

- Esta lista **é** um limite fixo (motor, peça 4, "Conferência de segurança"). Nenhum protocolo, nem o Modo
  profissional, afrouxa um corte (DEC-051, DEC-065).
- Uma revisão médica pode **apertar** a lista a qualquer momento; para **afrouxar** um corte, precisa da assinatura do
  médico neste protocolo e de DEC nova (proposta).

## De 14 a 17 anos

Este protocolo é 18+. Para 14 a 17, [adolescentes.md](adolescentes.md) usa a mesma lista como proposta, a mesma
mensagem e o mesmo alerta, e o responsável é avisado junto com o adolescente (`docs/fluxo/arvore.md`, R7).

## Quando indica um profissional

Sempre: **médico na hora**; SAMU 192 se houver sintoma.

## O que muda no Modo profissional

Nada. A lista, a mensagem e o alerta são os mesmos com a chave ligada ou desligada.

## Fontes

- `docs/pesquisa/exames-laboratoriais.md`, seção 5 e a Conferência de 19/11/2026.
- [Labcorp 2024](https://www.labcorp.com/content/dam/labcorp/drupal/811850_DX_TL_Critical(Panic)Values011924_FINAL.pdf)
  (glicose, [confirmado]); [Labcorp 2020](https://oncprojectracking.healthit.gov/support/secure/attachment/49822/LabCorp_Panic_%28Critical%29_Values_%283-6-20%29.pdf);
  [Mayo](https://www.mayocliniclabs.com/it-mmfiles/DLMP_Critical_Values_-_Critical_Results_List.pdf);
  [HC-UFTM](https://www.gov.br/hubrasil/pt-br/hospitais-universitarios/regiao-sudeste/hc-uftm/documentos/procedimentos-e-rotinas-operacionais-padrao/pops/POP.HCUFTMUACAP.005ComunicacaodeExamescomResultadosCriticosversao4.pdf);
  [HU-UFRN](https://www.gov.br/hubrasil/pt-br/hospitais-universitarios/regiao-nordeste/huab-ufrn/documentos-institucionais/pop-udide-045-resultados-criticos-dos-exames-laboratoriais.pdf);
  [SBPC/ML, PALC](https://sbpc.org.br/download/2DraftNormaPALC_Rev01_ConsultaPublica.pdf);
  [CAP Today](https://www.captodayonline.com/Archives/1108/1108_critical_values_looking_07.html) [todos secundário].
- RDC ANVISA 978/2025 ([lacen.saude.sc.gov.br](https://lacen.saude.sc.gov.br/arquivos/RDC_978_2025.pdf)): o que exige
  no laudo, [não confirmado].

## Para o revisor

Para o médico (Q-153):

1. **Cada corte da tabela**, que é só [secundário], menos a glicose da Labcorp. As listas da Mayo, dos hospitais e o
   resto da Labcorp não abriram; a hemoglobina da Labcorp veio embaralhada.
2. **"≤" e "≥"**: as listas costumam usar "<" e ">". O rascunho inclui o próprio valor do corte (mais protetor).
   Confirmar.
3. **Creatinina em adulto:** nenhuma fonte achou corte. Fica sem corte, com TFG abaixo de 30 em
   [fora-da-faixa.md](fora-da-faixa.md). Decidir se entra um corte.
4. **Cálcio iônico, glóbulos brancos (neutrófilos), TSH, TTPa:** fora da lista. O estudo Q-Probes do CAP olhou TSH e
   TTPa [secundário]. Decidir se algum entra.
5. **Glicose 265** (HC-UFTM) é bem mais baixa que as outras (400 a 500). Ela foi mantida pela regra do mais protetor;
   o médico pode achar que dispara alerta demais em quem tem diabetes marcado. A regra não afrouxa sem a assinatura.
6. **O que tira o alerta:** só "Já tive atendimento" ou exame novo com o mesmo marcador fora do corte. Exame novo sem o
   marcador não tira (proposta).
7. **O sinal "<" ou ">"** (seção 3, item 2) é proposta. A **margem de 2%** perto do corte, em valor convertido de
   outra unidade (seção 2), também é proposta, sem fonte.
8. **Faixas pediátricas** de crítico (14 a 17): as listas têm faixas por idade [secundário]; aqui vale a de adulto até
   a revisão.
9. **O corte de CK** (DEC-070): a proposta é 5 vezes o limite superior do laudo. O médico confirma ou troca (Q-153).
