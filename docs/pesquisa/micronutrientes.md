# Boora: micronutrientes (vitaminas e minerais)

Consultado em 19/11/2026.

## Conferência de 20/11/2026

Conferido direto na fonte primária: tabelas-resumo das DRIs (NASEM 2019, Apêndice J), IN 75/2020 e RDC 429/2020 (texto
compilado da ANVISA), TACO 4ª ed. (PDF do NEPA), POF 2017-2018 (livro do IBGE) e a API do Open Food Facts.
**28 marcas passaram a [confirmado]** (cerca de 45 números, porque várias marcas cobrem uma linha inteira da tabela).

**Correções:**

- Rótulo: **gordura trans é obrigatória** na tabela (RDC 429, art. 5º, VIII). Antes: "não confirmado se é obrigatória".
- Vitaminas e minerais no rótulo: **obrigatórios** quando há alegação ou quando o nutriente foi **adicionado** e passa
  de **5% do VDR** por porção; os naturalmente presentes são **voluntários**, também a partir de 5% do VDR (RDC 429,
  arts. 5º e 6º). Antes: regra e mínimo não confirmados.
- Lupa: o corte é **"maior ou igual"** (15 g, 6 g, 600 mg por 100 g; 7,5 g, 3 g, 300 mg por 100 ml), não "passa de"
  (IN 75, Anexo XV; RDC 429, art. 18).
- Folato: o UL é **800 µg de 14 a 18 anos** (1.000 µg só de 19 em diante). Antes: 1.000 para todos (NASEM, Apêndice J).
- Potássio na gestação: **2.600 mg de 14 a 18** (2.900 de 19 a 50). Magnésio na gestação: **400 mg de 14 a 18** (350 a
  360 de 19 a 50). Antes: só o número adulto (NASEM, Apêndice J).
- TACO: o Resumo (item 1) não citava a **vitamina E**, que a TACO também não traz (a lista oficial de vitaminas é retinol, niacina, B1, B2, B6 e C; TACO, p. 14).
- POF: entre adultos e idosos, a **tiamina** também passa de 50% de inadequação; meninas de 10 a 18 anos têm **20,3%**
  de inadequação de ferro em 2017-2018 (15,1% em 2008-2009); não há recorte só de 14 a 18 (IBGE, Tabela 16, p. 97-99).

**O que muda nas propostas (destaque):**

- **A regra fixa do UL (Q-148) precisa da tabela por idade.** De 14 a 18, os tetos são outros: zinco 34 mg, folato
  800 µg, cálcio 3.000 mg. Ferro (45 mg), vitamina D (100 µg) e magnésio de suplemento (350 mg) são iguais aos de
  adulto. A regra não pode usar um número só.
- **A lupa usa "maior ou igual".** O cálculo do app deve seguir o mesmo corte.
- **Open Food Facts medido:** dos 38.580 produtos com o país Brasil, 18.459 têm sódio (48%), 3.693 têm cálcio (10%) e
  2.368 têm ferro (6%). Isso reforça a proposta: o OFF serve para sódio, não para vitaminas e minerais.

**Continua sem confirmar:** TBCA (versão, número de alimentos e de nutrientes; não consultado); Guia Alimentar 2014
(bvsms.saude.gov.br recusou com 403 e o gov.br não entregou o PDF); notícia do IBGE e artigo da RSP 2021 (recusaram com
403; os números foram conferidos no livro da POF); EFSA, Ministério da Saúde (gestantes), estudos de esporte, exames e
foto (fora da prioridade desta rodada); ferritina e inflamação, remédios e B12 (conhecimento prévio); erro da foto por
micronutriente (não há estudo).

Aviso: o Boora não é nutricionista nem médico. Este documento junta o que se sabe sobre vitaminas e minerais para
servir de base a protocolos que um nutricionista (CRN) vai revisar e assinar. Nada aqui libera o app a passar dos
limites fixos de [ciencia.md](ciencia.md) ("Limites que o app nunca ultrapassa") nem das regras de 14 a 17 anos
(DEC-012). Esses limites ficam **por cima de tudo** o que vem abaixo. De 14 a 17, não há sugestão de sal.

**O que já foi decidido pelo Jean e vale aqui:** micronutrientes entram no Boora, ligados aos exames de sangue (a
pesquisa `exames-laboratoriais.md` está sendo feita em paralelo); o que a base cobre bem aparece como estimativa; o
detalhe completo fica no **Modo profissional** (chave geral que só o Jean liga, com protocolo assinado por CRN).

**Sobre as palavras.** "Dieta", "plano alimentar" e "cardápio" só aparecem no Modo profissional. Fora dele, o Boora
diz "ideias de refeição" e "metas do dia" ([regulacao.md](regulacao.md), seções 3 e 8).

**Como esta pesquisa foi feita.** Cerca de 30 buscas na web, com os resumos das fontes. A leitura direta das páginas
foi bloqueada pela rede desta sessão: anvisa.gov.br, gov.br, ods.od.nih.gov e sites de prefeituras não abriram, e a
API do Open Food Facts respondeu "temporariamente indisponível" (HTTP 503). Por isso, como em
[nutricao-profissional.md](nutricao-profissional.md), cada número tem uma marca (água, sódio no suor e sal no
treino ficam em [ciencia.md](ciencia.md); licenças e custo da foto, em [tecnico.md](tecnico.md)):

- **[confirmado]**: o número apareceu na fonte primária ou no resumo oficial dela;
- **[secundário]**: veio de fonte que cita a primária (revisão, universidade, imprensa, cópia da norma);
- **[não confirmado]**: conhecimento prévio, não reconferido nesta sessão. Conferir antes de pôr no app.

---

## Resumo

1. **Nenhuma base brasileira cobre tudo.** A TACO (4ª ed., 2011) tem minerais e algumas vitaminas, mas não traz
   vitamina D, vitamina E, B12 nem folato. A TBCA (USP) cobre mais, mas a licença pede autorização.
2. **O Open Food Facts quase não tem micronutrientes de produtos brasileiros**, porque o rótulo só é obrigado a trazer
   sódio. Vitaminas e minerais só aparecem quando o fabricante declara (alimento fortificado ou com alegação).
3. **O rótulo brasileiro (RDC 429/2020 e IN 75/2020)** traz energia, carboidratos, açúcares totais e adicionados,
   proteínas, gorduras totais, saturadas e trans, fibra e **sódio**. A lupa frontal avisa açúcar adicionado, gordura saturada
   e sódio altos.
4. **As referências de ingestão** mais usadas são as DRIs americanas (NASEM, antes IOM): RDA, AI e UL por idade e
   sexo. A EFSA tem números parecidos. O Brasil usa as DRIs na pesquisa (POF) e os VDR da IN 75 no rótulo.
5. **A foto erra a porção em 30 a 50%**, e esse erro passa inteiro para os micronutrientes. Além disso, o sal de
   adição e o óleo não aparecem na foto. Sódio por foto é o pior caso.
6. **O que a foto estima com algum sentido** são os **grupos de alimentos**: teve feijão, carne, leite, fruta, verdura?
   Isso é mais estável que miligramas.
7. **Para quem treina, os que mais importam** são ferro (mulheres, corredores, vegetarianos), cálcio e vitamina D
   (osso, REDs), B12 (vegetarianos e veganos), sódio e potássio (suor, pressão). Magnésio, zinco e folato vêm depois.
8. **No Brasil, a ingestão baixa é comum** para cálcio, magnésio e vitaminas A, D e E (mais de 50% abaixo da
   necessidade, POF 2017-2018). O sódio é o oposto: 53,5% passam do limite.
9. **A ingestão não explica o exame.** Ferritina depende de perda de sangue, inflamação e absorção; a vitamina D
   depende mais do sol que da comida. A estimativa ajuda a conversa, não o diagnóstico.
10. **Mostrar miligramas fora do Modo profissional é falsa precisão** e pode alimentar controle excessivo. Fora dele, o
    Boora mostra "dias com fonte de ferro", "porções de frutas e verduras" e os grupos do Guia Alimentar (2014).
