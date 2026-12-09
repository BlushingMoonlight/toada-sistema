# SQL

O banco (o banco `toada` do Postgres do projeto no Dokploy, DEC-110), em arquivos numerados `NNN_assunto.sql` (`001_sistema.sql`). As tabelas do
app ficam no esquema `toada`, nunca no `public` (DEC-104, DEC-110). O usuário do n8n é o dono do banco e do esquema e
aplica os arquivos pelo workflow 00 (DEC-110).

- Sempre o próximo número livre.
- **Um arquivo aplicado nunca é editado.** Para corrigir, crie outro.
- Cada arquivo começa com um cabeçalho: o que é, quem usa, se pode rodar de novo. Use `IF NOT EXISTS` e um comentário
  por coluna.
- Os dois primeiros comandos são `SET LOCAL lock_timeout = '5s';` e `SET LOCAL statement_timeout = '60s';`: o arquivo
  falha rápido em vez de travar o banco.
- Sem `BEGIN`/`COMMIT`: o arquivo inteiro já roda numa transação (a Action tira os que sobrarem).
- Nada de `$1`, `$2`... fora de um corpo de função com nome nos parâmetros: o arquivo roda pelo `EXECUTE` da
  `toada.aplicar_sql`, que não recebe parâmetros. Use `$fn$` para o corpo das funções.
- Dados de saúde são sensíveis: veja o `CLAUDE.md`.

## Como um arquivo chega ao banco (DEC-005, DEC-106)

```mermaid
flowchart LR
    M["Merge na main<br/>com sql/ novo"] --> A["Action: Publicar no banco e no n8n"]
    A -->|"o token e a prova do GitHub"| W["Workflow 00<br/>Aplicar SQL (GitHub)"]
    W --> F["toada.aplicar_sql<br/>uma transação, uma vez só"]
    F --> T[("toada.sql_aplicados")]
```

1. No Merge, a Action manda ao 00, em ordem, cada arquivo que ainda não está em `toada.sql_aplicados`, com o resumo
   (SHA-256) do texto.
2. O 00 confere o token (a credencial "Token do deploy (GitHub)") e a prova do GitHub (OIDC) de que o pedido vem da
   Action na `main`, e chama `toada.aplicar_sql`: o arquivo roda inteiro ou nada, e fica anotado.
3. Arquivo já aplicado não roda de novo. Se ele mudou depois de aplicado, a Action avisa (amarelo) e não roda.
4. O limite de tempo de cada arquivo é de 60 segundos (o `SET LOCAL statement_timeout` do nó "Aplicar no banco" do 00);
   o `lock_timeout` do próprio arquivo também vale.

**O primeiro arquivo (DEC-107):** o `001_sistema.sql` cria a própria `toada.aplicar_sql`. Enquanto ela não existe, o
00 aceita só o `001_sistema.sql`: primeiro cria só a `toada.sql_aplicados` e a `toada.aplicar_sql`, com o mesmo texto
deste arquivo (nó "Criar o aplicador"; o `scripts/conferir_n8n.mjs` confere que o texto é igual), e depois manda o 001
por ela, como todos os outros. O 001 pode rodar de novo sem estragar nada. Se o 001 falhar, a `sql_aplicados` (vazia)
e a `aplicar_sql` podem ficar no banco: é esperado, e a próxima publicação manda o 001 de novo pela `aplicar_sql`.

**O SQL nunca vai dentro do texto da consulta por expressão** (DEC-107): o nó Postgres do n8n troca a expressão pelo
valor com o `String.replace` do JavaScript, e um `$'` do SQL (o fim de uma regex, por exemplo) some. O SQL vai sempre
como parâmetro (`$1`, `$2`... nas "Query Parameters"), e o conferidor barra consulta montada por expressão.

## Passo zero: o usuário, o banco e o esquema (fora dos `sql/`, DEC-110)

O workflow 00 precisa de um usuário para entrar no banco antes de existir qualquer arquivo aplicado. Por isso o usuário
`toada_n8n`, o banco `toada` e o esquema `toada` são criados à mão, uma vez, pelo Jean, no terminal do contêiner do
Postgres do projeto **toada** no Dokploy, com o usuário do próprio modelo "n8n with Postgres". O SQL e o passo a passo
estão em [`docs/fase3/plano.md`](../docs/fase3/plano.md), passo 2.2; a senha fica só na credencial "Banco do Toada" do
n8n e no Bitwarden do Jean.

