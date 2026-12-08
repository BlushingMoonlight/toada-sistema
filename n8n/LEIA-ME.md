# n8n

Os workflows do n8n, um arquivo por workflow (`id`, `name`, `active`, `nodes`, `connections`, `settings`).

- Nome do workflow: `NN - Área - Nome`. O arquivo tem o mesmo nome (`10 - Conta - Entrar.json`).
- Nós em português, começando pelo que fazem ("Ler perfil", "Calcular metas").
- Nos textos, cite o workflow pelo número ("o workflow 20").
- As faixas de número por área estão em `docs/fluxo/arquitetura.md` (DEC-030).
- Nenhum token, senha ou dado de usuário nos arquivos. As credenciais entram pelo nome e pelo id de `scripts/credenciais.json`, nunca o valor, e só no serviço de cada uma (DEC-163).
- **Em todo workflow:** "não guardar execuções que dão certo" (`saveDataSuccessExecution: none`), o fuso de Brasília,
  o 01 como workflow de erro (menos no próprio 01) e nunca "Available in MCP" (`availableInMCP: false`).
- **A regra fica no banco** (DEC-106): o workflow chama uma função do esquema `toada` e devolve o resultado.
- **Referência pelo nome:** o workflow de erro se escreve `"errorWorkflow": "nome:01 - Sistema - Falhas"`, e um
  sub-workflow, `"nome:NN - Área - Nome"` no `workflowId`. Na publicação, o nome vira o código do n8n.

## Como entra no n8n (DEC-005)

- **Publicar:** no Merge que muda `n8n/` ou `sql/`, a Action "Publicar no banco e no n8n" publica os workflows
  que faltam ou estão diferentes no n8n, pela API: primeiro o 00 e o 01, depois os SQL novos pelo 00, depois o resto. Ela
  compara cada arquivo com o que está de fato no n8n (DEC-108), então o que ficou para trás numa publicação que falhou
  entra na próxima. Por último, manda `conhecimento/` ao 04 (também no Merge que só muda `conhecimento/`). "Run workflow" com "Publicar TODOS" publica todos. Enquanto a publicação mais nova estiver vermelha (ou
  uma ainda rodando), a cópia diária para e não grava por cima; a vermelha antiga que uma verde depois cobriu não para
  mais, menos a que tirou um parâmetro ou uma configuração de um workflow, mudou o nome dele ou renomeou o arquivo, que a
  verde não vê (DEC-127).
- **Code node e o `crypto`:** o n8n do Toada tem `NODE_FUNCTION_ALLOW_BUILTIN=crypto` (DEC-108): os Code nodes podem
  usar `require('crypto')`, e nenhum outro módulo do Node. Biblioteca de fora não entra.
- **Copiar:** a Action "Cópia diária do n8n" grava os workflows do n8n aqui, num commit `[backup]` na `main`. Antes de
  editar um workflow, peça uma cópia nova criando ou mudando o arquivo `.github/backup-agora` (um commit na `main`, a
  exceção do `saas-standards`) e trabalhe em cima dela.

## Os workflows