11. **De 14 a 17:** só grupos, sem número, sem meta de mg, sem sal, sem suplemento; tudo com indicação ao pediatra.
12. **Proposta central:** grupos de alimentos para todos; números com faixa só no Modo profissional; exame alterado
    sempre leva ao médico ou nutricionista, nunca a uma conta do app.

## 1. O que as bases de alimentos cobrem

### Fato

- **TACO (NEPA/UNICAMP), 4ª edição revisada e ampliada, 2011, 161 páginas** [confirmado]. São **597 alimentos** [confirmado, p. 7].
  A Tabela 1 traz, por 100 g de parte comestível, a composição centesimal, minerais, vitaminas e colesterol
  [confirmado]. Permite reprodução com citação [confirmado]
  ([tecnico.md](tecnico.md), seção 5). ([USP, aula sobre tabelas](https://edisciplinas.usp.br/pluginfile.php/4908070/mod_folder/content/0/Aula%2002%20-%20%20Tabelas%20de%20Composi%C3%A7%C3%A3o%20de%20Alimentos.pdf); [Allyne Morrone, UMC](https://www.umc.br/_img/_diversos/pesquisa/pibic_pvic/XX_congresso/artigos/Allyne_Oliveira_Morrone.pdf))
- **Quais micronutrientes a TACO traz:** cálcio, magnésio, manganês, fósforo, ferro, sódio, potássio, cobre, zinco,
  retinol (e equivalentes de vitamina A), tiamina, riboflavina, piridoxina, niacina e vitamina C. **Não traz**
  vitamina D, vitamina E, B12 nem folato [confirmado, p. 14: "minerais: cálcio, ferro, magnésio, manganês, fósforo,
  sódio, potássio, cobre e zinco"; "vitaminas: retinol, niacina, B1, B2, B6 e vitamina C total"]. ([TACO 4ª ed., NEPA](https://nepa.unicamp.br/wp-content/uploads/sites/27/2023/10/taco_4_edicao_ampliada_e_revisada.pdf))
- Um estudo com dez tabelas e cinco programas, a TACO entre eles, achou que várias não estimam bem a vitamina A total
  (falta a conversão de carotenoides) [secundário]. ([Redalyc](https://www.redalyc.org/pdf/3959/395940116002.pdf))
- **TBCA (USP, FoRC e rede Brasilfoods):** versão 7.2 (2023) [secundário]. A versão 7 tinha cerca de **3.500
  alimentos**; uma reportagem de 2023 fala em **5.700**, sendo 4 mil preparações [secundário]. Material de aula da USP
  cita **34 componentes**, com **10 minerais e 10 vitaminas** [secundário; não diz de qual versão]. ([Agência FAPESP](https://agencia.fapesp.br/59305); [Jornal da USP](https://jornal.usp.br/?p=268561); [USP, bancos de dados](https://edisciplinas.usp.br/pluginfile.php/7829160/mod_resource/content/4/Bancos%20de%20Dados%20de%20Composi%C3%A7%C3%A3o%20de%20Alimentos.pdf))
- A TBCA calcula preparações (feijoada, PF, marmita) a partir dos ingredientes, e por isso inclui vitamina D, B12 e
  folato em parte dos itens, às vezes emprestados de tabelas de fora [não confirmado].
- **Open Food Facts (OFF):** base colaborativa, feita a partir de fotos de rótulos enviadas por voluntários. Um artigo
  de 2025 lembra que bases colaborativas **não garantem completude nem exatidão** [secundário]. Páginas de produtos
  brasileiros mostram avisos de dados faltando [secundário]. ([Frontiers in Nutrition 2025](https://www.frontiersin.org/articles/10.3389/fnut.2025.1568089/full))
- **Produtos brasileiros no OFF:** **38.580** com o país Brasil; destes, **18.459** com sódio, **3.693** com cálcio e
  **2.368** com ferro [confirmado, contagem pela API em 20/11/2026; o número muda todo dia]. ([API do OFF](https://world.openfoodfacts.org/cgi/search.pl?action=process&tagtype_0=countries&tag_contains_0=contains&tag_0=brazil&json=1&page_size=1)) Para comparação, a base NUPPRE/FoodSwitch Brasil 2020, feita por censo em supermercados, tem **7.828**
  alimentos embalados [secundário] (mesma fonte).
- No OFF, os campos de vitaminas e minerais existem, mas só são preenchidos quando o rótulo traz o número. Como o
  rótulo brasileiro não é obrigado a trazer vitaminas e minerais (seção 2), quase todos ficam vazios. A
  contagem acima confirma: cálcio em 10% e ferro em 6% dos produtos brasileiros, contra 48% com sódio.

### Opinião

- Um **zero na base não quer dizer zero no alimento.** Um campo vazio somado como zero faz a pessoa parecer "em falta"
  de vitamina D ou B12 sem estar. É o erro mais perigoso de um painel de micronutrientes.
- Para comida caseira, a TACO cobre bem **ferro, cálcio, magnésio, zinco, potássio e sódio do próprio alimento**. Não
  cobre B12, vitamina D e folato. A TBCA preencheria essas lacunas, se a USP autorizar.
- Para industrializados, o OFF serve para **sódio** (obrigatório no rótulo) e para fortificados. Não serve para
  vitaminas e minerais em geral.

### O que isso muda no Boora

- Cada nutriente de cada alimento guarda a **origem** e se o valor é **medido, emprestado ou ausente**. Ausente nunca
  vira zero. O dia com muitos ausentes não mostra total daquele nutriente.
- Fora do Modo profissional, só nutrientes com boa cobertura entram em qualquer estimativa (ferro, cálcio, sódio,
  potássio, fibra). B12, vitamina D e folato ficam fora até a TBCA ser autorizada (ver Questões abertas).

## 2. O que o rótulo brasileiro traz

### Fato

- **A tabela nutricional obrigatória** traz: valor energético, carboidratos, açúcares totais, açúcares adicionados,
  proteínas, gorduras totais, gorduras saturadas, fibra alimentar, **sódio** e **gorduras trans** [confirmado, RDC 429, art. 5º]. ([RDC 429, texto compilado](https://anvisalegis.datalegis.net/action/ActionDatalegis.php?acao=abrirTextoAto&tipo=RDC&numeroAto=00000429&seqAto=000&valorAno=2020&orgao=RDC/DC/ANVISA/MS&codTipo=&desItem=&desItemFim=&cod_menu=1696&cod_modulo=134&pesquisa=true)) ([ANVISA, webinar da tabela](https://www.gov.br/anvisa/pt-br/assuntos/educacaoepesquisa/webinar/alimentos/arquivos/apresentacao-we-48-21-a-tabela-de-informacoes-nutricionais.pdf); [Ebook UNIFAL](https://www.unifal-mg.edu.br/bibliotecas/wp-content/uploads/sites/125/2023/02/Ebook-Nova-Rotulagem-Nutricional-de-Alimentos.pdf))
- **Vitaminas e minerais:** declarar é voluntário quando estão naturalmente no alimento, a partir de **5% do VDR** por
  porção (art. 6º). É **obrigatório** quando o produto tem **alegação** ("fonte de", "alto conteúdo de") ou quando o
  nutriente foi **adicionado** e chega a 5% do VDR por porção (art. 5º, XI e XII) [confirmado, RDC 429]. Farinhas de
  trigo e milho com ferro e ácido fólico seguem a RDC 604/2022 (art. 5º, § 7º) [confirmado].
- **VDR da IN 75 (Anexo II)**, um número só para "alimentos em geral": energia 2.000 kcal, carboidratos 300 g,
  açúcares adicionados 50 g, proteínas 50 g, gorduras totais 65 g, saturadas 20 g; **cálcio 1.000 mg**, **ferro 14 mg**,
  **sódio 2.000 mg** e **vitamina D 15 µg** [confirmado, IN 75, Anexo II]. ([IN 75, texto compilado](https://anvisalegis.datalegis.net/action/ActionDatalegis.php?acao=abrirTextoAto&tipo=INM&numeroAto=00000075&seqAto=000&valorAno=2020&orgao=DC/ANVISA/MS&codTipo=&desItem=&desItemFim=&cod_menu=1696&cod_modulo=134&pesquisa=true); [cópia da IN 75 na USP](https://cursosextensao.usp.br/pluginfile.php/1024159/mod_resource/content/2/INSTRU%C3%87%C3%83O%20NORMATIVA-IN%20N%C2%BA%2075%2C%20DE%208%20DE%20OUTUBRO%20DE%202020%20-%20DOU%20-%20Imprensa%20Nacional.pdf))
- **Rotulagem frontal (a lupa, Anexo XV da IN 75):** aparece quando o produto tem **15 g ou mais de açúcares
  adicionados, 6 g ou mais de gorduras saturadas ou 600 mg ou mais de sódio por 100 g**; em líquidos, **7,5 g, 3 g e
  300 mg por 100 ml** ("maior ou igual"). Cada nutriente é avaliado sozinho [confirmado, IN 75, Anexo XV, e RDC 429,
  art. 18]. ([Idec](https://idec.org.br/idec-na-imprensa/vai-mudar-tudo-nos-rotulos-dos-alimentos); [Prefeitura de SP](https://www.prefeitura.sp.gov.br/cidade/secretarias/upload/saude/rotulagem_nutricional_17_10_22.pdf))
- **Em 2025, a ANVISA abriu revisão** para juntar RDC 429 e IN 75 e rever regras de nutrientes [secundário]. Status
  em novembro de 2026: não confirmado. ([ANVISA, minuta 2025](https://www.gov.br/anvisa/pt-br/assuntos/noticias-anvisa/2025/MinutadeCPdarevisodoregulamentoderotulagemnutricionaldealimentos.pdf))

### Opinião

- O rótulo é a fonte mais confiável de **sódio** de um industrializado (o fabricante declara por lei). É também a única
  boa fonte de micronutrientes de **fortificados** (cereal, leite vegetal com B12 e cálcio).
- O VDR é um número de **rótulo**, igual para todos. Não serve como meta pessoal (uma mulher de 25 anos precisa de 18
  mg de ferro pela DRI, não de 14).

### O que isso muda no Boora

- No código de barras (jornada 3), guardar **sódio sempre** e vitaminas e minerais **só se o rótulo declarar**. Na
  leitura da tabela por foto, a IA lê também as linhas de vitaminas e minerais quando existirem.
- A Dani pode explicar a lupa em linguagem simples ("este tem muito sódio para o tamanho"), sem julgar o alimento.
  De 14 a 17, a mesma explicação, sem número.
- O %VD do rótulo nunca vira meta pessoal. Metas por idade e sexo só no Modo profissional.

## 3. As referências de ingestão

### Fato

- **DRIs (NASEM, antes IOM):** RDA (cobre 97 a 98% das pessoas saudáveis), AI (quando não há dado para RDA), UL
  (teto de segurança, **não é meta**) e EAR (média, usada para medir inadequação em pesquisa) [confirmado no relatório
  de 2011, que diz que o UL não é meta]. Desde 2019, existe a CDRR (redução de risco de doença crônica), criada para o
  sódio [confirmado, no resumo]. ([NASEM, cálcio e vitamina D 2011](https://www.nationalacademies.org/read/13050/chapter/24); [NASEM, sódio e potássio 2019](https://www.nationalacademies.org/news/2019/03/sodium-and-potassium-dietary-reference-intake-values-updated-in-new-report))
- **Números principais** (adultos de 19 a 50 anos, e 14 a 18 entre parênteses):

| Nutriente | Homem | Mulher | 14 a 18 (menino / menina) | Gestação | Teto (UL) | Marca |
| --- | --- | --- | --- | --- | --- | --- |
| Ferro (mg) | 8 | 18 | 11 / 15 | 27 | 45 | [confirmado] |
| Cálcio (mg) | 1.000 | 1.000 | 1.300 | igual à idade | 2.500 (adulto), 3.000 (14 a 18) | [confirmado] |
| Vitamina D (µg) | 15 (600 UI) | 15 | 15 | 15 | 100 (4.000 UI) | [confirmado] |

  Fonte da tabela: [NASEM 2019, Apêndice J, tabelas-resumo das DRIs](https://nap.nationalacademies.org/read/25353/chapter/28) (RDA e AI de vitaminas e de elementos,
  UL de vitaminas e de elementos, CDRR). O UL de magnésio vale só para suplemento e remédio; o de folato, só para
  ácido fólico de suplemento ou fortificado. Na tabela da NASEM, sódio e potássio de 14 a 18 também são AI; a CDRR de
  sódio de 14 a 18 é 2.300 mg, extrapolada da de adulto.
| B12 (µg) | 2,4 | 2,4 | 2,4 | 2,6 | não há | [confirmado] |
| Folato (µg DFE) | 400 | 400 | 400 | 600 | 1.000 (800 de 14 a 18; só ácido fólico e fortificado) | [confirmado; UL de 14 a 18 corrigido] |
| Magnésio (mg) | 400 a 420 | 310 a 320 | 410 / 360 | 350 a 360 (400 de 14 a 18) | 350 (só suplemento) | [confirmado] |
| Zinco (mg) | 11 | 8 | 11 / 9 | 11 a 12 | 40 (34 de 14 a 18) | [confirmado] |
| Sódio (mg) | AI 1.500; CDRR 2.300 | igual | igual | igual | não há UL | [confirmado] |
| Potássio (mg) | AI 3.400 | AI 2.600 | 3.000 / 2.300 | 2.900 (2.600 de 14 a 18) | não há UL | [confirmado] |

- O ferro das meninas sobe de 8 (9 a 13 anos) para **15 mg aos 14 anos** [confirmado, Apêndice J] por causa da
  menstruação [secundário, citando o relatório NASEM 2001]. ([NASEM 2001, cap. 9](https://www.nationalacademies.org/read/10026/chapter/11); [IFIC](https://ific.org/?p=17550))
- **Vegetarianos:** a necessidade de ferro é **1,8 vez** maior, porque o ferro das plantas é menos absorvido: cerca
  de 10% na alimentação vegetariana contra 18% na mista; perto de 5% no vegetarianismo muito estrito [confirmado,
  NASEM 2001, cap. 9]. ([NASEM 2001, ferro](https://nap.nationalacademies.org/read/10026/chapter/11)) ([NIH ODS, ferro](https://ods.od.nih.gov/factsheet/Iron-HealthProfessional/))
- A vitamina D de 600 UI corresponde a manter a **25-OH vitamina D em pelo menos 20 ng/mL (50 nmol/L)**, supondo pouco
  sol [confirmado]. 1 µg = 40 UI [confirmado]. ([Ross e col., JCEM 2011](https://pmc.ncbi.nlm.nih.gov/articles/PMC3046611))
- **EFSA:** ferro, **16 mg/dia** para mulheres antes da menopausa (PRI) [confirmado, no resumo]; cálcio, **950 mg** a
  partir de 25 anos [secundário]; vitamina D, AI de **15 µg** [confirmado]; teto de vitamina D, 100 µg [secundário];
  sódio, **2,0 g/dia** como ingestão "segura e adequada", também na gestação [confirmado]. Em 2024, a EFSA definiu um
  "nível seguro" de ferro de 40 mg/dia para adultos [secundário]. ([EFSA, ferro 2015](https://www.efsa.europa.eu/en/efsajournal/pub/4254); [EFSA, vitamina D 2016](https://efsa.europa.eu/en/efsajournal/pub/4547); [EFSA, sódio 2019](https://pmc.ncbi.nlm.nih.gov/articles/PMC7009309/table/efs25778-tbl-0002))
- **O Brasil:** a POF 2017-2018 mediu a inadequação com a EAR das DRIs [secundário]; o rótulo usa o VDR da IN 75
  (seção 2); o Ministério da Saúde manda dar **40 mg de ferro e 400 µg de ácido fólico** por dia às gestantes no SUS
  [secundário] e, desde 2024, **1.000 mg de cálcio** a partir da 12ª semana [secundário; número da portaria não
  confirmado]. ([Fiocruz, Programa Nacional de Suplementação de Ferro](https://portaldeboaspraticas.iff.fiocruz.br/biblioteca/programa-nacional-de-suplementacao-de-ferro-manual-de-condutas-gerais/); [Fiocruz, nota técnica 2024](https://portaldeboaspraticas.iff.fiocruz.br/wp-content/uploads/2025/02/nota-tecnica-conjunta-no-251-2024-coemm-cgesmu-dgci-saps-ms-e-cgan-deppros-saps-ms.pdf))
- **Atletas:** não existe DRI própria para quem treina. O posicionamento conjunto ACSM, Academy e Dietitians of Canada
  (2016) recomenda avaliação individual por nutricionista [confirmado, no resumo]. O COI (2018) diz que suplemento
  para corrigir falta só depois de avaliação completa [confirmado, no resumo]. ([ACSM 2016](https://pubmed.ncbi.nlm.nih.gov/26917108/); [COI 2018](https://pubmed.ncbi.nlm.nih.gov/29540367/))

### Opinião

- As DRIs são a melhor base para o Boora: separam idade, sexo e gestação, e o Brasil já as usa na pesquisa. A EFSA
  serve para conferir.
- A RDA é feita para grupos. Ficar abaixo dela num dia não é "falta". Ficar abaixo da **EAR** por semanas, com base
  completa, é um sinal para olhar.

### O que isso muda no Boora

- A tabela de referências (DRIs por idade, sexo, gestação e vegetariano) fica num lugar só, com fonte e data, e entra
  no protocolo que o CRN assina. Fora do Modo profissional, ela não aparece como número.
- O UL vira **regra fixa de segurança**: se a pessoa registra suplemento com vitamina D, ferro ou zinco acima do UL,
  a Dani avisa e indica o profissional (nunca diz "pode tomar").

## 4. O que a foto do prato consegue estimar

### Fato

- **Só com a foto, o erro nas calorias fica em 30 a 50%** ([tecnico.md](tecnico.md), seção 6). Em 52 fotos
  padronizadas, GPT-4o e Claude erraram **cerca de 36% no peso** e **35,8% nas calorias** (MAPE), e todos
  **subestimaram mais quanto maior a porção** [confirmado, no resumo]. ([Fridolfsson e col., Curr Dev Nutr 2025](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12513282/))
- **Gordura escondida:** apps de foto subestimaram a gordura em cerca de 30 g; óleo, manteiga e molho não aparecem
  ([concorrentes.md](concorrentes.md)).
- **Revisão sistemática de métodos por imagem com IA:** a maioria foi validada só para energia e macronutrientes;
  **poucos estimam micronutrientes**, como sódio [secundário]. ([Systematic review, PMC10836267](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10836267/))
- **NutriMLLM (pré-print de 2026):** modelos gerais de imagem e texto foram **piores em vitaminas e minerais** que em
  macronutrientes; os autores concluem que ainda **não são confiáveis** para avaliar micronutrientes sem adaptação
  [secundário; pré-print, sem revisão por pares]. ([arXiv 2606.08948](https://arxiv.org/pdf/2606.08948))
- **Sal de adição:** na POF 2008-2009, **74,4% do sódio disponível em casa** vinha de sal e temperos à base de sal
  [secundário]. Na POF 2017-2018, **13,5%** disseram pôr sal na comida já pronta, à mesa [secundário]. ([Sarno e col., RSP 2013](https://scielosp.org/pdf/rsp/2013.v47n3/571-578/en); [PMC10260875](https://pmc.ncbi.nlm.nih.gov/articles/PMC10260875))
- No próprio inquérito da POF, o recordatório de 24 h teve correlação de **0,30 com o sódio da urina**
  ([nutricao-profissional.md](nutricao-profissional.md), seção 2). Ou seja: mesmo o método de referência erra muito
  no sódio.

### Como o erro passa para os micronutrientes (opinião, com base nos fatos acima)

- O caminho é: **foto → itens e porções (IA) → gramas → base de alimentos → nutrientes** ([motor.md](../fluxo/motor.md),
  DEC-029). Errou a porção em 40%, errou o ferro em 40%. Errou o item (lentilha por feijão, couve por alface), o
  erro do micronutriente pode passar de 100%, porque eles variam muito entre alimentos parecidos.
- Somar o dia não cancela o erro, porque a foto **subestima sempre** (o erro tem direção).

| Nutriente | Dá para estimar pela foto? | Por quê |
| --- | --- | --- |
| Ferro | Mais ou menos, como **grupo** | Feijão, carne e folhas escuras se veem; a porção e a absorção (vitamina C, café, cálcio junto) não |
| Cálcio | Mais ou menos, como **grupo** | Leite, queijo e iogurte se veem; queijo derretido e leite no café se escondem |
| Potássio | Mais ou menos, como **grupo** | Vem de frutas, verduras, feijão e batata, que aparecem na foto |
| Fibra | Mais ou menos, como **grupo** | Segue frutas, verduras, feijão e integrais |
| Folato | Fraco | Folhas e feijão aparecem, mas a farinha fortificada não; a TACO não tem o dado |
| Magnésio, zinco | Fraco | Bem distribuídos e dependem da porção; a TACO tem, mas o erro de porção domina |
| Vitamina D | Não | Poucos alimentos têm; depende do sol; a TACO não tem o dado |
| B12 | Não, salvo "comeu alimento de origem animal?" | Fortificados não se distinguem na foto; a TACO não tem |
| Sódio | **Não** | O sal de adição e o tempero pronto não aparecem; é a maior parte do sódio de casa |

### O que isso muda no Boora

- **Foto não gera número de micronutriente para a pessoa.** Gera só **grupos** ("teve fonte de ferro", "teve
  fruta"). A conferência dos itens (jornada 2) serve para corrigir o grupo, não para pedir gramas.
- **Sódio do dia** (`sodio_dia`, [dados.md](../fluxo/dados.md)) só tem sentido com o que veio do **código de
  barras** ou do rótulo. Da comida feita em casa, o app avisa que "o sal que você pôs não entra na conta". Sem nova
  pergunta de sal de adição (ver Questões abertas).
- O teste das 50 fotos ([tecnico.md](tecnico.md), seção 6) passa a medir também **acerto de grupo** (feijão, carne,
  leite, fruta, verdura), além de itens e calorias.

## 5. Os micronutrientes que mais importam para quem treina

### Fato

- **Ferro:** a falta de ferro (ferritina abaixo de 30 µg/L) atinge cerca de **15 a 35% das atletas** e **3 a 11% dos
  atletas** homens de resistência [secundário]. Sem anemia, a falta de ferro chegaria a 60% das mulheres em alguns
  grupos, mais em adolescentes e esportes de resistência ou estéticos [secundário]. O exercício sobe a **hepcidina**
  por algumas horas, o que reduz a absorção de ferro [secundário]. Não há um corte único de ferritina: as fontes usam
  de 20 a 40 µg/L [secundário]. ([Sim e col. 2019](https://acuresearchbank.acu.edu.au/download/6da8df5cf1062e16d95c18701d5812bbf4af2bc1fe551a89ba489e016d34e1d7/591843/AM_Sim_2019_Iron_considerations_for_the_athlete_a.pdf); [Iron status in athletic females, 2021](https://pubmed.ncbi.nlm.nih.gov/33583330/))
- **Cálcio e vitamina D:** ligados à saúde do osso e à fratura por estresse. No consenso de REDs do COI, a baixa
  disponibilidade de energia afeta o osso e o ciclo menstrual ([nutricao-profissional.md](nutricao-profissional.md),
  seção 10). O peso de cálcio e vitamina D **isolados** na prevenção de fratura em atletas: não confirmado nesta
  sessão. ([COI REDs 2018](https://bjsm.bmj.com/content/52/11/687.abstract))
- **B12:** a alimentação vegetariana estrita não tem fonte natural de B12; vem de fortificados ou suplemento
  [secundário]. A falta é maior em veganos que em vegetarianos e em quem segue desde o nascimento (revisão de 18
  estudos) [confirmado, no resumo]. As faixas de falta variam muito (5 a 52% em veganos) porque os cortes mudam
  [secundário]. A revisão recomenda suplemento regular [confirmado, no resumo]. ([Pawlak e col. 2013](https://pubmed.ncbi.nlm.nih.gov/23356638/); [metanálise 2024, veganos](https://pubmed.ncbi.nlm.nih.gov/39373282/))
- **Sódio e potássio:** sódio no suor, sal no treino e limites estão em [ciencia.md](ciencia.md), seção 7. Para a
  pressão, a CDRR de sódio foi criada porque reduzir sódio reduz pressão e risco cardiovascular [confirmado, no
  resumo]. A NASEM não fixou CDRR de potássio por falta de evidência, o que não quer dizer falta de efeito
  [confirmado, no resumo].
- **Magnésio e zinco:** saem no suor e na urina no exercício intenso, mas não está provado que isso piore o estado
  nutricional [secundário, revisão de 2000]. Uma revisão sistemática de 2019 achou **pouca evidência** de que
  suplementar minerais melhore o desempenho, com possível exceção de ferro (em situações específicas) e magnésio
  [confirmado, no resumo]. ([Heffernan e col. 2019](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC6471179/); [Lukaski 2000](https://pubmed.ncbi.nlm.nih.gov/10919964/))
- **Folato:** importa sobretudo antes e no começo da gestação (tubo neural); o Ministério da Saúde indica ácido fólico
  pelo menos 30 dias antes da concepção planejada até a 12ª semana [secundário] (Fiocruz, acima).

### Opinião

- A ordem de importância para o público do Boora: **ferro** (mulheres que menstruam, corredoras, vegetarianas),
  **cálcio** (quem come pouco leite e derivados; adolescentes), **B12** (veganos e vegetarianos), **sódio** (excesso,
  não falta, para a maioria), **vitamina D** (mais sol e exame que comida). Magnésio, zinco e folato não pedem
  acompanhamento fora do Modo profissional.
- Falta de ferro e baixa energia andam juntas em mulheres que treinam muito. O app já tem o sinal de baixa energia
  proposto ([nutricao-profissional.md](nutricao-profissional.md), seção 10). Cansaço com poucos dias de fonte de
  ferro reforça esse sinal, sem diagnosticar nada.

### O que isso muda no Boora

- Para vegetarianos e veganos (`escolhas_alimentares`), um **texto fixo**, uma vez, revisado pelo CRN: B12 vem de
  fortificado ou suplemento; vale conversar com médico ou nutricionista. Sem dose fora do Modo profissional.
- Para mulheres que correm ou treinam muito, a Dani pode falar de fontes de ferro e de vitamina C junto, como **ideias
  de refeição**, sem número de mg.
- Magnésio e zinco: a Dani responde se perguntarem, sem acompanhar.

## 6. Onde a ingestão baixa é comum no Brasil

### Fato

- **POF 2017-2018 (IBGE):** recordatório de 24 h em dois dias não seguidos, **46.164 moradores** de 10 anos ou mais [confirmado,
  IBGE, p. 8]; 44.744 na análise, sem gestantes e lactantes [secundário]. ([IBGE, Análise do consumo alimentar
  pessoal, POF 2017-2018](https://biblioteca.ibge.gov.br/visualizacao/livros/liv101742.pdf)) ([RSP 2021, evolução da ingestão](https://scielosp.org/pdf/rsp/2021.v55suppl1/5s/pt))
- As maiores inadequações (**mais de 50%**), em 2008-2009 e 2017-2018: **cálcio, magnésio, vitaminas A, D e E,
  piridoxina**; entre adultos e idosos, também **tiamina** (e riboflavina em 2017-2018); só entre adolescentes,
  **fósforo** [confirmado, IBGE, p. 100-101]. Norte e Nordeste têm mais inadequação
  [secundário]. Entre as mulheres, aumentou a inadequação de vitamina A, riboflavina, **B12, magnésio e zinco**
  [secundário] (mesma fonte).
- Em adolescentes, a ingestão abaixo da necessidade de **cálcio, vitamina D e vitamina E passou de 85%** nos dois
  inquéritos, em meninos e meninas [confirmado, IBGE, p. 100 e p. 107]. ([Tribuna PR, citando o IBGE](https://www.tribunapr.com.br/noticias/brasil/ibge-brasileiro-abusa-do-sal-e-consome-pouco-calcio/))
- **Sódio:** **53,5%** da população passou do limite (o UL usado pelo IBGE: 2.300 mg; 2.200 de 10 a 13 anos); **74,2%**
  dos homens adultos e **25,8%** das mulheres idosas [confirmado, IBGE, p. 100, e Quadro 8, p. 31]. ([Agência IBGE, 21/08/2020](https://agenciadenoticias.ibge.gov.br/agencia-noticias/28647-consumo-de-gorduras-saturadas-cai-em-dez-anos-mas-ingestao-de-acucar-e-sal-ainda-e-alta.html))
- Ferro, zinco, B12 e folato **não estão** entre as maiores inadequações da população geral [confirmado, IBGE,
  Tabela 16]. Ferro nas meninas de **10 a 18 anos: 20,3%** de inadequação em 2017-2018 (15,1% em 2008-2009); o IBGE
  não separa 14 a 18 [confirmado, Tabela 16]. Há sinais de desigualdade contra as meninas dentro de casa
  para a maioria dos nutrientes [secundário].
- **Vitamina D no sangue (não ingestão):** no ERICA (adolescentes em escolas), **21%** tinham 25-OH vitamina D abaixo
  de 20 ng/mL e 42% entre 21 e 29 [secundário]. Num banco de laboratório privado, de 11 a 18 anos, **20,1% das
  meninas** e **16,8% dos meninos** estavam abaixo de 20 ng/mL, mais no Sul [secundário]. ([ERICA, BVS](https://pesquisa.bvsalud.org/bvsms/resource/pt/biblio-1564754); [J Pediatr 2024](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC11331242/))

### Opinião

- A inadequação "de pesquisa" de vitamina D (mais de 85%) é muito maior que a falta medida no sangue (cerca de 20%).
  Isso mostra, de novo, que a vitamina D da comida diz pouco: o sol manda.
- O problema mais comum e mais certo no Brasil é **pouco cálcio e muito sódio**. São também os dois que o Boora
  consegue tratar por grupos (leite e derivados; industrializados com lupa).

### O que isso muda no Boora

- As ideias de refeição da Dani priorizam o que falta no Brasil: **fontes de cálcio** e **feijão, frutas e verduras**.
- O alerta de sódio olha os **industrializados registrados** (lupa e rótulo), que é onde o app tem dado.

## 7. A ligação com os exames de sangue

### Fato

- **Ferro ingerido e ferritina:** a ligação é **fraca e inconsistente**. Um estudo australiano (299 mulheres jovens)
  achou ligação, mais forte com o ferro de origem animal; um estudo dinamarquês achou que a comida prevê mal a
  ferritina (doar sangue e menopausa pesam mais); um francês achou ligação positiva com carne e negativa com laticínio
  e cálcio; um japonês (1.019 mulheres jovens) **não achou** ligação [secundário, resumos dos artigos]. ([Cambridge, mulheres japonesas](https://www.cambridge.org/core/journals/public-health-nutrition/article/iron-intake-does-not-significantly-correlate-with-iron-deficiency-among-young-japanese-women-a-crosssectional-study/EF5AF6991C08962D3A1D42C231EE41FC); [Nutrients 2018](https://doaj.org/article/a14272d790cd4c67b8196c419a1e54ad))
- A ferritina sobe com **inflamação** e após treino forte, o que pode esconder a falta de ferro [não confirmado;
  conhecimento prévio].
- **Vitamina D:** a ingestão explica pouco da 25-OH vitamina D; num estudo, o total ingerido explicou **9%** da
  variação e o modelo inteiro, 29% [secundário]. Uma revisão diz que os marcadores indiretos não substituem o exame
  [secundário]. O sol é o principal fator e é difícil de medir [secundário]. ([PMC10282386](https://pmc.ncbi.nlm.nih.gov/articles/PMC10282386); [eScholarship](https://www.escholarship.org/uc/item/1qw8d7zz))
- **B12:** a falta se confirma com exames além da B12 do sangue (ácido metilmalônico, holotranscobalamina), usados
  na revisão de Pawlak [confirmado, no resumo]. Pode surgir cerca de **2 anos** depois de começar uma alimentação
  vegetal [secundário].
- O detalhe dos exames (faixas, quem pede, como guardar) fica em `exames-laboratoriais.md`, em paralelo.

### Opinião

- O que a ingestão estimada **explica**: se faltam fontes no dia a dia (por exemplo, quase nunca feijão, carne ou folhas
  escuras), isso ajuda a pessoa a entender um exame baixo **e a conversar com o médico**.
- O que **não explica**: perda de sangue (menstruação forte, doação), absorção, inflamação, sol, remédios (por exemplo,
  metformina e omeprazol baixam B12 [não confirmado]). Um exame baixo com ingestão "boa" é motivo a mais para o médico.
- O app nunca diz que o exame está baixo "por causa da comida".

### O que isso muda no Boora

- Quando a pessoa informa um exame fora da faixa do laboratório, a Dani mostra, lado a lado, os **grupos** das últimas
  4 semanas (por exemplo, "dias com fonte de ferro: 9 de 28"), diz que a comida explica só uma parte e **indica médico
  ou nutricionista**. Sem sugestão de suplemento nem dose.
- **Quando indicar** (regra fixa, proposta): exame fora da faixa; vegetariano ou vegano sem exame de B12 no último
  ano; cansaço repetido com sinal de baixa energia; gestação (o pré-natal cuida); 14 a 17 (sempre o pediatra).
- No Modo profissional, o nutricionista vê a estimativa em mg com a faixa de erro, ao lado do exame.

## 8. O risco de mostrar demais e a estimativa por grupos

### Fato

- **Levinson e col. (2017):** entre 105 pessoas com transtorno alimentar, **74,3%** usavam MyFitnessPal para contar
  calorias, e **73,1%** delas acharam que o app contribuiu para os sintomas [confirmado, no resumo]. É percepção, não
  causa medida. ([PubMed 28843591](https://pubmed.ncbi.nlm.nih.gov/28843591/))
- Em mulheres universitárias de baixo risco, um mês de registro **não aumentou** o risco de transtorno [secundário].
  A evidência é mista [secundário]. ([PMC8485346](https://pmc.ncbi.nlm.nih.gov/articles/PMC8485346))
- Não achei estudo sobre registrar **micronutrientes** e obsessão (ortorexia) [não confirmado].
- **Guia Alimentar para a População Brasileira (Ministério da Saúde, 2ª ed., 2014):** divide os alimentos em quatro
  grupos pelo processamento: **in natura ou minimamente processados; ingredientes culinários (óleos, gorduras, sal,
  açúcar); processados; ultraprocessados**. A "regra de ouro": prefira in natura ou minimamente processados e
  preparações culinárias a ultraprocessados. Óleos, sal e açúcar em pequenas quantidades [secundário, várias fontes]. ([Senado, 2015](https://www12.senado.leg.br/noticias/materias/2015/04/06/quanto-menos-processado-melhor-para-a-saude); [Idec](https://idec.org.br/dicas-e-direitos/guia-alimentar-alimentacao-saudavel))
- O Guia também descreve os alimentos in natura por tipo (feijões, cereais, raízes e tubérculos, legumes e verduras,
  frutas, castanhas, leite e queijos, carnes e ovos) [não confirmado a lista exata nesta sessão].

### Opinião

- **Falsa precisão:** "você comeu 11,3 mg de ferro" com erro de 40% ou mais é um número inventado com cara de
  medido. Pior: dá a sensação de "falta" quando o dado da base está vazio (seção 1).
- **Obsessão:** quem já conta calorias pode passar a contar dez números a mais. O Boora deve diminuir o que a pessoa
  precisa olhar, não aumentar.
- **Grupos são honestos e úteis:** "você teve feijão em 5 dos 7 dias" é quase certo (a foto vê feijão) e leva a uma
  ação simples.

### O que mostrar fora do Modo profissional (proposta)

| O que mostrar | Como é contado | Nutriente que representa | Base |
| --- | --- | --- | --- |
| Dias com fonte de ferro na semana | Dia com feijão, lentilha, grão-de-bico, carne, frango, peixe, ovo ou folha escura | Ferro | Guia Alimentar, TACO |
| Dias com fonte de cálcio | Dia com leite, iogurte, queijo ou bebida vegetal fortificada | Cálcio | Guia Alimentar, rótulo |
| Porções de frutas e verduras por dia | Itens de fruta, legume e verdura | Potássio, folato, vitamina C, fibra | Guia Alimentar |
| Dias com feijão | Item de feijão | Ferro, fibra, folato, magnésio | Guia Alimentar |
| Industrializados com lupa de sódio | Produtos do código de barras com lupa | Sódio | IN 75 |
| Comida de verdade no dia | Parte das refeições com itens in natura ou preparações | Qualidade geral | Regra de ouro do Guia |

- Sem meta em mg e sem "falta" por nutriente. A frase é sempre de incentivo ("teve feijão em 5 dias,
  boa base de ferro").
- Os grupos não entram na `aderencia` nem no ajuste da semana (não viram cobrança).

### O que isso muda no Boora

- Novo dado proposto: `grupos_semana` (dias com fonte de ferro, de cálcio, com feijão; porções de frutas e verduras),
  por cálculo, a partir de `item_refeicao`. Substitui a ideia de `nutrientes_semana`
  ([informacoes-uteis.md](informacoes-uteis.md)) fora do Modo profissional. Entra em [dados.md](../fluxo/dados.md) e
  em [funcionalidades.md](../fluxo/funcionalidades.md) no PR que aplicar, com DEC.
- Quem tem sinal de controle excessivo ou `alerta_seguranca` de alimentação não recebe os grupos ([regulacao.md](regulacao.md), seção 6).

## 9. Grupos com regra própria: 14 a 17, gestação e vegetarianos

**Fato.** 14 a 17: cálcio de 1.300 mg [confirmado], ferro de 15 mg nas meninas [confirmado], alta inadequação de
cálcio e vitamina D (POF) [confirmado] e cerca de 20% com vitamina D baixa no sangue [secundário]. Gestação: ferro 27 mg, folato
600 µg, B12 2,6 µg [confirmado], e o SUS dá ferro, ácido fólico e cálcio por protocolo [secundário]. Vegetarianos:
ferro 1,8 vez maior [confirmado]; B12 só de fortificado ou suplemento [secundário].

**Opinião.** São os grupos com mais necessidade e mais risco de errar. O app deve fazer menos, não mais.

### O que isso muda no Boora

- **14 a 17:** só os grupos da seção 8, sem número, sem meta, sem sal, sem suplemento e sem leitura de exame pela
  Dani (exame vai ao pediatra e ao responsável, dentro do vínculo, DEC-035). O responsável não vê os grupos sem o
  adolescente querer ([informacoes-uteis.md](informacoes-uteis.md)).
- **Gestação:** grupos sim; números e suplemento, não; texto fixo de que o pré-natal cuida de ferro, ácido fólico e
  cálcio.
- **Vegetarianos e veganos:** o texto fixo da B12 (seção 5) e fontes vegetais de ferro com vitamina C junto.

## Cada micronutriente

Legenda da coluna "a base cobre bem?": TACO / TBCA / OFF / foto. "Sim", "parcial" ou "não". Cobertura da TACO
[confirmado] e da TBCA [não confirmado] na seção 1.

| Nutriente | Por que importa para quem treina | Quem tem mais risco | A base cobre bem? (TACO / TBCA / OFF / foto) | O que o Boora mostra fora do Modo profissional | No Modo profissional | Ligação com exame | 14 a 17 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Ferro | Leva oxigênio; falta derruba o rendimento e cansa | Mulheres que menstruam, corredoras, vegetarianos, adolescentes, gestantes | Sim / sim / não (só fortificado) / parcial, como grupo | Dias com fonte de ferro | mg/dia com faixa de erro; RDA por idade, sexo e vegetariano | Ferritina, hemoglobina (ligação fraca) | Só dias com fonte; exame vai ao pediatra |
| Cálcio | Osso; fratura por estresse e REDs | Quem come pouco laticínio, veganos, adolescentes, mulheres com ciclo ausente | Sim / sim / parcial (fortificado) / parcial, como grupo | Dias com fonte de cálcio | mg/dia com faixa; RDA | Não há exame de ingestão; cálcio no sangue não mostra a ingestão | Só dias com fonte |
| Vitamina D | Osso, músculo, imunidade | Pouco sol, inverno, Sul, pele escura, quem treina em local fechado | Não / parcial / não / não | Nada de número; só um texto sobre sol e exame | Estimativa marcada "base incompleta" | 25-OH vitamina D (ingestão explica pouco) | Texto e pediatra |
| B12 | Sangue e nervos | Veganos, vegetarianos, mais de 50 anos, alguns remédios | Não / parcial / parcial (fortificado) / não | Texto fixo para vegetarianos | Estimativa e dose do protocolo | B12, ácido metilmalônico | Texto fixo e pediatra |
| Folato | Formação de células; gestação | Quem pode engravidar, gestantes | Não / parcial / parcial / fraco | Porções de frutas e verduras; dias com feijão | Estimativa marcada "base incompleta" | Folato do sangue | Só grupos |
| Sódio | Perda no suor; excesso sobe a pressão | Hipertensos, renais, cardíacos (excesso); treino longo no calor (perda) | Sim / sim / **sim (obrigatório)** / **não** | Industrializados com lupa; aviso de que o sal de casa não entra | `sodio_dia` com faixa, separando rótulo e comida de casa | Pressão; sódio do sangue não mostra ingestão | Só a lupa explicada; **sem sugestão de sal** |
| Potássio | Músculo, pressão | Quem come pouca fruta e verdura | Sim / sim / não / parcial, como grupo | Porções de frutas e verduras | mg/dia com faixa; AI | Potássio do sangue (não para ingestão) | Só grupos |
| Magnésio | Contração muscular, energia | Quem come pouco integral, feijão e castanha | Sim / sim / não / fraco | Nada (a Dani responde se perguntarem) | mg/dia com faixa | Magnésio do sangue (pouco útil) | Nada |
| Zinco | Imunidade, recuperação | Vegetarianos, quem come pouca carne | Sim / sim / não / fraco | Nada (a Dani responde se perguntarem) | mg/dia com faixa | Zinco do sangue (pouco útil) | Nada |
| Fibra (não é micronutriente, mas anda junto) | Intestino, saciedade | Quem come muito ultraprocessado | Sim / sim / sim (obrigatória) / parcial | Já existe no `consumo_dia`, como estimativa | g/dia | Não há | Sem número ([informacoes-uteis.md](informacoes-uteis.md)) |

## Do consultório para o app

| O profissional faz | O Boora pode fazer sozinho, por regra fixa | Precisa do profissional (Modo profissional, CRN) |
| --- | --- | --- |
| Avalia a ingestão de micronutrientes (recordatório, QFA) | Contar **grupos** de alimentos da foto, da conversa e do código | Calcular mg por nutriente, interpretar o sub-relato |
| Compara com DRI (EAR, RDA, UL) | Guardar a tabela de referências; usar o UL como regra fixa para suplementos | Escolher a referência individual (atleta, vegetariano, gestante) |
| Lê exames (ferritina, 25-OH D, B12) | Mostrar os grupos ao lado do exame e indicar médico ou nutricionista | Interpretar o exame, fechar o diagnóstico de nutrição |
| Prescreve suplemento (ferro, vitamina D, B12) | Registrar o que a pessoa já usa; avisar acima do UL | Indicar, dose, tempo, exame de controle |
| Ajusta a alimentação para o nutriente | **Ideias de refeição** com fontes (feijão, folhas, leite), sem número | O plano alimentar com porções e equivalentes |
| Orienta vegetarianos e veganos | Texto fixo sobre B12 e fontes vegetais de ferro | Dose de B12, combinação de alimentos, exames |
| Orienta gestantes | Grupos e texto fixo de pré-natal | Tudo o que é número e suplemento |
| Orienta adolescentes | Grupos sem número; pediatra e responsável (DEC-035) | Qualquer número e suplemento |
| Cuida do sódio | Lupa e rótulo; regra de sal de [ciencia.md](ciencia.md) só para 18 anos ou mais | Meta de sódio na hipertensão e na doença renal; sódio por hora |
| Lê rótulo | Explicar a lupa e a tabela em linguagem simples | Escolha de produto por nutriente |

## Fontes

Todas consultadas em 19/11/2026, pelos resumos das buscas (a rede bloqueou a leitura direta). Os links de cada número
estão no texto; aqui, as fontes por assunto.

- **Bases:** TACO, via [aula da USP](https://edisciplinas.usp.br/pluginfile.php/4908070/mod_folder/content/0/Aula%2002%20-%20%20Tabelas%20de%20Composi%C3%A7%C3%A3o%20de%20Alimentos.pdf) e [Morrone, UMC](https://www.umc.br/_img/_diversos/pesquisa/pibic_pvic/XX_congresso/artigos/Allyne_Oliveira_Morrone.pdf); vitamina A em tabelas, [Redalyc](https://www.redalyc.org/pdf/3959/395940116002.pdf); TBCA, [Agência FAPESP](https://agencia.fapesp.br/59305), [Jornal da USP](https://jornal.usp.br/?p=268561), [USP 2023](https://edisciplinas.usp.br/pluginfile.php/7829160/mod_resource/content/4/Bancos%20de%20Dados%20de%20Composi%C3%A7%C3%A3o%20de%20Alimentos.pdf); bases de rótulos, [Frontiers in Nutrition 2025](https://www.frontiersin.org/articles/10.3389/fnut.2025.1568089/full).
- **Rótulo (ANVISA):** [IN 75/2020](https://cursosextensao.usp.br/pluginfile.php/1024159/mod_resource/content/2/INSTRU%C3%87%C3%83O%20NORMATIVA-IN%20N%C2%BA%2075%2C%20DE%208%20DE%20OUTUBRO%20DE%202020%20-%20DOU%20-%20Imprensa%20Nacional.pdf) e [RDC 429/2020](https://cursosextensao.usp.br/pluginfile.php/1024158/mod_resource/content/2/RDC%20N%C2%BA%20429%2C%20DE%208%20DE%20OUTUBRO%20DE%202020%20-%20DOU%20-%20Imprensa%20Nacional.pdf) (cópias na USP); [webinar da tabela](https://www.gov.br/anvisa/pt-br/assuntos/educacaoepesquisa/webinar/alimentos/arquivos/apresentacao-we-48-21-a-tabela-de-informacoes-nutricionais.pdf); [minuta de revisão 2025](https://www.gov.br/anvisa/pt-br/assuntos/noticias-anvisa/2025/MinutadeCPdarevisodoregulamentoderotulagemnutricionaldealimentos.pdf); [ebook UNIFAL](https://www.unifal-mg.edu.br/bibliotecas/wp-content/uploads/sites/125/2023/02/Ebook-Nova-Rotulagem-Nutricional-de-Alimentos.pdf); [Idec](https://idec.org.br/idec-na-imprensa/vai-mudar-tudo-nos-rotulos-dos-alimentos); [Prefeitura de SP](https://www.prefeitura.sp.gov.br/cidade/secretarias/upload/saude/rotulagem_nutricional_17_10_22.pdf).
- **Referências de ingestão:** NASEM, [cálcio e vitamina D 2011](https://www.nationalacademies.org/read/13050/chapter/24), [ferro 2001](https://www.nationalacademies.org/read/10026/chapter/11), [sódio e potássio 2019](https://www.nationalacademies.org/news/2019/03/sodium-and-potassium-dietary-reference-intake-values-updated-in-new-report); [Ross e col., JCEM 2011](https://pmc.ncbi.nlm.nih.gov/articles/PMC3046611); [IFIC](https://ific.org/?p=17550); [NIH ODS, ferro](https://ods.od.nih.gov/factsheet/Iron-HealthProfessional/); [Oregon State LPI](https://lpi.oregonstate.edu/mic/life-stages/pregnancy-lactation); EFSA, [ferro 2015](https://www.efsa.europa.eu/en/efsajournal/pub/4254), [vitamina D 2016](https://efsa.europa.eu/en/efsajournal/pub/4547), [sódio 2019](https://pmc.ncbi.nlm.nih.gov/articles/PMC7009309/table/efs25778-tbl-0002).
- **Ministério da Saúde:** [Programa Nacional de Suplementação de Ferro](https://portaldeboaspraticas.iff.fiocruz.br/biblioteca/programa-nacional-de-suplementacao-de-ferro-manual-de-condutas-gerais/); [nota técnica 251/2024](https://portaldeboaspraticas.iff.fiocruz.br/wp-content/uploads/2025/02/nota-tecnica-conjunta-no-251-2024-coemm-cgesmu-dgci-saps-ms-e-cgan-deppros-saps-ms.pdf); Guia Alimentar 2014, via [Senado](https://www12.senado.leg.br/noticias/materias/2015/04/06/quanto-menos-processado-melhor-para-a-saude) e [Idec](https://idec.org.br/dicas-e-direitos/guia-alimentar-alimentacao-saudavel).
- **Esporte:** [ACSM 2016](https://pubmed.ncbi.nlm.nih.gov/26917108/); COI, [suplementos 2018](https://pubmed.ncbi.nlm.nih.gov/29540367/) e [RED-S 2018](https://bjsm.bmj.com/content/52/11/687.abstract); ferro, [Sim e col. 2019](https://acuresearchbank.acu.edu.au/download/6da8df5cf1062e16d95c18701d5812bbf4af2bc1fe551a89ba489e016d34e1d7/591843/AM_Sim_2019_Iron_considerations_for_the_athlete_a.pdf) e [2021](https://pubmed.ncbi.nlm.nih.gov/33583330/); B12, [Pawlak 2013](https://pubmed.ncbi.nlm.nih.gov/23356638/) e [metanálise 2024](https://pubmed.ncbi.nlm.nih.gov/39373282/); minerais, [Heffernan 2019](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC6471179/) e [Lukaski 2000](https://pubmed.ncbi.nlm.nih.gov/10919964/).
- **Foto e IA:** [Fridolfsson e col. 2025](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12513282/); [revisão sistemática](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10836267/); [NutriMLLM, pré-print](https://arxiv.org/pdf/2606.08948); [ChatGPT e fotos](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC11858203/).
- **Brasil (POF, sal, vitamina D):** [RSP 2021](https://scielosp.org/pdf/rsp/2021.v55suppl1/5s/pt); [Agência IBGE 2020](https://agenciadenoticias.ibge.gov.br/agencia-noticias/28647-consumo-de-gorduras-saturadas-cai-em-dez-anos-mas-ingestao-de-acucar-e-sal-ainda-e-alta.html); [Tribuna PR](https://www.tribunapr.com.br/noticias/brasil/ibge-brasileiro-abusa-do-sal-e-consome-pouco-calcio/); [Sarno e col. 2013](https://scielosp.org/pdf/rsp/2013.v47n3/571-578/en); [sal à mesa](https://pmc.ncbi.nlm.nih.gov/articles/PMC10260875); [ERICA](https://pesquisa.bvsalud.org/bvsms/resource/pt/biblio-1564754); [J Pediatr 2024](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC11331242/).
- **Exames:** ferritina, [mulheres japonesas](https://www.cambridge.org/core/journals/public-health-nutrition/article/iron-intake-does-not-significantly-correlate-with-iron-deficiency-among-young-japanese-women-a-crosssectional-study/EF5AF6991C08962D3A1D42C231EE41FC) e [Nutrients 2018](https://doaj.org/article/a14272d790cd4c67b8196c419a1e54ad); vitamina D, [eScholarship](https://www.escholarship.org/uc/item/1qw8d7zz) e [PMC10282386](https://pmc.ncbi.nlm.nih.gov/articles/PMC10282386).
- **Registro e transtorno:** [Levinson e col. 2017](https://pubmed.ncbi.nlm.nih.gov/28843591/); [PMC8485346](https://pmc.ncbi.nlm.nih.gov/articles/PMC8485346).

**Não confirmados:** lista de nutrientes da TBCA; Guia Alimentar 2014 na fonte primária; erro da foto por
micronutriente. (TACO, OFF, rótulo, DRIs e POF foram conferidos em 20/11/2026; ver a seção da conferência.)

## Questões abertas para o Jean

> **Fechamento da Fase 2 (21/11/2026):** todas as questões abaixo já foram respondidas (a decisão de cada uma está na
> tabela "Respondidas" de [questoes-abertas.md](../questoes-abertas.md)) ou viraram tarefas do Jean. Ficam aqui como
> registro da pesquisa.

1. **Q-141 Números fora do Modo profissional.** Fora do Modo profissional, mostrar só **grupos** ("dias com fonte de
   ferro", "porções de frutas e verduras") ou também mg com "~"? Sugestão: só grupos, para todos; mg só no Modo
   profissional, com a faixa de erro.
2. **Q-142 Sódio do dia.** O `sodio_dia` já existe em [dados.md](../fluxo/dados.md). Como a foto não vê o sal de
   casa, mostrar o número para a pessoa? Sugestão: fora do Modo profissional, mostrar só os industrializados com lupa
   e o aviso de que o sal de casa não entra; o número fica para o Modo profissional. De 14 a 17, só a lupa explicada.
3. **Q-143 Pedir a TBCA à USP.** A TACO não tem B12, vitamina D nem folato. Pedir autorização de uso comercial da TBCA
   (licença NC-ND)? Sugestão: sim, como tarefa jurídica do Jean (DEC-036); até lá, esses três ficam sem estimativa.
4. **Q-144 Qual referência usar.** DRIs (NASEM, por idade, sexo e gestação) ou o VDR da IN 75 (um número só)?
   Sugestão: DRIs no Modo profissional; o VDR só para explicar o rótulo, nunca como meta.
5. **Q-145 Quais nutrientes no Modo profissional.** Sugestão: ferro, cálcio, vitamina D, B12, folato, sódio, potássio,
   magnésio, zinco e fibra, cada um marcado "base completa" ou "base incompleta"; o CRN pode tirar algum.
6. **Q-146 Texto fixo para vegetarianos e veganos.** A Dani manda, uma vez, um texto revisado pelo CRN dizendo que a
   B12 vem de fortificado ou suplemento e que vale falar com médico ou nutricionista? Sugestão: sim, sem dose fora do
   Modo profissional; de 14 a 17, o texto indica o pediatra.
7. **Q-147 Exame fora da faixa.** Quando a pessoa informa um exame fora da faixa do laboratório (ferritina, 25-OH
   vitamina D, B12), a Dani mostra os grupos das últimas 4 semanas e indica médico ou nutricionista, sem falar de
   suplemento? Sugestão: sim, como regra fixa, alinhada com `exames-laboratoriais.md`.
8. **Q-148 Suplemento acima do teto.** Quando a pessoa registra suplemento acima do UL (ferro, vitamina D, zinco), a
   Dani avisa e indica o profissional? Sugestão: sim, como limite fixo novo em [ciencia.md](ciencia.md), com DEC.
9. **Q-149 Grupos de 14 a 17.** O adolescente vê os grupos (sem número) e o responsável não vê, salvo se o adolescente
   quiser? Sugestão: sim; e nenhuma leitura de exame pela Dani nessa faixa, só o pediatra.
10. **Q-150 Gestação.** Para quem marcou `gestacao`, mostrar só os grupos e um texto fixo dizendo que o pré-natal
    cuida de ferro, ácido fólico e cálcio, sem nenhum número? Sugestão: sim, até um CRN assinar o protocolo.
11. **Q-151 Conferir as fontes.** Liberar na rede da sessão anvisa.gov.br, gov.br, ods.od.nih.gov e a API do Open Food
    Facts, para conferir os números marcados "não confirmado" antes de o CRN revisar? Sugestão: sim, numa rodada curta
    de conferência.
