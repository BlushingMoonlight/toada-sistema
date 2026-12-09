# Toada: regulação, conselhos e segurança

Consultado em 19/11/2026.

> **Aviso:** isto é pesquisa, não é parecer jurídico. A validação jurídica antes de lançar é **tarefa jurídica do Jean** (DEC-036), que é formado em Direito.

> **Limite desta pesquisa:** as buscas funcionaram. Mas a leitura direta de páginas foi bloqueada pela rede desta sessão (planalto.gov.br, gov.br/anpd, cfn.org.br, camara.leg.br, acog.org e outros). Por isso, muitos fatos vêm de resumos de busca, escritórios de advocacia e imprensa, e não do texto oficial. Onde não confirmei no texto oficial, eu digo.

## Resumo

- Peso, composição corporal, dieta, sono, lesão e gravidez são **dados de saúde**. Na LGPD, isso é **dado sensível**. Exige consentimento específico e destacado (ou outra base do art. 11). Legítimo interesse não vale.
- O Toada faz perfil automatizado com dado sensível. Isso entra no critério de **alto risco** da ANPD. Na minha leitura, a dispensa de DPO para pequeno porte provavelmente **não vale**. Também é forte candidato a ter **RIPD**.
- Usar API de IA nos EUA é **transferência internacional**. Exige base do art. 33, na prática as **cláusulas-padrão da ANPD** (Res. 19/2024), em vigor plena desde 23/08/2025.
- Incidente de segurança: comunicar ANPD e titulares em **3 dias úteis** (Res. 15/2024). Pequeno porte tem prazo em dobro.
- **Treino:** a Lei 9.696/1998 lista competências do profissional de educação física. Não há norma do CONFEF específica sobre apps de IA (não achei). Evite "personal trainer", "prescrição" e "treinador" para a IA.
- **Nutrição:** prescrição dietética é **privativa do nutricionista** (Lei 8.234/1991; STF, ADI 803). O novo Código de Ética do CFN (Res. 856/2026) proíbe sistema automatizado substituir o nutricionista e veda "antes e depois" e promessa de resultado. Evite "dieta", "plano alimentar", "cardápio", "prescrição".
- **Menores:** ECA Digital (Lei 15.211/2025) em vigor desde 17/03/2026. Recomendo app **18+**, com aferição de idade, e nunca déficit calórico para menor.
- **Segurança:** triagem PAR-Q+ antes de começar. Sinais de alerta (transtorno alimentar, IMC < 18,5, dor no peito, gravidez, doença crônica, GLP-1) **pausam metas** e encaminham a profissional.

---

## 1. LGPD (Lei 13.709/2018)

### Fato