| Workflow | Disparo | O que faz |
| --- | --- | --- |
| 00 - Sistema - Aplicar SQL (GitHub) | Webhook `POST /aplicar-sql`, só a Action | Confere o token (credencial "Token do deploy (GitHub)") e a prova do GitHub; aplica o SQL pela `toada.aplicar_sql` e grava o e-mail do administrador do segredo `ADMIN_EMAIL` pela `toada.admin_definir_email`. Não guarda execução, nem as com erro (DEC-147) |
| 01 - Sistema - Falhas | Erro em qualquer workflow | Grava em `toada.falhas` só o workflow, o nó e o tipo do erro (DEC-018) |
| 02 - Sistema - Limpeza | Todo dia às 3h30 | Chama `toada.limpeza_diaria()` e marca a rodada |
| 03 - Sistema - Porteiro | Chamado pelos webhooks do app | Chama `toada.porteiro(token)` e devolve a pessoa ou a recusa |
| 04 - Sistema - Publicar conhecimento | Webhook `POST /conhecimento`, só a Action | Confere o token e a prova do GitHub como o 00 (o mesmo código, outro destino); grava `conhecimento/` pela `toada.publicar_conhecimento` (DEC-124) |
| 10 - Conta - Entrar | Webhooks `POST /entrar/codigo`, `/entrar/confirmar` e `/sair` (no navegador, só o endereço do app; os limites ficam no banco) | Manda o código pelo Resend (credencial "Resend (Toada)"); confere o código e devolve a sessão; encerra a sessão. Não guarda execução nem quando dá erro (DEC-126) |
| 11 - Conta - Começo | Webhooks `POST /comeco`, `/perfil`, `/perfil/apagar` (saude, pesagens, corpo, objetivos, metas ou tudo), `/perfil/medidas`, `/perfil/lesao`, `/perfil/historico-peso` e `/perfil/alerta` ("Já fui atendido", DEC-175) (o token no cabeçalho) | Grava de uma vez as respostas do começo e as correções (`toada.salvar_perfil`), com o modo de 14 a 17 anos no banco, mostra o que está gravado e apaga a parte pedida. Não guarda execução (DEC-130) |
| 12 - Conta - Consentimentos | Webhooks `POST /consentimentos` e `/consentimentos/mudar` (o token no cabeçalho) | Mostra os consentimentos que valem e grava, com a versão do texto, dar ou retirar cada um, inclusive o dos dados de saúde (`toada.mudar_consentimento`), e a IA fora do Brasil da própria pessoa, depois do texto do passo 3b; de 14 a 17, o que o responsável retirou só ele dá de novo, e a IA fora do Brasil mostra as duas autorizações separadas (DEC-179). Não guarda execução (DEC-135) |
| 13 - Conta - Meus dados | Webhook `POST /meus-dados` (o token no cabeçalho) | Devolve tudo o que o Toada guarda da pessoa num objeto só (`toada.meus_dados`), para o app salvar como arquivo. Não guarda execução (DEC-135) |
| 14 - Conta - Excluir | Webhooks `POST /conta/excluir` (o token e a palavra "EXCLUIR") e `/conta/desfazer` (o código do e-mail, sem sessão) | Bloqueia a conta, manda pelo Resend (credencial "Resend (Toada)") o e-mail com o "Desfazer" e encerra as sessões; se o e-mail não sai, desfaz o pedido. O "Desfazer" devolve a conta ao estado de antes, dentro dos 7 dias; a limpeza (02) apaga depois. Não guarda execução (DEC-135) |
| 15 - Conta - Responsável | Webhooks `POST /responsavel/convite` e `/responsavel/estado` (o token do adolescente), `/responsavel/codigo` e `/responsavel/entrar` (o e-mail do responsável) e `/responsavel/area` e `/responsavel/confirmar` (o token do responsável) | Manda pelo Resend (credencial "Resend (Toada)") o convite com o código; mostra o estado do vínculo; manda o código do responsável só a um e-mail com vínculo vivo (a resposta é a mesma sem vínculo e sai antes do e-mail) e devolve a sessão da área, com uma recusa só para o código; o limite da rede no convite, no código e na entrada; mostra a área e confirma o vínculo com a autorização dos dados de saúde e, numa caixa própria, a da IA fora do Brasil (DEC-179); as permissões de R3 (com a IA fora do Brasil do responsável), os avisos de R4, encerrar e excluir (R5) e o tempo de uso (DEC-140, DEC-145). Não guarda execução (DEC-137) |
| 16 - Conta - Pedir acesso | Webhooks `POST /acesso/pedir` { email, tem_14 } e `/acesso/confirmar` { codigo, confirmar }, chamados pelo site | Grava o pedido de acesso dentro do limite da rede e responde sempre igual, antes de mandar pelo Resend (credencial "Resend (Toada)") o e-mail de confirmar, o aceite de novo ou "a conta já existe"; se o e-mail não sai, o pedido volta a como estava e a falha vai ao administrador. Abrir o link só mostra o e-mail escondido; só o botão confirma. Não guarda execução (DEC-150) |
| 21 - Personal - Segurança | Chamado pelos outros workflows (o 20, o 22 e o motor; o 23 ainda não, porque não vai à IA) | A conferência de segurança sem IA (`toada.conferir_seguranca`, sql/024, DEC-180): as palavras de risco somadas ao sinal da Dani, o alerta dos graves e os textos fixos da faixa, com `rascunho` enquanto a Q-016 não fecha. Não guarda execução, nem a com erro |
| 23 - Personal - Hoje | Webhook `POST /hoje` (o token no cabeçalho) | O Hoje numa chamada só, sem IA (`toada.hoje`, sql/025, DEC-181): o estado, o que espera a pessoa (os alertas com o texto fixo da faixa, a conta pausada ou aguardando o responsável), as metas sem os limites e, de 14 a 17, na gestação e com transtorno alimentar, sem gasto nem calorias, e se a Dani está aberta; a proposta, a mensagem do dia, o treino, o consumo e a água vazios até os PRs deles. Não guarda execução |
| 24 - Personal - Base | Chamado pelos outros workflows (o 20, o 22, o 23 e o 50) | A busca nos protocolos aprovados da faixa (`toada.buscar_base`, sql/024, DEC-180), com o Modo profissional só de 18 ou mais e com a chave; devolve os trechos com o id e a versão. Não guarda execução |
| 30 - Comida - Registrar | Webhooks `POST /comida` { dia }, `/comida/buscar` { texto }, `/comida/recentes`, `/refeicao` { id_local, tipo, quando, itens ou repetir_de }, `/refeicao/ver`, `/refeicao/mudar` e `/refeicao/apagar` { id }, `/comida/preferencias` e `/comida/preferencias/salvar` (o token no cabeçalho) | A Comida do dia, a busca na base (nunca o Open Food Facts), os recentes, registrar, ver, mudar e apagar a refeição (com a cópia do "Desfazer") e as preferências de V4 (`toada.comida_do_dia`, `buscar_alimentos`, `registrar_refeicao` e as outras, sql/026, DEC-182); sem o consentimento de saúde ou à espera do responsável, nada; sem calorias à vista, só a proteína. Não guarda execução |
| 33 - Comida - Água | Webhooks `POST /agua` { id_local, ml, bebido_em }, `/agua/dia` { dia }, `/agua/mudar` e `/agua/apagar` { id } (o token no cabeçalho) | "+ água" com o recipiente da pessoa, a água do dia com a meta e o sal pela lupa, mudar e apagar um registro (`toada.registrar_agua`, `agua_do_dia`, sql/026, DEC-182). Não guarda execução |
| 34 - Comida - Metas | Webhooks `POST /metas`, `/metas/mudar` { meta, valor } e `/metas/por-que` { numero } (o token no cabeçalho) | As metas de hoje com os limites de cada uma (`toada.metas_do_dia`, a conta do Começo), "Mudar meta" dentro dos limites fixos ou de volta ao cálculo, com o `historico_metas` (`toada.mudar_meta`), e o "Por que este número" (`toada.por_que`); sem o consentimento de saúde, nada se calcula. Não guarda execução (DEC-174) |
| 75 - Admin - Entrada | Webhooks `POST /admin/entrar`, `/admin/codigo`, `/admin/reenviar`, `/admin/senha-pedir`, `/admin/senha` e `/admin/sair` | A entrada do administrador: e-mail e senha (bcrypt), o código no e-mail pelo Resend (credencial "Resend (Toada)") no aparelho novo, o aparelho lembrado, o primeiro acesso e "Esqueci a senha", o bloqueio por lugar e a sessão de 8 horas; a mesma resposta para qualquer e-mail. Não guarda execução (DEC-146, DEC-147) |
| 76 - Admin - Telas e ações | Webhooks `POST /admin/tela` e `/admin/acao` (a sessão no cabeçalho Authorization) | Todas as telas e ações da área do administrador, menos a entrada (75) e os Protocolos (78): o Hoje, os Pedidos de acesso, Pessoas e a ficha, Custo de IA, Falhas, Segurança, Textos fixos e Sistema; os e-mails das ações pelo Resend (o aceite, a recusa, a pausa, a reativação, os dados e a exclusão), e o aviso da pausa e da volta ao responsável confirmado de quem tem de 14 a 17, sem o motivo (sql/018, DEC-160). A sessão é conferida pela `admin_porteiro` na mesma chamada ao banco. Não guarda execução (DEC-150, DEC-157) |
| 78 - Admin - Protocolos | `/amostras` (da Action, no Merge) e `/admin/protocolos` (com a sessão do administrador) | Grava as Amostras dos cenários (`toada.gravar_amostras`, com a mesma conferência do 04) e mostra as telas Protocolos e Protocolo (`toada.admin_protocolos`). Não guarda execução (DEC-158) |
| 77 - Admin - Custo de IA | Todo dia às 4h10 | Calcula o custo de cada chamada à IA com o preço do modelo e apaga o uso de mais de 13 meses (`toada.calcular_custo_ia`). Não guarda execução (DEC-157) |