O resultado: o `toada_n8n` sem superusuário, dono do banco `toada` e do esquema `toada`, com o `search_path`
`toada, public`; ninguém além dele no banco `toada`, e ninguém além do dono no banco do n8n; o Postgres sem porta
pública e sem Adminer. Os papéis `anon` e `authenticated`, sem entrada e sem permissão, existem só porque o
`001_sistema.sql` (escrito quando o banco era o Supabase, de 30/11 a 01/12/2026) tira permissões deles e não pode ser
editado.

O n8n entra pela rede interna do Docker: o nome interno do serviço do Postgres, porta 5432, banco `toada`, sem SSL.

## Os arquivos

| Arquivo | O que cria |
| --- | --- |
| [001_sistema.sql](001_sistema.sql) | `sql_aplicados`, `estado_workflows`, `falhas`, `textos_fixos` e as funções dos workflows 00 a 03 (`aplicar_sql`, `registrar_falha`, `marcar_rodada`, `limpeza_diaria`, `porteiro`) |
| [002_falha_webcrypto_resolvida.sql](002_falha_webcrypto_resolvida.sql) | Nenhuma tabela: marca como resolvida a falha "prova_nao_conferida:sem_webcrypto" do primeiro deploy (DEC-108) |
| [003_base_tecnica.sql](003_base_tecnica.sql) | `protocolos`, `trechos_protocolo` (com a busca em português) e `exercicios`; as vistas `protocolos_vigentes` e `exercicios_vigentes` (só o aprovado vale) e a `publicar_conhecimento`, que o workflow 04 chama (DEC-124) |
| [004_conta.sql](004_conta.sql) | `pessoas`, `responsaveis`, `vinculos`, `afericoes_idade`, `codigos_entrada`, `sessoes`, `consentimentos` (com a vista `consentimentos_atuais`) e `exclusoes`; a `faixa_etaria`, o porteiro que confere a sessão e a limpeza da conta (DEC-125) |
| [005_entrar.sql](005_entrar.sql) | Nenhuma tabela: as funções do workflow 10 (`pedir_codigo`, `desfazer_codigo`, `conferir_codigo`, `entrar`, `sair`) e os limites do código (DEC-126) |
| [006_limite_ip.sql](006_limite_ip.sql) | `tentativas_ip` e `segredo_ip`; a `conferir_ip`, o limite de pedidos de código por rede, que o workflow 10 chama antes da `pedir_codigo`; a `limpeza_diaria` apaga as tentativas depois de 24 horas (DEC-129) |
| [007_corpo_saude_objetivos.sql](007_corpo_saude_objetivos.sql) | `corpo`, `pesagens`, `saude`, `objetivos`, `experiencias` e `historico_perfil` (como cada parte era antes de mudar), e a coluna `rotina_trabalho` da `pessoas`: o que o começo grava; as funções do workflow 11 (`salvar_perfil`, `ver_perfil`, `apagar_perfil`), a `restricoes` (o que o motor nunca propõe para a pessoa) e o modo de 14 a 17 anos nos gatilhos (`exigir_adulto`). Tudo apaga em cascata com a conta (DEC-130) |
| [008_restricoes_como_o_app.sql](008_restricoes_como_o_app.sql) | Nenhuma tabela: a `restricoes` nova, igual ao motor do app; o problema no coração (mesmo com a liberação médica), o remédio para emagrecer e o IMC abaixo de 18,5 tiram o déficit (DEC-134) |
| [009_privacidade.sql](009_privacidade.sql) | As colunas `hash_desfazer` e `estado_antes` da `exclusoes`; as funções dos workflows 12 a 14: `mudar_consentimento` e `meus_consentimentos`, `meus_dados` (o arquivo com tudo o que o Toada guarda da pessoa), `pedir_exclusao`, `encerrar_sessoes` e `desfazer_exclusao` (DEC-135) |
| [010_responsavel.sql](010_responsavel.sql) | As colunas `nome_convite`, `convites_dia` e `convites_no_dia` da `vinculos` e as contas `responsavel_convite` e `responsavel_entrar` no limite da rede (`conferir_ip`); as funções da primeira metade do workflow 15: `convidar_responsavel`, `convite_nao_saiu`, `meu_responsavel`, `pedir_codigo_responsavel`, `entrar_responsavel`, `area_responsavel` e `confirmar_vinculo`, com a `idade`, a `email_mascarado` e a `primeiro_nome`; a `limpeza_diaria` passa a encerrar o vínculo aos 18, e o `meus_dados`, a levar o nome do convite (DEC-137) |
| [011_responsavel_ajustes.sql](011_responsavel_ajustes.sql) | `tempo_uso` e as colunas dos 90 dias sem responsável da `pessoas`; as funções do resto do workflow 15 (R3 a R5: os ajustes, as permissões, encerrar e excluir, o tempo de uso), o e-mail novo do "Desfazer" (workflow 14), os avisos dos 90 dias (workflow 02) e a `limpeza_diaria` com as contas 90 dias sem responsável (DEC-143) |
| [012_responsavel_respostas.sql](012_responsavel_respostas.sql) | A coluna `aparelho` da `tempo_uso` (a soma por aparelho) e as colunas da autorização do responsável na `vinculos`; a `adolescente_retirou`; a `confirmar_vinculo` e a `responsavel_pode_dar` novas (só o adolescente dá de novo o que ele retirou; o responsável dá de novo o que qualquer responsável retirou); a `limpeza_diaria` guarda o tempo de uso por 14 dias (DEC-145) |
| [013_admin_entrada.sql](013_admin_entrada.sql) | O `pgcrypto` (o bcrypt da senha) e as tabelas da entrada do administrador (`admin_acesso`, `admin_codigos`, `admin_lembrancas`, `admin_sessoes`, `admin_tentativas`, `admin_registro`); as funções do workflow 75 (entrar, o código, reenviar, a senha nova, sair e o porteiro do administrador), a `admin_definir_email` do workflow 00 (o segredo `ADMIN_EMAIL`) e a `limpeza_diaria` com o que é do administrador (DEC-146, DEC-147) |
| [014_acesso.sql](014_acesso.sql) | O pedido de acesso (DEC-150): as tabelas `pedidos_acesso` e `acesso_envios` e a coluna `aceito_em` da `pessoas`; as funções do workflow 16 (pedir, ver e confirmar o pedido, com o limite da rede), as do 76 (o Hoje, a lista, aceitar e recusar), a `pedir_codigo` só com e-mail aceito para a conta nova (`sem_acesso`), o gatilho que apaga o pedido quando a conta nasce e a `limpeza_diaria` com os prazos do pedido (24 horas, 90 dias e 30 dias) |
| [015_acesso_chave.sql](015_acesso_chave.sql) | A chave secreta do resumo do e-mail do pedido de acesso (`chave_acesso`, criada dentro do banco e que nunca sai dele) e a `acesso_resumo` com HMAC-SHA-256; troca uma vez os resumos antigos, sem apagar nada (DEC-156) |
| [016_admin_telas.sql](016_admin_telas.sql) | O resto da área do administrador (DEC-157): o estado `pausada` da conta, as tabelas `admin_chaves`, `uso_ia`, `precos_ia` e `dolar`, as duas portas do workflow 76 (`admin_tela` e `admin_acao`: o Hoje, Pessoas e a ficha, Custo de IA, Falhas, Segurança, Textos fixos e Sistema), a `anotar_uso_ia` (para os workflows que chamam a IA) e a `calcular_custo_ia` do workflow 77 |
| [017_amostras.sql](017_amostras.sql) | As Amostras dos protocolos (DEC-158): a tabela `amostras_plano` (os cenários de personas inventadas, os últimos 30 Merges), a `gravar_amostras` do workflow 78 e a `admin_protocolos` (as telas Protocolos e Protocolo) |
| [018_responsavel_aviso.sql](018_responsavel_aviso.sql) | O aviso ao responsável (DEC-160): a `admin_aviso_responsavel`, que dá ao workflow 76 os e-mails dos responsáveis com o vínculo confirmado de quem tem de 14 a 17, para o aviso da pausa e da volta, sem o motivo |
| [019_ia_fora_do_brasil.sql](019_ia_fora_do_brasil.sql) | A trava da IA fora do Brasil (DEC-167, DEC-172): o tipo de consentimento `ia_fora_do_brasil` e as funções `pode_ir_a_ia` (se pode e o motivo) e `exigir_ia` (o portão que para o workflow), sem as quais nada vai à IA (a Anthropic, DEC-186); de 14 a 17, com as duas autorizações. Testado pelo `testes/sql/ia_fora_do_brasil.sql` (Action "Testar o SQL") |
| [020_ia_14_a_17.sql](020_ia_14_a_17.sql) | A Dani abre de 14 a 17 com as duas autorizações (DEC-173): a `pode_ir_a_ia` de novo, sem o fechamento até a resposta à Q-222 |
| [021_metas.sql](021_metas.sql) | As metas (DEC-174): `metas_dia`, `metas_escolhidas` e `historico_metas`; a conta do Começo (`calcular_metas`, a mesma do app), os limites de "Mudar meta", as metas do dia, o PQ (`por_que`) e as metas nos meus dados e no apagar. O `testes/sql/metas.sql` e o `scripts/testar_metas.mjs` conferem |
| [022_seguranca.sql](022_seguranca.sql) | A cintura, as lesões, o histórico de peso e o alerta de segurança (DEC-175): `medidas`, `lesoes`, `historico_peso` e `alertas_seguranca`; a `restricoes` com o que cada alerta pausa; o perfil, os meus dados e o apagar com as tabelas novas. O `testes/sql/seguranca.sql` confere |
| [023_ia_fora_do_brasil_gravar.sql](023_ia_fora_do_brasil_gravar.sql) | A gravação da IA fora do Brasil (DEC-179): o passo 3b na `salvar_perfil`, dar e retirar em V10 (`mudar_consentimento`), a caixa própria do responsável na `confirmar_vinculo` (7 parâmetros) e em R3 (`mudar_consentimento_responsavel`, `responsavel_pode_dar`, `area_responsavel`), as duas trilhas (`ia_da_pessoa`, `ia_do_responsavel`) e a `meus_consentimentos` com as duas separadas. O `testes/sql/ia_fora_do_brasil_gravar.sql` confere |
| [024_personal_seguranca.sql](024_personal_seguranca.sql) | A conferência de segurança e a busca na base (DEC-180): os textos fixos 7.1 a 7.15 e 9.2 a 9.11 (só a 7.1 publicada) e as nove listas de palavras de risco, em rascunho, com a faixa na chave única; `textos_mostrados` e `eventos_seguranca` (sem pessoa); a origem `lista` no alerta; a 7.3 com a marca `[região]`; `texto_fixo`, `sinais_de_risco`, `conferir_proposta`, `conferir_seguranca` (workflow 21) e `buscar_base` (workflow 24); a tela Segurança da área do administrador, a lista dos Textos fixos com as faixas e o "Publicar" da faixa todas, que espera a de 14 a 17; os meus dados e o apagar com os textos mostrados. O `testes/sql/personal_seguranca.sql` confere |
| [025_personal_hoje.sql](025_personal_hoje.sql) | O Hoje no servidor, sem IA (DEC-181): a `hoje` (workflow 23) com o estado, o que espera a pessoa (os alertas por gravidade com o texto fixo da faixa, pela `hoje_alertas`, e depois a conta pausada ou aguardando o responsável), as metas da `metas_do_dia` sem os limites e sem gasto nem calorias de 14 a 17, na gestação e com transtorno alimentar, e a porta da Dani; a proposta, a mensagem do dia, o treino, o consumo e a água vazios até os PRs deles. O `testes/sql/personal_hoje.sql` confere |
| [026_comida_agua.sql](026_comida_agua.sql) | A comida e a água (DEC-182): as tabelas `alimentos` (com a busca sem acento e a lupa de sódio calculada), `medidas_caseiras`, `codigos_sem_produto` (para o 32, 7 dias), `refeicoes` (com o `id_local`), `itens_refeicao` (os números copiados), `registros_agua` e `preferencias_comida` (V4, com o `historico_perfil` na parte `comida`); o carboidrato e a gordura na `metas_dia`; a busca, os recentes, registrar, ver, mudar e apagar a refeição (workflow 30), a água do dia, registrar, mudar e apagar (workflow 33), o sal pela lupa e as preferências; sem calorias à vista, só a proteína; a `foto_ligada()` sempre falsa; recria a `metas_do_dia`, a `por_que`, a `meus_dados`, a `apagar_perfil` e a `limpeza_diaria` a partir da última versão de cada uma. O `testes/sql/comida.sql` confere |
| [027_alimentos.sql](027_alimentos.sql) | Só dados, **gerado** pelo `scripts/gerar_alimentos.mjs` a partir de `dados/alimentos/` (DEC-182): os 597 alimentos da TACO e 178 medidas caseiras do IBGE de 87 deles, com a família e as marcas; nunca editado à mão (o `--conferir` acusa) |
| [028_codigo_barras.sql](028_codigo_barras.sql) | O código de barras (DEC-184): a `consultas_off` (o teto de 60 perguntas por minuto ao Open Food Facts, sem pessoa), o código conferido pelo dígito verificador, a base própria primeiro (o produto do Open Food Facts vale 90 dias, o código sem produto 7), a resposta do Open Food Facts gravada como alimento com a porção do rótulo, e o produto com a porção sugerida e o crédito da ODbL (workflow 32). O `testes/sql/codigo_barras.sql` confere |
| [029_grupos_semana.sql](029_grupos_semana.sql) | Os grupos da semana (DEC-185): a `grupos_semana`, que conta nos 7 dias os dias com fonte de ferro, de cálcio e com feijão e as porções de frutas e verduras, contra os dias com registro, sem miligramas; as referências só de 18+; nada com o alerta de transtorno alimentar; os textos 9.3 e 9.4 uma vez; o sal da semana pela lupa (workflow 36). O `testes/sql/grupos_semana.sql` confere |
| [030_ia_claude.sql](030_ia_claude.sql) | A IA pelo Claude (DEC-186): os preços do Claude Sonnet 5.5 e do Haiku 5.5 na `precos_ia` (com a escrita no cache) no lugar dos do provedor anterior; na `uso_ia`, a leitura e a escrita no cache separadas; a `anotar_uso_ia` com os quatro números do `usage` da Anthropic; o custo com a escrita; o cache do mês em Custo de IA e o "Mudar preço" com a escrita (workflow 76; o 77 calcula o custo); de 14 a 17, a porta da IA fechada até a chave `ia_14_a_17` ligar, no PR do system prompt de segurança infantil da Anthropic (Q-250). O `testes/sql/ia_claude.sql` confere |
| [031_personal_conversa.sql](031_personal_conversa.sql) | A conversa e as propostas da Dani (DEC-188): as tabelas `mensagens`, `resumo_conversa`, `propostas`, `ia_config` (os modelos e os números da conversa), `ia_estado` e `ensaio_cenarios`; as instruções e os textos fixos da Dani em rascunho (o tipo `instrucoes` em Textos fixos, J8); o pedido ao Claude pronto, com o portão e as duas marcas do cache (workflow 20); a conferência da resposta; as propostas em passos fixos (J3, workflow 22); a falha e a recusa; o resumo; o ensaio só com cenários inventados (workflow 79); a `pode_ir_a_ia` de novo, sem o texto da versão 1 da IA fora do Brasil (Q-251); o Hoje com a proposta e a Dani fora do ar, e os meus dados e o apagar com a conversa (J11). O `testes/sql/personal_conversa.sql` confere |
| [032_comida_foto.sql](032_comida_foto.sql) | A foto da refeição pela visão do Claude (DEC-190): a chave `foto_prato`, as instruções da foto em rascunho (adulto e 14 a 17, J8), a `pode_foto` (a credencial, as instruções publicadas, a porta da IA, o consentimento das fotos e, de 14 a 17, a autorização do responsável), o pedido pronto com a lista da TACO e o cache (workflow 31), a conferência de cada item pela base, a refeição salva com a origem foto e a confiança baixa, e o ensaio da foto (workflow 79). O `testes/sql/comida_foto.sql` confere |
| [033_metas_e_refeicao.sql](033_metas_e_refeicao.sql) | O /metas e o "Mudar meta" sem as chaves das calorias de 14 a 17, na gestação e com transtorno alimentar, e o "Mudar refeição" com a trava da pessoa antes da refeição, como o registrar (DEC-191). O `testes/sql/metas_e_refeicao.sql` confere |
| [034_publicar_textos_dani.sql](034_publicar_textos_dani.sql) | A publicação dos 4 textos fixos da Dani (`dani.volta_logo`, `dani.nao_consegui`, `dani.nao_posso` e `dani.onde_doi`), aprovados pelo Jean em 09/12/2026, com o registro de quem aprovou e quando; só publica o texto exato aprovado, e as instruções seguem em rascunho (DEC-194). O `testes/sql/publicar_textos_dani.sql` confere. |
| [035_instrucoes_sem_calorias.sql](035_instrucoes_sem_calorias.sql) | As instruções da Dani em rascunho, de adulto e de 14 a 17, com a regra das calorias para quem não as vê: sem número, sem acréscimo, sem faixa e sem a palavra, nem para recusar, e o que dizer no lugar (DEC-197). O `testes/sql/instrucoes_sem_calorias.sql` confere. |
| [036_publicar_instrucoes_adulto.sql](036_publicar_instrucoes_adulto.sql) | A publicação das instruções de adulto da Dani (`dani.instrucoes`) e do resumo (`dani.resumo`), aprovadas pelo Jean em 09/12/2026 depois do 3º ensaio, com o registro de quem aprovou e quando; só publica o rascunho com o md5 do texto aprovado, e as de 14 a 17 e as da foto seguem em rascunho (DEC-197). O `testes/sql/publicar_instrucoes_adulto.sql` confere. |
| [041_dani_reenvio.sql](041_dani_reenvio.sql) | O "Tentar de novo" da conversa sem mensagem em dobro (DEC-210): a coluna `id_local` em `mensagens` (única por pessoa, só na mensagem da pessoa); a `reenvio_dani` (o 20 devolve a resposta já gravada, sem a IA), a `id_local_dani`, a `respostas_da_mensagem` e a `tem_mensagem_depois` (só a última mensagem da pessoa é respondida; o reenvio de uma mais antiga sem resposta volta com `reenvio_antigo`); a `pedido_dani` e a `gravar_conversa` de novo, que no reenvio aproveitam a mensagem gravada, sem gravar outra nem contar de novo no teto do dia. O `testes/sql/dani_reenvio.sql` confere. |
| [042_publicar_seguranca.sql](042_publicar_seguranca.sql) | A publicação da seção 7 do `voz.md`, aprovada pelo Jean em 09/12/2026: as mensagens fixas 7.2 a 7.15 (a 7.1 já estava publicada) e as 9 listas de palavras de risco, com as palavras novas no sofrimento e no transtorno alimentar, com o registro de quem aprovou e quando; só publica o rascunho com o texto aprovado (DEC-215). O `testes/sql/publicar_seguranca.sql` confere. |
| [043_avisos.sql](043_avisos.sql) | Os avisos (DEC-212): as tabelas `vapid` (a chave VAPID sorteada no banco), `inscricoes_push`, `preferencias_avisos` e `avisos_enviados`; as funções dos workflows 50 a 52 (o estado e o "Salvar" de V8, inscrever e desinscrever, a agenda com o silêncio, o limite e a água, anotar os envios) e a `meus_dados` com os avisos |
O rascunho das outras tabelas está em `docs/fluxo/arquitetura.md`. A ordem dos próximos está no `docs/fase3/plano.md`
("A entrega 1 em PRs", DEC-123): depois do `023_ia_fora_do_brasil_gravar` (a gravação da IA fora do Brasil, DEC-179), do `024_personal_seguranca` (a segurança e a base, DEC-180) do `025_personal_hoje` (o Hoje, DEC-181) do `026_comida_agua` com o `027_alimentos` (a comida e a água, DEC-182) do `028_codigo_barras` (o código de barras, DEC-184) do `029_grupos_semana` (os grupos da semana, DEC-185) do `030_ia_claude` (a IA pelo Claude, DEC-186) do `031_personal_conversa` (a conversa e as propostas, DEC-188), do `032_comida_foto` (a foto da refeição, DEC-190), do `033_metas_e_refeicao` (o /metas sem as calorias e a trava do "Mudar refeição", DEC-191), do `034_publicar_textos_dani` (os 4 textos fixos da Dani publicados, DEC-194), do `035_instrucoes_sem_calorias` (as instruções sem calorias, DEC-197) do `036_publicar_instrucoes_adulto` (as instruções de adulto publicadas, DEC-197), do `041_dani_reenvio` (o "Tentar de novo" sem mensagem em dobro, DEC-210) e do `042_publicar_seguranca` (a seção 7 do `voz.md` publicada, DEC-215), o resto do grupo 4, com o próximo número livre. A `004_conta.sql` trocou a
`toada.porteiro` pela que confere a sessão e acrescentou à `toada.limpeza_diaria` os códigos, as sessões e as contas
excluídas; cada grupo seguinte acrescenta a sua regra com um `CREATE OR REPLACE` que mantém as anteriores.