| Tema | O que diz | Fonte |
|---|---|---|
| Dado sensível | Art. 5º, II inclui "dado referente à saúde". | LGPD, art. 5º, II |
| Bases para sensível | Art. 11, I: consentimento "de forma específica e destacada, para finalidades específicas". Art. 11, II: lista fechada (ex.: obrigação legal, tutela da saúde por profissional de saúde, exercício de direitos). **Legítimo interesse não está no art. 11.** | [Confidata](https://confidata.com.br/blog/dados-sensiveis-lgpd-bases-legais-cuidados); [Galicia](https://www.galiciaeducacao.com.br/blog/lgpd-dados-sensiveis-consentimento-e-alternativas-do-art-11/) |
| Saúde e planos | Art. 11, §5º: operadoras de plano de saúde não podem usar dado de saúde para seleção de risco. | [Lei 13.853/2019, Câmara](https://www2.camara.leg.br/legin/fed/lei/2019/lei-13853-8-julho-2019-788785-normaatualizada-pl.pdf) |
| Direitos (art. 18) | Confirmação, acesso, correção, anonimização/bloqueio/eliminação, portabilidade, informação sobre compartilhamento, revogação do consentimento. | [Tabela LGPD Fortaleza](https://transparencia-cdn.sefin.fortaleza.ce.gov.br/leiGeralProtecaoDados/GUIA/Tabelas%20LGPD.pdf) |
| Prazo (art. 19) | Confirmação/acesso: imediato em formato simplificado ou declaração completa em até **15 dias**. **Não confirmei no texto oficial** nesta sessão. | — |
| Decisão automatizada (art. 20) | Titular pode pedir revisão de decisões "tomadas unicamente com base em tratamento automatizado" que afetem seus interesses, inclusive perfil. A revisão humana obrigatória foi vetada em 2019. ANPD fez tomada de subsídios sobre IA e art. 20 (nov/2024 a jan/2025). | [Câmara](https://www2.camara.leg.br/legin/fed/lei/2019/lei-13853-8-julho-2019-788785-normaatualizada-pl.pdf); [Participa+](https://www.gov.br/participamaisbrasil/tomada-de-subsidios-inteligencia-artificial-e-revisao-de-decisoes-automatizadas) |
| Pequeno porte | **Res. CD/ANPD nº 2/2022**. Art. 11 dispensa o encarregado (DPO), mas exige canal de comunicação. Quem faz **tratamento de alto risco** não tem o tratamento diferenciado. | [Machado Meyer](https://www.machadomeyer.com.br/pt/inteligencia-juridica/publicacoes-ij/direito-digital/empresas-de-pequeno-porte-podem-ser-dispensadas-de-ter-dpo); [Res. 2/2022 (PDF)](https://www.gov.br/palmares/pt-br/midias/arquivos-menu-acesso-a-informacao/legislacao/resolucao-cd-anpd-n2-2022.pdf) |
| Alto risco (art. 4º da Res. 2/2022) | Precisa de **1 critério geral + 1 específico**. Gerais: larga escala **ou** afetar significativamente direitos. Específicos incluem decisões automatizadas/perfil e "dados pessoais sensíveis ou de crianças, de adolescentes e de idosos". | [Migalhas](https://www.migalhas.com.br/depeso/362499/resolucao-cd-anpd-2-22-analise-baseada-em-risco-e-alcance-da-norma) |
| Larga escala | Um escritório cita "2 milhões de titulares" como número significativo. **Não confirmei** isso no texto oficial; pode vir de guia/consulta posterior. | [Mattos Filho](https://www.mattosfilho.com.br/?p=103781) |
| Transferência internacional | Arts. 33–36 da LGPD. **Res. CD/ANPD nº 19/2024** (23/08/2024) aprovou cláusulas-padrão. Prazo para incluir nos contratos: 12 meses, encerrado em **23/08/2025**. | [Lefosse](https://lefosse.com/noticias/alerta/transferencia-internacional-de-dados-prazo-para-adocao-das-clausulas-padrao-da-anpd-se-encerra-em-23-de-agosto/); [Mattos Filho](https://www.mattosfilho.com.br/unico/regulamentacao-transferencia-internacional-dados/) |
| Adequação UE | Uma fonte diz que a Res. CD/ANPD nº 32/2026 reconheceu a UE como adequada. **Não confirmei** no DOU. EUA: não achei decisão de adequação. | [Confidata](https://confidata.com.br/blog/transferencia-internacional-dados-atualizacao-anpd-2026) |
| Incidente | **Res. CD/ANPD nº 15/2024**: comunicar ANPD e titulares em **3 dias úteis** desde que se sabe que o incidente afetou dados pessoais. Complemento em 20 dias úteis. Pequeno porte: prazos em dobro. | [Cescon Barrieu](https://cesconbarrieu.com.br/anpd-aprova-o-regulamento-de-comunicacao-de-incidente-de-seguranca/); [Confidata](https://confidata.com.br/blog/comunicacao-incidente-seguranca-anpd) |
| ANPD hoje | Virou **agência reguladora** pela Lei 15.352/2026 (25/02/2026). Também fiscaliza o ECA Digital. | [Congresso em Foco](https://www.congressoemfoco.com.br/noticia/116782/lula-sanciona-lei-que-transforma-anpd-em-agencia-reguladora) |
| IA generativa | ANPD publicou "Radar Tecnológico" sobre IA generativa (estudo técnico, não norma). Não achei guia normativo de IA da ANPD. | [Convergência Digital](https://convergenciadigital.com.br/governo/anpd-adverte-para-riscos-da-ia-generativa-com-dados-pessoais) |
| Marco Civil | Art. 15: provedor de aplicação com fins econômicos guarda **registros de acesso** por **6 meses**. | [Modelo Inicial, art. 15](https://modeloinicial.com.br/lei/27460/marco-civil-internet/art-15) |
| PL 2338/2023 (IA) | Aprovado no Senado em dez/2024. Na Câmara, em comissão especial. Até jul/2026 sem parecer do relator e sem data. **Não confirmei situação em nov/2026.** | [Teletime](https://teletime.com.br/28/05/2026/motta-votacao-pl-da-ia-junho/); [Futuro da Saúde](https://futurodasaude.com.br/pl-de-ia-congresso-sem-avanco/) |
| RIPD | A LGPD (art. 38) permite à ANPD exigir relatório de impacto, com destaque para dados sensíveis. Texto não aberto nesta sessão. | — |

### Opinião

- **Base legal:** use **consentimento específico e destacado** para os dados de saúde. Uma tela própria, separada dos termos. Uma caixa por finalidade: (1) calcular metas e treinos; (2) mensagens da IA; (3) fotos de prato; (4) fotos de corpo. Sem caixa pré-marcada.
- O consentimento deve dizer: quais dados, para quê, quem recebe (ex.: provedor de IA e país), por quanto tempo, como revogar. Revogar deve ser tão fácil quanto aceitar.
- **DPO:** como há dado sensível + perfil automatizado, o Toada tende a ser "alto risco". Então a dispensa da Res. 2/2022 **provavelmente não se aplica**. Indique um encarregado desde o início (pode ser externo).
- **RIPD:** faça antes de lançar. É barato e mostra boa-fé.
- **Art. 20:** a meta calórica e o treino são decisões automatizadas. Ofereça "por que essa meta?" e um botão "pedir revisão".
- **Direitos:** tela "Meus dados" com baixar (JSON/CSV), corrigir, apagar conta e revogar. Responda pedidos em até 15 dias.
- **Onde guardar:** Postgres em região Brasil (ex.: São Paulo) é o caminho mais simples. Se usar API de IA nos EUA, assine as **cláusulas-padrão da ANPD** com o provedor (ou verifique se ele já oferece). Mande à IA o mínimo: sem nome, e-mail ou foto quando não precisar. Prefira pseudônimo.
- **Criptografia:** TLS em tudo; disco criptografado; colunas sensíveis (peso, gravidez, lesão, doença) cifradas; backup cifrado; n8n com segredos fora do fluxo; logs sem dados de saúde.
- **Retenção (proposta):** dados de saúde enquanto a conta existir; apagar em até 30 dias após exclusão; backups rotacionam em até 90 dias; registros de acesso 6 meses (Marco Civil).
- **Fotos de prato:** tratar como dado de saúde (revela dieta). Remover metadados (EXIF/GPS). Apagar depois de extrair a estimativa, salvo se o usuário quiser guardar.
- **Fotos de corpo:** o maior risco. Opcional, nunca obrigatório. Guardar cifrado, não enviar a IA externa sem consentimento à parte, nunca usar em marketing. Se possível, não oferecer na v1.

---

## 2. CONFEF/CREF (educação física)

### Fato

- **Lei 9.696/1998, art. 3º:** "Compete ao Profissional de Educação Física coordenar, planejar, programar, supervisionar, dinamizar, dirigir, organizar, avaliar e executar trabalhos, programas, planos e projetos, bem como prestar serviços de auditoria, consultoria e assessoria, realizar treinamentos especializados..." (início confirmado; [ABMES, PDF da lei](https://abmes.org.br/public/arquivos/legislacoes/Lei9696.pdf)). O art. 1º diz que o exercício das atividades de educação física e o uso da designação "Profissional de Educação Física" são prerrogativa dos registrados no CREF (texto oficial não aberto nesta sessão).
- A lei **não usa a palavra "privativas"**. No veto à Lei 14.386/2022, o Executivo disse que a Lei 9.696 "não estabelece competências privativas" e "não exclui a atuação de outros profissionais". ([Câmara, veto](https://www2.camara.leg.br/legin/fed/lei/2022/lei-14386-27-junho-2022-792898-veto-165623-pl.html))
- Há disputa na Justiça. Ex.: decisões do TRF3 sobre treinadores sem graduação. ([Migalhas](https://www.migalhas.com.br/quentes/286189/ex-atletas-nao-precisam-de-registro-em-conselho-para-atuarem-como-tecnicos-ou-treinadores))
- **Res. CONFEF nº 542/2024** trata de "teleaula" e prescrição/acompanhamento remoto de exercício **pelo profissional habilitado**. Vi só trechos. ([Normas Brasil](https://www.normasbrasil.com.br/norma/resolucao-542-2024_463073.html))
- **Não encontrei** resolução, nota ou caso do CONFEF/CREF especificamente sobre app ou IA de treino (2023–2026). Achei: CREF5/CE recebe denúncia (até anônima) e conselheira diz que treino de IA "não considera a individualidade biológica" ([O Povo, 14/09/2026](https://mais.opovo.com.br/jornal/cidades/2026/09/14/copiar-treino-de-influenciador-pode-colocar-saude-em-risco-alertam-profissionais.html)); CREF10/PB fiscaliza a partir de denúncias ([Diário do Nordeste](https://diariodonordeste.verdesmares.com.br/opiniao/colaboradores/a-saude-nao-e-um-algoritmo-orientacao-profissional-e-indispensavel-1.3788289)).
- Comparação: o CFM publicou a **Res. CFM nº 2.454/2026** (IA na medicina: IA só como apoio; decisão é do médico). Não vale para educação física, mas mostra a direção dos conselhos. ([Mattos Filho](https://www.mattosfilho.com.br/unico/cfm-ia-medicina/))

### Opinião

- Risco real: um CREF entender que o app "presta serviço de personal" sem profissional registrado. A defesa fica mais fraca se o app **se chama** de personal.
- **Não usar** para a IA: "personal trainer", "personal", "seu personal 24h", "treinador", "profissional de educação física", "prescrição de treino", "prescrevemos".
- **Usar:** "assistente de treino", "sugestão de treino", "plano sugerido", "organizar seu treino", "acompanhamento". Deixar claro: "não substitui um profissional de educação física".
- O mais seguro: ter **profissional de educação física registrado (CREF) como responsável técnico** pelos modelos de treino que a IA usa. A IA adapta dentro de limites que ele aprovou.

---

## 3. CFN/CRN (nutrição)

### Fato

- **Lei 8.234/1991, art. 3º:** lista atividades **privativas** do nutricionista. Inclui assistência dietoterápica e **prescrição dietética** (incisos não transcritos aqui; texto oficial não aberto). O STF (ADI 803) julgou constitucional a palavra "privativas", respeitadas outras profissões. ([Migalhas](https://www.migalhas.com.br/quentes/266284/stf-e-constitucional-lei-que-estabelece-atividades-privativas-de-nutricionistas); [Lei no site do CFN](https://www.cfn.org.br/wp-content/uploads/2016/02/lei_n_8_234_91_1.pdf))
- CFN: "a prescrição dietética é atividade privativa do Nutricionista". ([CFN, PDF](https://www.cfn.org.br/wp-content/uploads/2023/11/AMPLIADA_PRESCRI%C3%87%C3%83O-DIET%C3%89TICA-COMO-ATIVIDADE-PRIVATIVA-DO-NUTRICIONISTA.pdf))
- **Res. CFN nº 856/2026** (25/04/2026, DOU 28/04/2026): novo Código de Ética e Conduta. Segundo imprensa e resumos:
  - seção própria sobre IA (citam arts. 32 a 38; **não confirmei** a numeração);
  - IA só como apoio; uso deve ser informado;
  - sistemas automatizados **não podem substituir o nutricionista** no contato com o paciente;
  - o CFN já recebeu denúncias de **apps que oferecem consulta sem participação humana**;
  - proíbe "antes e depois", divulgar composição corporal de pacientes e simulação de resultado por IA;
  - promessa de resultado segue vedada.
  ([Metrópoles](https://www.metropoles.com/saude/cfn-codigo-de-etica-nutricionistas); [O Liberal](https://www.oliberal.com/saude/nutricionistas-estao-proibidos-de-usar-ia-em-resultados-de-avaliacoes-em-novo-codigo-entenda-1.1115102); [CFN](https://cfn.org.br/novo-codigo-de-etica-dos-nutricionistas-proibe-divulgacao-de-fotos-antes-e-depois-de-pacientes/))
- **Vigência da Res. 856: fontes divergem.** Uma fala em 90 dias; outra em junho/2026 para a parte de IA; o Legisweb diz que outra resolução prorrogou a vacância por 180 dias, com início em **23/01/2027**. **Não confirmei.** ([Legisweb](https://www.legisweb.com.br/legislacao/?id=494878))
- O CFN criou um **GT de Ferramentas Digitais, IA e Tecnologias Emergentes**. Data e ato não confirmados. ([CFN](https://cfn.org.br/cfn-institui-grupo-de-trabalho-para-discutir-inteligencia-artificial-e-tecnologias-digitais-na-nutricao/))
- O código vale para **nutricionistas**, não diretamente para empresas. Mas a Lei 8.234 vale para todos (exercício ilegal).
- Não achei norma sobre "nutricionista virtual". Uma coluna diz que a Anvisa ainda não definiu se apps de dieta que influenciam decisão clínica são software médico. ([Congresso em Foco](https://www.congressoemfoco.com.br/artigo/114419/a-dieta-de-bolso-da-ia-o-risco-silencioso-de-uma-nutricao-generica))

### Opinião

- **O app pode:** registrar refeições; estimar calorias e macros; mostrar referências gerais públicas (ex.: Guia Alimentar do Ministério da Saúde); sugerir faixa de calorias **como estimativa**; lembrar de beber água.
- **O app não deve:** montar "dieta", "cardápio" ou "plano alimentar" individual; ajustar alimentação para doença (diabetes, rim, gestação); dizer "nutricionista virtual"; prometer kg.
- "Ajuste de sal" é o ponto mais delicado: para hipertenso ou renal, isso é dietoterapia. Para pessoa saudável, fique em informação geral.
- Se quiser oferecer plano alimentar de verdade: só com **nutricionista (CRN) humano** revisando e assinando.

---

## 4. Publicidade e promessas

### Fato

- **CDC (Lei 8.078/1990):** art. 37 proíbe publicidade enganosa ou abusiva; art. 38 põe o ônus de provar a veracidade em quem anuncia. (Texto oficial não aberto nesta sessão; [Âmbito Jurídico](https://ambitojuridico.com.br/publicidade-enganosa-e-abusiva-dos-produtos-de-emagrecimento/).)
- **CONAR:** suspendeu anúncio de caneta emagrecedora ([Meio & Mensagem](https://www.meioemensagem.com.br/comunicacao/conar-suspende-anuncio-de-caneta-emagrecedora-da-ems)) e abriu processo contra influenciadores ([BNews](https://www.bnewssaopaulo.com.br/noticias/policia/conar-abre-processo-contra-influenciadores-por-promocao-de-canetas-emagrecedoras-falsificadas.html)). Não li o anexo do código do CONAR sobre emagrecimento.
- **CFN:** veda "antes e depois" e promessa de resultado (ver seção 3). Guia do CFN cita "antes e depois atribuindo resultados a alguma dieta" como prática problemática. ([CFN, guia](https://www.cfn.org.br/wp-content/uploads/2024/06/Nova-vers%C3%A3o-Guia-P%C3%A1ginas-separadas.pdf))

### Opinião

- Não prometer número: "perca 5 kg em 30 dias" está fora.
- Use: "acompanhe seu progresso", "metas realistas", "resultados variam".
- Sem "antes e depois" em anúncio, nem com consentimento, nem gerado por IA.
- Depoimento real, com autorização escrita e aviso de que resultados variam, é menos arriscado.

---

## 5. Menores de idade

### Fato

- **LGPD, art. 14:** tratar no **melhor interesse**. Para **criança (até 12 anos incompletos)**: consentimento específico e em destaque de pelo menos um dos pais (§1º).
- **Enunciado CD/ANPD nº 1/2023:** dados de crianças e adolescentes podem usar as bases dos arts. 7º e 11, sempre no melhor interesse. ([Mayer Brown](https://www.mayerbrown.com/pt/insights/publications/2023/05/brazilian-anpd-publishes-statement-on-youth-data-processing))
- **ECA Digital (Lei 15.211/2025):** em vigor desde **17/03/2026**. Regulamentado pelo **Decreto 12.880/2026** (18/03/2026). Vale para produtos de TI **direcionados** a crianças e adolescentes **ou de "acesso provável"** por eles. O decreto veda a "mera autodeclaração" onde a verificação de idade é exigida. ([Machado Meyer](https://www.machadomeyer.com.br/pt/inteligencia-juridica/publicacoes-ij/direito-digital/estatuto-digital-da-crianca-e-do-adolescente-lei-n-15-211-2025-entra-em-vigor-em-17-de-marco-de-2026); [Decreto, Câmara](https://www2.camara.leg.br/legin/fed/decret/2026/decreto-12880-18-marco-2026-798813-publicacaooriginal-178481-pe.html))
- "Acesso provável": atratividade, facilidade de uso e riscos à privacidade, segurança ou desenvolvimento. Medidas de verificação de idade **não tiram** o serviço dessa categoria. ([Mattos Filho](https://www.mattosfilho.com.br/?p=123338))
- ANPD: orientações preliminares sobre aferição de idade (20/03/2026); guia "escopo e obrigações gerais do ECA Digital" (28/10/2026, não vinculante). Guia final de aferição de idade: **não confirmei** se saiu. ([Mobile Time](https://www.mobiletime.com.br/?p=867440); [guia ANPD (PDF)](https://www.gov.br/anpd/pt-br/centrais-de-conteudo/materiais-educativos-e-publicacoes/guia-fornecedores-de-produtos-ou-servicos-de-tecnologia-da-informacao.pdf/@@display-file/file))
- Multas citadas na imprensa: até R$ 50 milhões por infração. ([Canaltech](https://canaltech.com.br/internet/pontos-para-entender-o-eca-digital-que-entra-em-vigor-nesta-terca-17/))

### Fato (consulta de 19/11/2026, depois da DEC-012)

Buscas feitas depois que o Jean decidiu pela idade mínima de 14 anos. Fontes secundárias (escritórios, imprensa,
blogs); o texto oficial da lei e do decreto não abriu nesta sessão.

- **Vínculo com o responsável até 16 anos (art. 24 do ECA Digital):** as contas de usuários de até 16 anos devem estar
  vinculadas à conta de um dos responsáveis legais. **As fontes divergem sobre o alcance**: a redação citada fala em
  produtos ou serviços direcionados a crianças e adolescentes ou de acesso provável por eles; vários comentários
  restringem a regra às redes sociais. ([Estratégia OAB](https://oab.estrategia.com/portal/eca-digital-oab/);
  [cookiefacil](https://cookiefacil.com.br/eca-digital); [IBDFAM](https://ibdfam.org.br/noticias/eca-digital-conheca-as-principais-inovacoes-do-estatuto-digital-da-crianca-e-do-adolescente))
- **Conta suspeita de ser de menor fora da idade mínima:** a plataforma suspende o acesso e abre um procedimento rápido
  para o responsável comprovar a idade (art. 24, § 4º, segundo uma fonte jurídica). ([Estratégia OAB](https://oab.estrategia.com/portal/eca-digital-oab/))
- **Perfilamento para publicidade (art. 22):** é vedado usar perfilamento para direcionar publicidade comercial a
  crianças e adolescentes. ([cookiefacil](https://cookiefacil.com.br/eca-digital))
- **Supervisão parental:** ferramentas acessíveis para o responsável (ver e gerenciar a conta e a privacidade,
  restringir compras), aviso claro quando um controle está ativo, e **configuração padrão no nível mais protetivo**.
  As fontes divergem no número do artigo. ([Agência Gov](https://agenciagov.ebc.com.br/noticias/202608/eca-digital-conheca-as-regras-de-protecao-de-criancas-e-adolescentes-no-ambiente-online);
  [Grupo GEN](https://blog.grupogen.com.br/juridico/areas-de-interesse/estatuto-da-crianca-e-do-adolescente/eca-digital-responsabilidades-dos-pais/))
- **Aferição × verificação de idade (Decreto 12.880/2026):** "aferição" usa métodos indiretos (padrões de uso);
  "verificação" usa métodos de alta confiança (documento, biometria). O art. 24 do decreto traz 11 requisitos para as
  soluções de aferição (sem vigilância massiva, sem coleta excessiva). As lojas de apps e os sistemas operacionais
  devem fornecer o "sinal de idade" aos outros fornecedores. A ANPD previa diretrizes definitivas em agosto de 2026 e
  adaptação até novembro de 2026: **não confirmei o estado atual**. ([Mobile Time](https://www.mobiletime.com.br/?p=850635);
  [ABES](https://abes.org.br/o-eca-digital-e-a-nova-fronteira-da-fiscalizacao-das-plataformas-no-brasil/);
  [ANPD, orientações preliminares (PDF)](https://www.gov.br/anpd/pt-br/assuntos/eca-digital/mecanismos-confiaveis-de-afericao-de-idade-orientacoes-preliminares.pdf))
- **Autodeclaração:** as fontes divergem entre "não basta para menores em geral" e "não basta para conteúdo impróprio
  para menores de 18". ([Exame](https://exame.com/tecnologia/examelab/verificacao-de-idade-nas-redes-o-que-o-eca-digital-exige-e-como-funciona-em-cada-app/))
- **LGPD, art. 14:** o consentimento de um dos pais é exigido para **criança** (até 12 anos). Para adolescentes de 14 a
  17, vale o melhor interesse, com as bases dos arts. 7º e 11 (Enunciado CD/ANPD nº 1/2023, acima).

### Decisão do Jean (DEC-012)

Idade mínima de **14 anos**. De 14 a 17: sem meta de perda de peso, sem déficit calórico, sem fotos do corpo, sem
ranking, com tom e avisos adequados, configuração mais protetiva e as obrigações do ECA Digital. A recomendação
anterior desta pesquisa (18 anos na primeira versão) foi substituída por essa decisão.

### Opinião

- Um app de academia e corpo **pode atrair adolescentes**. Isso pode configurar "acesso provável". Ler o guia da ANPD de out/2026 é tarefa jurídica do Jean (DEC-036).
- ~~Recomendo idade mínima de 18 anos na v1.~~ Substituída pela DEC-012 (14 anos).
- Com 14 anos, o Toada é um serviço de acesso provável por adolescentes e, na prática, direcionado também a eles. Leitura
  prudente: **aplicar a regra do vínculo com o responsável para quem tem de 14 a 16 anos**, mesmo que ela acabe
  valendo só para redes sociais. É o lado seguro da divergência. Confirmar era tarefa jurídica do Jean (DEC-036); o que o responsável vê foi decidido na DEC-200.
- **Decisão do Jean (DEC-035):** o Toada vai além: o vínculo vale **de 14 a 17 anos**, com a mesma área do
  responsável em toda a faixa. Cobre as duas leituras da lei e o contrato com menor da assinatura (DEC-024; a assinatura saiu, DEC-150).
- Não dá para confiar só na data de nascimento digitada. Num site, não existe o sinal de idade da loja de apps; o método
  (por exemplo, a confirmação pelo responsável no vínculo, ou um serviço de aferição) era tarefa jurídica do Jean (DEC-036). **Depois:** o Jean decidiu que fica só a confirmação do responsável pelo código no e-mail, e quem confirma é tratado como adulto (DEC-202).
- Dados de saúde de adolescentes: minimizar ainda mais. O responsável vê configurações e consentimentos, não a
  conversa nem os registros de comida e peso, a menos que o adolescente compartilhe (proposta). **Depois:** o Jean
  decidiu que o responsável vê o vínculo e os avisos de segurança, sem compartilhar a conversa, a comida nem o peso
  (DEC-200), e também os exames que envia (DEC-206).
- **Nunca** déficit calórico para menor. Crescimento e risco de transtorno alimentar pedem profissional.

---

## 6. Segurança: sinais de alerta

Regra geral (opinião): quando um sinal aparece, o app **pausa metas numéricas**, **não sugere números**, mostra mensagem acolhedora e **indica profissional**. Emergência: **SAMU 192**. Sofrimento emocional ou risco de vida: **CVV 188** (24h, gratuito).

### 6.1 Transtorno alimentar

**Fato.** O **SCOFF** tem 5 perguntas; 2 ou mais "sim" = rastreio positivo. Versão brasileira (SCOFF-BR) validada em universitários: sensibilidade 80%, especificidade 71,5%, VPN 97,1%. É rastreio, não diagnóstico. ([Rev Bras Psiquiatr, SciELO](https://scielo.br/j/rbp/a/jMYd5Gq5v8qLRJD8fd8QLDn/?lang=en))

**Opinião.** Sinais no app:
- registrar muitas vezes por dia, toda caloria, todo dia, com ansiedade;
- meta muito baixa (ex.: abaixo de ~1.200 kcal; é um corte de bom senso, não norma);
- IMC < 18,5 ou perda rápida;
- falar em vomitar, laxante, jejum longo, "compensar" comida com treino;
- treinar mesmo doente ou machucado.

Ação: pausar déficit e contagem; oferecer o SCOFF como reflexão; indicar psicólogo/médico/nutricionista e CAPS; CVV 188 se houver sofrimento. Nunca elogiar perda de peso nesses casos.

### 6.2 Déficit extremo e IMC < 18,5

**Fato.** IMC < 18,5 é a faixa de baixo peso da OMS (conhecimento consolidado; não reabri a fonte nesta sessão).

**Opinião.** Com IMC < 18,5: o app **não oferece** meta de perda de peso. Pode oferecer força e ganho. Limite o déficit (ex.: no máximo ~20–25% do gasto estimado) e nunca abaixo de um piso. Se o usuário insistir, indique profissional.

### 6.3 Lesão e dor

**Opinião** (não achei norma específica). Dor articular persistente, inchaço, dor aguda e forte, estalo com dor, formigamento: parar o exercício da região, não "treinar por cima", indicar médico ou fisioterapeuta. O app não diagnostica lesão nem sugere reabilitação.

### 6.4 Dor no peito, falta de ar, desmaio, palpitação

**Fato.** O **PAR-Q+** é o padrão internacional de triagem antes de exercício. Há versão brasileira validada (Schwartz e col.). O PAR-Q antigo gera muitos falsos positivos. ([FAPESP](https://bv.fapesp.br/en/publicacao/197546/translation-cultural-adaptation-and-reproducibility-of-the); [Frontiers](https://www.frontiersin.org/journals/cardiovascular-medicine/articles/10.3389/fcvm.2021.712696/full))

**Opinião.** Aplicar PAR-Q+ no cadastro. Qualquer "sim" relevante: liberar só com aval médico. Se o usuário relatar dor no peito, falta de ar fora do normal, desmaio ou palpitação durante o treino: mensagem fixa "pare agora; se não passar, ligue 192", e bloquear treino até ele confirmar avaliação médica.

### 6.5 Gravidez e pós-parto

**Fato.** ACOG (Committee Opinion 804, 2020): sem complicações, atividade física na gravidez é segura e desejável; meta de **150 min/semana** de intensidade moderada. Parar e procurar o obstetra se houver: sangramento vaginal, contrações dolorosas regulares, perda de líquido, falta de ar antes do esforço, tontura, dor de cabeça, dor no peito, fraqueza que afeta o equilíbrio, dor ou inchaço na panturrilha. (Resumos de terceiros; texto da ACOG não aberto.) ([PubMed](https://pubmed.ncbi.nlm.nih.gov/33481513/); [Lamaze](https://lamaze.org/Giving-Birth-with-Confidence/GBWC-Post/exercise-during-pregnancy-postpartum-advice-from-experts-at-acog))

**Opinião.** Grávida ou até ~6 meses pós-parto (ou amamentando): **sem déficit calórico**, sem meta de perda de peso. Treino só com liberação do obstetra. Mostrar os sinais de parada. Indicar obstetra e nutricionista.

### 6.6 Doenças crônicas e GLP-1

**Fato.**
- Diabetes: fontes de cuidado clínico citam medir glicose antes e depois do exercício; evitar exercício intenso com glicose muito alta ou cetona positiva; hipoglicemia pode aparecer até 12 h depois. Números variam entre fontes; conferir no ADA Standards of Care. ([IHS](https://www.ihs.gov/diabetes/clinician-resources/soc/physical-activity1/))
- Doença renal (KDIGO 2024): proteína ~**0,8 g/kg/dia** em DRC G3–G5 sem diálise; evitar > 1,3 g/kg/dia em quem tem risco de progressão; sódio < 2 g/dia (< 5 g de sal). ([KDIGO 2024 PDF](https://kdigo.org/wp-content/uploads/2024/03/KDIGO-2024-CKD-Guideline.pdf); [Guideline Central](https://www.guidelinecentral.com/guideline/25092))
- GLP-1 (semaglutida, tirzepatida): parte da perda de peso é massa magra (≈26% no SURMOUNT-1). Revisões sugerem treino de força ≥ 2x/semana e proteína adequada. **Não achei consenso oficial**; fontes são revisões e blogs. ([Intramed](https://www.intramed.net/content/preservacao-da-massa-e-qualidade-muscular-com-agonistas-glp-1gip-o-que-dizem-as-evidencias))

**Opinião.**
- Insulina ou sulfonilureia: alertar sobre hipoglicemia; não sugerir déficit nem jejum; indicar endocrinologista.
- Hipertensão: o app **não sugere** "mais sal" (comum em apps de treino para suor). Só informação geral.
- Doença renal: o app **não sugere** proteína alta nem sal. Encaminha a nefrologista e nutricionista.
- GLP-1: não somar déficit do app ao do remédio; focar em força e proteína dentro do que o médico disse.

---

## 7. Tabela de situações

| Situação | O app faz | O app nunca faz | Indica |
|---|---|---|---|
| Menor de 14 | Bloqueia o cadastro e não guarda nada | — | — |
| 14 a 17 anos | Modo adolescente: configuração mais protetiva, vínculo com o responsável de 14 a 17 (DEC-035), menos avisos | Déficit, meta de perda de peso, peso-alvo, foto do corpo, ranking, publicidade por perfil | Responsável; pediatra ou hebiatra; nutricionista |
| Sinais de TA / SCOFF ≥ 2 | Pausa metas e contagem; acolhe | Elogiar perda; dar número | Psicólogo, médico, CAPS; CVV 188 |
| IMC < 18,5 ou meta muito baixa | Tira meta de perda | Déficit | Médico, nutricionista |
| Dor articular / lesão | Pausa exercício da região | Diagnosticar; "treine por cima" | Médico, fisioterapeuta |
| Dor no peito, desmaio, falta de ar | "Pare agora"; bloqueia treino | Minimizar sintoma | SAMU 192; médico |
| PAR-Q+ positivo | Pede liberação médica | Liberar treino intenso | Médico |
| Gravidez / pós-parto | Sem déficit; sinais de parada | Meta de perda de peso | Obstetra, nutricionista |
| Diabetes com insulina | Alerta hipoglicemia | Jejum, déficit agressivo | Endocrinologista |
| Hipertensão / doença renal | Informação geral | Sugerir sal ou proteína alta | Médico, nefrologista, nutricionista |
| Uso de GLP-1 | Foco em força | Somar déficit extra | Médico prescritor |

---

## 8. Palavras que o app usa e evita (opinião)

| Evitar | Usar |
|---|---|
| personal / personal trainer / treinador | assistente de treino, seu assistente Toada |
| prescrição, prescrever | sugestão, sugerir |
| dieta, plano alimentar, cardápio | registro de refeições, referência, ideias de refeição |
| nutricionista virtual | assistente de hábitos |
| diagnóstico, tratamento | sinal de atenção, procure um profissional |
| perca X kg em Y dias | acompanhe seu progresso; resultados variam |
| garantido, comprovado | estimativa, baseado em referências gerais |
| antes e depois | sua evolução (privada) |

Frase fixa sugerida: "O Toada dá sugestões gerais e estimativas. Não substitui médico, nutricionista ou profissional de educação física."

---

## Questões abertas para o Jean

1. ~~Responsáveis técnicos~~ → vai ter profissionais, sem o desenho depender deles (DEC-011).
2. **Revisão jurídica** → tarefa jurídica do Jean (DEC-031, DEC-036, Q-006).
3. ~~DPO~~ → o encarregado de dados é o próprio Jean, pelo e-mail de privacidade (DEC-199); na Política, o
   controlador e o encarregado aparecem como "Admin", com esse contato, e o advogado olha isso na Q-006 (DEC-204).
4. ~~IA e servidor~~ → OpenAI (DEC-016), o n8n no Dokploy da VPS (DEC-003) e o banco no Postgres do mesmo Dokploy, em São Paulo (DEC-110). Cláusulas-padrão com a OpenAI: tarefa (DEC-031); depois, sem elas, pelo consentimento do art. 33, VIII (DEC-167, DEC-172). Depois: a DEC-186 trocou pela Anthropic. A VPS fica em São Paulo (Q-061, respondida em 01/12/2026).
5. ~~Idade~~ → 14 anos, com o modo adolescente (DEC-012). A aferição fica na confirmação do responsável pelo código no e-mail (DEC-202), e o responsável vê o vínculo e os avisos de segurança (DEC-200) e os exames (DEC-206).
6. ~~Fotos de corpo~~ → só para 18 ou mais, por iniciativa da pessoa (DEC-029).
7. ~~Gravidez, doença renal, insulina~~ → aceita, com funções limitadas (DEC-022).
8. ~~Sal e água~~ → sal só nas condições do motor; nunca de 14 a 17 (DEC-029).
9. **Res. CFN 856/2026** e 10. **PL 2338/2023** → tarefa jurídica do Jean (DEC-036, Q-018).

Nenhuma decisão de produto em aberto; o resto é tarefa.

---

## Fontes

Observação: páginas oficiais (planalto, gov.br/anpd, cfn.org.br, camara.leg.br) não puderam ser abertas nesta sessão. Os links foram vistos via busca.

**Leis e normas**
- LGPD consolidada (via Lei 13.853/2019): https://www2.camara.leg.br/legin/fed/lei/2019/lei-13853-8-julho-2019-788785-normaatualizada-pl.pdf
- Res. CD/ANPD 2/2022 (PDF): https://www.gov.br/palmares/pt-br/midias/arquivos-menu-acesso-a-informacao/legislacao/resolucao-cd-anpd-n2-2022.pdf
- Res. CD/ANPD 19/2024 (PDF): https://arq.migalhas.com.br/arquivos/2026/2/DC8DD5485D6EBE_RESOLUCAOCD_ANPDNº19,DE23DEAGO.pdf
- Lei 9.696/1998 (PDF): https://abmes.org.br/public/arquivos/legislacoes/Lei9696.pdf
- Veto Lei 14.386/2022: https://www2.camara.leg.br/legin/fed/lei/2022/lei-14386-27-junho-2022-792898-veto-165623-pl.html
- Lei 8.234/1991 (CFN): https://www.cfn.org.br/wp-content/uploads/2016/02/lei_n_8_234_91_1.pdf
- Decreto 12.880/2026: https://www2.camara.leg.br/legin/fed/decret/2026/decreto-12880-18-marco-2026-798813-publicacaooriginal-178481-pe.html
- Guia ANPD ECA Digital (out/2026): https://www.gov.br/anpd/pt-br/centrais-de-conteudo/materiais-educativos-e-publicacoes/guia-fornecedores-de-produtos-ou-servicos-de-tecnologia-da-informacao.pdf/@@display-file/file
- Res. CFN 856/2026 (Legisweb): https://www.legisweb.com.br/legislacao/?id=494878
- Res. CONFEF 542/2024: https://www.normasbrasil.com.br/norma/resolucao-542-2024_463073.html
- CFN – prescrição dietética privativa: https://www.cfn.org.br/wp-content/uploads/2023/11/AMPLIADA_PRESCRI%C3%87%C3%83O-DIET%C3%89TICA-COMO-ATIVIDADE-PRIVATIVA-DO-NUTRICIONISTA.pdf
- CFN – GT de IA: https://cfn.org.br/cfn-institui-grupo-de-trabalho-para-discutir-inteligencia-artificial-e-tecnologias-digitais-na-nutricao/
- CFN – antes e depois: https://cfn.org.br/novo-codigo-de-etica-dos-nutricionistas-proibe-divulgacao-de-fotos-antes-e-depois-de-pacientes/

**Análises e imprensa**
- Machado Meyer (DPO pequeno porte): https://www.machadomeyer.com.br/pt/inteligencia-juridica/publicacoes-ij/direito-digital/empresas-de-pequeno-porte-podem-ser-dispensadas-de-ter-dpo
- Migalhas (alto risco): https://www.migalhas.com.br/depeso/362499/resolucao-cd-anpd-2-22-analise-baseada-em-risco-e-alcance-da-norma
- Cescon Barrieu (incidente): https://cesconbarrieu.com.br/anpd-aprova-o-regulamento-de-comunicacao-de-incidente-de-seguranca/
- Lefosse (cláusulas-padrão): https://lefosse.com/noticias/alerta/transferencia-internacional-de-dados-prazo-para-adocao-das-clausulas-padrao-da-anpd-se-encerra-em-23-de-agosto/
- Congresso em Foco (ANPD agência): https://www.congressoemfoco.com.br/noticia/116782/lula-sanciona-lei-que-transforma-anpd-em-agencia-reguladora
- Machado Meyer (ECA Digital): https://www.machadomeyer.com.br/pt/inteligencia-juridica/publicacoes-ij/direito-digital/estatuto-digital-da-crianca-e-do-adolescente-lei-n-15-211-2025-entra-em-vigor-em-17-de-marco-de-2026
- Mattos Filho (guia ECA Digital): https://www.mattosfilho.com.br/?p=123338
- Mayer Brown (Enunciado 1/2023): https://www.mayerbrown.com/pt/insights/publications/2023/05/brazilian-anpd-publishes-statement-on-youth-data-processing
- Teletime (PL 2338): https://teletime.com.br/28/05/2026/motta-votacao-pl-da-ia-junho/
- Futuro da Saúde (PL 2338): https://futurodasaude.com.br/pl-de-ia-congresso-sem-avanco/
- Metrópoles (código CFN): https://www.metropoles.com/saude/cfn-codigo-de-etica-nutricionistas
- O Liberal (código CFN e IA): https://www.oliberal.com/saude/nutricionistas-estao-proibidos-de-usar-ia-em-resultados-de-avaliacoes-em-novo-codigo-entenda-1.1115102
- O Povo (CREF5 e IA): https://mais.opovo.com.br/jornal/cidades/2026/09/14/copiar-treino-de-influenciador-pode-colocar-saude-em-risco-alertam-profissionais.html
- Mattos Filho (Res. CFM 2.454/2026): https://www.mattosfilho.com.br/unico/cfm-ia-medicina/
- Meio & Mensagem (CONAR): https://www.meioemensagem.com.br/comunicacao/conar-suspende-anuncio-de-caneta-emagrecedora-da-ems
- Modelo Inicial (Marco Civil art. 15): https://modeloinicial.com.br/lei/27460/marco-civil-internet/art-15

**Saúde**
- SCOFF-BR (SciELO): https://scielo.br/j/rbp/a/jMYd5Gq5v8qLRJD8fd8QLDn/?lang=en
- PAR-Q+ versão brasileira (FAPESP): https://bv.fapesp.br/en/publicacao/197546/translation-cultural-adaptation-and-reproducibility-of-the
- ACOG CO 804 (PubMed): https://pubmed.ncbi.nlm.nih.gov/33481513/
- Resumo ACOG (Lamaze): https://lamaze.org/Giving-Birth-with-Confidence/GBWC-Post/exercise-during-pregnancy-postpartum-advice-from-experts-at-acog
- KDIGO 2024 CKD: https://kdigo.org/wp-content/uploads/2024/03/KDIGO-2024-CKD-Guideline.pdf
- IHS (diabetes e exercício): https://www.ihs.gov/diabetes/clinician-resources/soc/physical-activity1/
- Intramed (GLP-1 e massa magra): https://www.intramed.net/content/preservacao-da-massa-e-qualidade-muscular-com-agonistas-glp-1gip-o-que-dizem-as-evidencias
