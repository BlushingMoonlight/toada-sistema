# Questões abertas

O que falta o Jean decidir, juntado de todos os documentos. Cada documento também termina com as suas questões, no
lugar em que elas aparecem.

Como funciona:

- cada questão tem um número (`Q-NNN`), o documento de onde veio e, quando dá, uma sugestão;
- quando o Jean responde, a resposta vira uma decisão (`DEC-NNN` em [decisoes.md](decisoes.md)) e a questão sai
  daqui, no mesmo PR;
- a lista completa da Fase 1 está na Issue "Fase 1 — índice".

Próximo número livre: **Q-302**. (A Q-129, a Q-228 e a Q-229 ficaram sem uso; as Q-275 a Q-277 são de outros PRs em paralelo.)

Entre parênteses, os documentos de onde a questão veio. Cada um tem as suas questões no fim, com mais contexto.

## Em aberto

**Do "Trocar e-mail" do responsável** (DEC-213)
- **Q-297** Os textos que o `voz.md` não tinha e entraram provisórios no "Trocar e-mail" (V12): a linha "E-mail do novo
  responsável" com "convite enviado em", na tela de troca "O convite, com o código, vai para este e-mail.", antes do
  vínculo confirmado "O convite de antes deixa de valer.", depois "Ela dá as autorizações dela, e o seu responsável de
  agora recebe um e-mail avisando da troca.", e as recusas "Esse já é o e-mail do seu responsável. Escreva o da outra
  pessoa." e "Com a exclusão da conta em andamento, o responsável não muda.". O convite à pessoa nova é o mesmo do
  primeiro convite (6.9), e o aviso ao e-mail antigo é o rascunho do 6.9. Sugestão: o Jean lê nas capturas e no 6.9 e,
  se servirem, entram no `voz.md` como estão. (`design/voz.md`, `design/telas.md`)
- **Q-298** Avisar o e-mail antigo já quando o convite da troca sai, para o adulto saber antes de a troca valer (o
  desenho que a DEC-208 deixou para o PR dos textos). Hoje o aviso sai só quando a troca vale. Sugestão: manter assim:
  avisar antes diria ao responsável de agora cada convite que o adolescente manda, inclusive os que ninguém confirma, e
  ele já fica sabendo quando a troca vale. (`fluxo/arvore.md`, V12; `design/voz.md`, 6.9)
- **Q-299** A troca sem prazo: o e-mail de um terceiro fica no vínculo `trocando` enquanto ninguém confirma. O convite
  também não tem prazo próprio (só o código vale 10 minutos, e a conta que nunca teve a confirmação sai em 90 dias,
  DEC-140), mas a troca fica ao lado de um vínculo confirmado, que não vence. Sugestão: a troca que ninguém confirmou
  em 7 dias sai na limpeza diária, com o e-mail, e o adolescente manda outra se quiser. (`fluxo/arvore.md`, V12;
  `sql/044`)

**Das telas reais do Hoje e da conversa** (PR 20, DEC-211)
- **Q-278** Os textos que o `voz.md` não tinha e entraram provisórios nas telas reais: a conversa fechada de 14 a 17
  até a segurança infantil ("A conversa com a Dani ainda está fechada"), a porta da IA fora do Brasil na conversa
  (sem a autorização e com a da versão 1), a porta sem a permissão de saúde, "Conta pausada" sem a parte da
  assinatura (que saiu, DEC-150), no Hoje, as metas sem a permissão de saúde ou sem as respostas do começo, e, na
  conversa, o reenvio: "A conversa seguiu depois desta mensagem", "Dá para mandar de novo, como mensagem nova.",
  "Mandar de novo" e "Primeiro, mande de novo a mensagem que não saiu".
  Sugestão: o Jean lê nas capturas e, se servirem, eles entram no `voz.md` como estão. (`design/voz.md`, `design/telas.md`)

**De "Apagar a conversa"** (V7, DEC-217)
- **Q-301** Os textos de V7 que entraram provisórios: o vazio ("Nada guardado" com "A Dani ainda não guarda lembranças
  sobre você. Quando guardar, elas aparecem aqui, com a data, e você apaga quando quiser.", no lugar da frase do
  `voz.md`, que dizia que o que a pessoa conta já aparece ali), a confirmação ("Apagar a conversa?" e "As mensagens com
  a Dani, o resumo que ela guarda da conversa e as propostas dela saem do Toada. As suas metas ficam como estão. Isto
  não dá para desfazer."), o feito ("Conversa apagada") e a linha de Você ("A conversa com a Dani"). Sugestão: o Jean
  lê nas capturas e, se servirem, eles entram no `voz.md` como estão. (`design/voz.md`, `design/telas.md`)

**Do Hoje completo** (DEC-216)
- **Q-300** O "Entendi" da energia baixa (ia.md, 9.6) tira o aviso do Hoje até o alerta sair (pela pessoa em V6, pela
  regra ou pelo prazo); um alerta novo volta. A outra leitura seria tirar só até o dia seguinte, e o aviso voltaria
  todo dia enquanto o alerta valer. Sugestão: manter até sair, porque o alerta continua em V6 e o déficit segue fora.
  (`fluxo/ia.md`, 9.6)

- **Q-296 — A lista das fontes no site** ([site.md](fluxo/site.md), "O Pulso"; DEC-295, DEC-296). A página inicial
  diz "910 fontes" e mostra as mais fortes; a lista inteira fica no `fontes.md`, neste repositório privado. **Sugestão:**
  publicar a lista inteira numa página do site (`/fontes/`, montada do `fontes.md` por script, só com os links e a
  área, sem os nomes dos arquivos internos), para quem quiser conferir o número. Até o Jean responder, a página diz
  como contamos e mostra as principais.

- **Q-274** As palavras de risco que disparam com fala de treino (`voz.md`, 7.16; DEC-215). "quero morrer", "acabar com
  tudo" e "compulsão" entraram nas listas como estão, por serem as formas mais protetivas, mas disparam com fala comum
  de treino: "depois desse treino de perna eu quero morrer", "acabar com tudo hoje no treino", "compulsão por treinar".
  O custo de um alarme à toa: o alerta de sofrimento bloqueia o treino, tira as calorias e o déficit e pausa as
  propostas da Dani, até a pessoa encerrar; o de transtorno alimentar tira as metas de calorias e o total do dia e o
  déficit e manda a 7.4. Trocar por frases mais longas deixaria passar sinais de verdade ("penso em acabar com tudo", "tive compulsão"),
  que ficariam só com o sinal da Dani. **Sugestão:** manter como estão.

Da entrega 3 (corrida, caminhada e bike; [fase3/plano.md](fase3/plano.md)), com a sugestão de cada uma; até o Jean
responder, vale a sugestão (DEC-251 a DEC-253):

- **Q-285** A chave que cifra os tokens da Polar fica numa tabela do próprio banco (DEC-300): protege de uma cópia de
  tabela, de um log e de uma tela, mas não de quem tem o banco inteiro. Mover a chave para fora do banco (uma variável
  do n8n no Dokploy) protege mais e pede um passo a mais do Jean no Dokploy. **Sugestão:** fica no banco para os
  amigos; muda antes de abrir para mais gente.
- **Q-286** O plano do zero aos 5 km segue o Couch to 5K do NHS semana a semana (DEC-251), que o protocolo
  `treino.corrida` marca como não reconferido e que o CREF ainda não revisou (Q-155). **Sugestão:** usar assim para os
  amigos, com o limite 9 por cima, e levar ao CREF com o resto.
- **Q-287** A cidade para o clima é pedida no próprio T5, num passo com um campo (DEC-252), que não estava na
  prancheta da seção Treino. **Sugestão:** fica assim (só componentes que já existem); a outra saída é T5 sem o clima.

Fora a Q-274, a Q-278, a Q-296, as Q-285 a Q-287 e as Q-297 a Q-301 (acima), nenhuma questão do fluxo nem do desenho está em aberto. A Q-279 virou a DEC-216 (09/12/2026). A Q-295 (a chamada do site) virou a DEC-294 (09/12/2026). As Q-280 a Q-283 viraram a DEC-238, e a Q-284, a DEC-239 (09/12/2026). A Q-270 virou a DEC-205, a Q-271, a DEC-206, e a Q-272, a DEC-207, substituída pela DEC-208 (09/12/2026). A Q-011 e a Q-183 viraram a DEC-203 (09/12/2026). As Q-224 a Q-227, a Q-231 a Q-267 e a Q-269 viraram a DEC-198, a Q-013 a DEC-199, a Q-065 a DEC-200, a Q-016 a DEC-201 e a Q-064 a DEC-202 (09/12/2026). A Q-268 virou a DEC-193, e a Q-230, a DEC-190 (09/12/2026). A Q-223 virou a DEC-176 (07/12/2026). A Q-222 virou a DEC-173 (06/12/2026). As Q-217 a Q-221 e a Q-156 viraram as DEC-165 a DEC-170 (06/12/2026). A Q-215 virou a DEC-160, e a Q-216, a DEC-161 (06/12/2026). As Q-207 a Q-214 viraram as DEC-153 a DEC-155 (06/12/2026). As Q-205 e Q-206 viraram a DEC-148 e a DEC-149 (05/12/2026). As Q-198 a Q-200, a Q-203 e a Q-204 viraram a DEC-145, e as Q-201 e Q-202, a DEC-146 (05/12/2026). As Q-196 e Q-197 viraram a DEC-142, e as Q-189 a Q-195, as DEC-140 e
DEC-141 (05/12/2026). As da trilha de design viraram decisões: a Q-186, a DEC-112 (substituída
pela DEC-115); a Q-187 (as ações rápidas do Hoje), a DEC-113; a Q-188 (a tela acesa no treino), a DEC-114. A Q-184 (o e-mail
dos códigos) virou a DEC-111. A última da Fase 2, a Q-174, virou a DEC-089; as do banco no Supabase (Q-175 a Q-179 e
Q-181) viraram as DEC-095 a DEC-099 e a DEC-101, e a Q-180 saiu com o Supabase (DEC-110); o nome do app (Q-182) virou a
DEC-102, e o artigo (Q-185), a DEC-105. Depois vêm as tarefas do Jean, separadas: não mudam o fluxo nem o desenho.

### O teste do Jean na quinta, 10/12 ([testes/roteiro-sexta.md](testes/roteiro-sexta.md), DEC-310)

- **Q-305:** com que e-mail o Jean testa: o do administrador ou um segundo? Sugestão: um segundo e-mail (um apelido do
  Gmail ou do iCloud), para a sessão do administrador e a da conta de teste não se misturarem no iPad.
- **Q-306:** a conta de teste fica depois de sexta? Sugestão: fica até segunda, para comparar com o que os amigos
  virem, e depois sai por Você › Privacidade e dados › "Excluir conta" (testa a exclusão também).

## Tarefas fora do esqueleto (DEC-031)

Não mudam o fluxo; são coisas a fazer.

A lista do que o Jean faz à mão é a [saas-standards#2](https://github.com/BlushingMoonlight/saas-standards/issues/2)
(ADR 0015): toda tarefa daqui está lá, e aqui fica o detalhe de cada uma.

**Do Jean**
- **Q-060** Testar num iPhone e num iPad de verdade antes de cada entrega.
- **Q-155** Levar os protocolos de `conhecimento/` (Parte 2 da frente) ao CRN e ao CREF para revisão e assinatura, a
  cada mudança e uma vez por ano (DEC-058).
- **Q-153** A revisão da lista de valores críticos dos exames por um médico (patologista clínico ou clínico), junto com
  o CRN e o CREF (DEC-058, DEC-065).
- **Criar o cliente na Polar AccessLink** (`admin.polaraccesslink.com`, com a conta Polar Flow do Toada) antes da
  Polar da entrega 3, aceitando o acordo da API (DEC-080, DEC-084), com a credencial "Polar AccessLink (Toada)" no n8n e
  o segredo `POLAR_CLIENT_ID` no `toada-sistema` (DEC-300). O passo a passo: [fase3/ligar-polar.md](fase3/ligar-polar.md).
- **Q-152** Pedir à PAR-Q+ Collaboration a licença para usar a PAR-Q+ brasileira no app (os termos pedem autorização
  por escrito, e pode haver taxa). Com ela, a triagem passa para a PAR-Q+ (DEC-061).
- **Dar de novo a IA fora do Brasil nas contas de teste antes do PR 20** (DEC-198, a antiga Q-251): o passo 5 de
  [fase3/ligar-dani-e-foto.md](fase3/ligar-dani-e-foto.md).
- **O system prompt de segurança infantil da Anthropic** (DEC-198, a antiga Q-250): achar no artigo "Guidelines for
  organizations serving minors" ou pedir pelo suporte, e mandar ao orquestrador; o PR que o põe nas instruções de 14 a
  17 liga a chave `ia_14_a_17` (o passo 9 do mesmo roteiro). Só abre a Dani de 14 a 17; o resto não espera.

**Tarefas jurídicas do Jean (DEC-036)**
- **Q-006** Revisão geral de proteção de dados e saúde antes do primeiro usuário de verdade (fortemente recomendada pelos 14 anos),
  incluindo o texto da devolução (DEC-034). Vai a um advogado (DEC-110). Junto com a DEC-202 (só o código no e-mail),
  o advogado olha o Decreto 12.880/2026, que veda a "mera autodeclaração" onde a verificação de idade é exigida
  ([pesquisa/regulacao.md](pesquisa/regulacao.md), seção 5).
  E olha a Política 2026-12-v5, que mostra o controlador e o encarregado como "Admin", com o contato de privacidade,
  sem o nome (DEC-204): a LGPD pede a identidade do encarregado (art. 41, § 1º) e a identificação do controlador (art.
  9º, III), e o Jean escolheu assim.
- **Q-018** A vigência da Res. CFN 856/2026 e o PL 2338/2023.
- **Q-170** Confirmar se o consentimento de conexão do relógio (DEC-086), que cita a Anthropic como destino
  (DEC-186), cumpre o acordo da API da Polar (seção 3.1.1: nada a "fontes externas" sem permissão explícita; lei da Finlândia; a Polar pode
  cortar o acesso a qualquer momento).
- **Q-173** A licença do n8n: guardar os tokens OAuth das pessoas pode exigir a licença Embed. Perguntar a
  `license@n8n.io` antes da entrega 3. A premissa mudou com a DEC-203: o Toada não é vendido e é só para os amigos do
  Jean; a pergunta passa a ser se esse uso, sem venda, ainda pede a Embed.
- **Q-154** Pedir à USP a autorização de uso da TBCA (licença NC-ND, não comercial). Até lá, B12, vitamina D e folato
  ficam sem estimativa (DEC-064). A premissa mudou com a DEC-203: o uso é não comercial, só para os amigos do Jean; a
  pergunta passa a ser se esse uso cabe na licença como está ou se ainda pede a autorização.

**De pesquisa** (trabalho das sessões do Claude, não do Jean)
- **Q-032** Segunda rodada para conferir os números marcados [não confirmado], incluindo o NASEM 2023. Uma rodada foi
  feita em 20/11/2026 (DEC-057); o NASEM 2023 e os coeficientes da Marinha seguem sem abrir. O preço da IA
  não entra: o custo real é medido na prática pela área do administrador (DEC-037).

## Respondidas

| Questão | Decisão |
| --- | --- |
| Q-001 Público | DEC-009 |
| Q-002 Escopo (e Q-025, Q-026, Q-043) | DEC-010 |
| Q-003 Preço | DEC-013 |
| Q-004 Cobrança | DEC-014 |
| Q-005 Profissionais | DEC-011 |
| Q-007 Social | DEC-017 |
| Q-008 Nome da IA | DEC-008 |
| Q-010 Subtítulo de loja | Saiu da lista (DEC-031) |
| Q-012 Idade mínima | DEC-012 |
| Q-014 Gravidez, renal, insulina | DEC-022 |
| Q-015 e Q-066 Sal | DEC-029 |
| Q-017, Q-035 a Q-039, Q-041, Q-042, Q-044, Q-045, Q-062, Q-067 Começo e telas | DEC-027 |
| Q-019 a Q-021, Q-023, Q-024, Q-027 a Q-032 Dados e motor | DEC-029 |
| Q-022 Ciclo menstrual | DEC-021 |
| Q-033 Direção de design | DEC-006 |
| Q-034 Início | DEC-007 |
| Q-040 Calorias da foto | DEC-019 |
| Q-046 a Q-050, Q-052 A IA e os avisos | DEC-028 |
| Q-051 Tom | DEC-020 |
| Q-053 Onde servir o app | DEC-015 |
| Q-054 Hospedagem | DEC-003 (o banco: DEC-093) |
| Q-055 IA | DEC-016 |
| Q-056 a Q-058, Q-059 Técnica | DEC-030 (e DEC-018, avisos de falha) |
| Q-068 Teste sem cartão | DEC-032 |
| Q-069 Conta pausada | DEC-033 |
| Q-070 Devolução | DEC-034 |
| Q-071 Responsável aos 17 | DEC-035 |
| Q-063 e Q-073 Nome da IA | DEC-041 (Dani) |
| Q-080 Emoji | DEC-050 |
| Q-072 Direção visual | DEC-040 |
| Q-074 Gênero da IA | DEC-042 |
| Q-075 Trocar o nome | DEC-043 |
| Q-076 Tema | DEC-044 |
| Q-077 Vermelho | DEC-045 |
| Q-078 Ícones | DEC-046 |
| Q-079 Marca | DEC-047 |
| Q-081 e Q-150 Gestação e lactação | DEC-054 |
| Q-082 Modo profissional | DEC-052 |
| Q-083 Baixa energia | DEC-055 |
| Q-084, Q-085 e Q-148 Suplementos, rim e teto | DEC-056 |
| Q-086, Q-095, Q-128 e Q-151 Conferir os números | DEC-057 |
| Q-087, Q-096 a Q-101 e Q-104 O começo novo | DEC-061 (a PAR-Q+ pede licença: tarefa do Jean) |
| Q-088 e Q-120 O que os profissionais assinam e a revisão médica | DEC-058 |
| Q-089, Q-091 a Q-094 Treino | DEC-059 |
| Q-090 Teste de campo | DEC-060 |
| Q-102, Q-103 e Q-105 a Q-107 Inferir e campos novos | DEC-062 |
| Q-108 a Q-117 Informações novas | DEC-063 |
| Q-118, Q-141 a Q-147 e Q-149 Micronutrientes | DEC-064 |
| Q-119 a Q-127 Exames | DEC-065 |
| Q-130 a Q-140 Medidas corporais | DEC-066 |
| Q-157 a Q-164 As respostas do encaixe | DEC-068 |
| Q-165 O consentimento da primeira foto | DEC-072 |
| Q-166 O botão das Ideias de refeição | DEC-073 |
| Q-167 As calorias do treino | DEC-081 |
| Q-168 Os dados do relógio | DEC-082 |
| Q-169 e Q-172 As entregas da Polar e da Zepp | DEC-084 |
| Q-171 O adolescente conecta o relógio | DEC-083 |
| Q-170 e Q-173 | Tarefas jurídicas (DEC-080) |
| Q-174 Digitar o nome conta como toque | DEC-089 |
| Q-175 Região e plano do Supabase | DEC-095 |
| Q-176 Banco do n8n e Adminer | DEC-096 |
| Q-177 Entrada | DEC-097 |
| Q-178 Por onde o app chega ao banco | DEC-098 |
| Q-179 Backup | DEC-099 |
| Q-181 Dono das tabelas | DEC-101 |
| Q-180 O Supabase como operador | Saiu com o Supabase (DEC-110) |
| Q-061 País da VPS | Respondida pelo Jean em 01/12/2026: a VPS é a mesma do RXSync, na Hostinger, em São Paulo (fato, sem DEC) |
| Q-182 Nome do app | DEC-102 (Toada) |
| Q-184 O e-mail dos códigos sem domínio próprio | DEC-111 (duartecavalheiro.com, pelo Resend) |
| Q-185 O artigo do nome | DEC-105 ("o Toada") |
| Q-009 Domínio | DEC-203 (sem domínio; juntada antes à Q-183, DEC-103) |
| Q-186 A ferramenta do redesenho | DEC-112 (substituída pela DEC-115: o design em HTML) |
| Q-187 As ações rápidas do Hoje | DEC-113 |
| Q-188 A tela acesa no treino | DEC-114 (não) |
| Q-189 Um e-mail novo do "Desfazer" | DEC-141 |
| Q-190 A conversa desligada pelo responsável | DEC-140 |
| Q-191 O responsável retirar os dados de saúde | DEC-140 |
| Q-192 O tempo de uso | DEC-140 |
| Q-193 Encerrar o vínculo | DEC-140 |
| Q-194 Excluir pelo responsável | DEC-140 |
| Q-195 O responsável dar uma permissão depois | DEC-140 |
| Q-196 O limite diário de tempo que passa | DEC-142 |
| Q-197 O e-mail novo do "Desfazer" pedido pelo responsável | DEC-142 |
| Q-198 Quanto tempo o tempo de uso fica guardado | DEC-145 |
| Q-199 O responsável novo e a saúde que o adolescente retirou | DEC-145 |
| Q-200 O aviso da saúde retirada e a data dos 90 dias no "Desfazer" | DEC-145 |
| Q-201 Onde fica o e-mail do administrador | DEC-146 |
| Q-202 A primeira senha do administrador | DEC-146 |
| Q-203 Quem liga de novo o que um responsável anterior retirou | DEC-145 |
| Q-204 O tempo de uso em mais de um aparelho | DEC-145 |
| Q-205 O primeiro acesso do administrador | DEC-148 |
| Q-206 O teto do dia na senha nova do administrador | DEC-149 |
| Q-207 Confirmar o e-mail do pedido de acesso | DEC-153 |
| Q-208 A recusa e o prazo do aceite | DEC-153 |
| Q-209 A idade no pedido de acesso | DEC-153 |
| Q-210 Domínio próprio antes do site | DEC-154 |
| Q-211 Os robôs de treino de IA | DEC-155 |
| Q-212 O prazo de resposta ao pedido | DEC-155 |
| Q-213 A medição de visitas | DEC-155 |
| Q-214 Quem assina os guias | DEC-155 |
| Q-215 O responsável e a pausa | DEC-160 |
| Q-216 A primeira semana de treino | DEC-161 |
| Q-156 A transferência internacional para o provedor de IA | DEC-167 (em parte: DEC-186) |
| Q-222 A regra do provedor de IA para menores | DEC-173 (em parte: DEC-186) |
| Q-223 Como o alerta de segurança sai | DEC-176 |
| Q-217 Os modelos da IA | DEC-165 (substituída pela DEC-186) |
| Q-218 A retenção zero no provedor de IA | DEC-166 (substituída pela DEC-172) |
| Q-219 O responsável e a IA de fora do Brasil | DEC-168 (em parte: DEC-186) |
| Q-220 O "Healthcare Addendum" | DEC-169 (substituída pela DEC-186) |
| Q-221 O limite diário de mensagens e fotos | DEC-170 |
| Q-230 A foto fora do PR 21a | DEC-190 |
| Q-268 As fotos do ensaio da foto no repositório | DEC-193 |
| Q-013 O encarregado de dados | DEC-199 |
| Q-016 Quem revisa as mensagens de segurança | DEC-201 (tarefa do Jean antes do PR 20) |
| Q-064 A aferição da idade | DEC-202 |
| Q-065 O que o responsável vê | DEC-200 |
| Q-224 e Q-225 A conferência de segurança em rascunho e o aviso ao responsável | DEC-198 |
| Q-226 e Q-227 A mensagem e a pergunta do dia no Hoje | DEC-198 |
| Q-231 a Q-238 A base, as faixas, o piso da gordura, a fila, a busca, o IBGE e os meus dados | DEC-198 |
| Q-239 a Q-248 As telas da comida, o Open Food Facts e C10 | DEC-198 |
| Q-249 e Q-250 A Anthropic de 14 a 17 e o system prompt de segurança infantil | DEC-198 (o system prompt: tarefa do Jean) |
| Q-251 a Q-260 A conversa com a Dani, o ensaio e o administrador | DEC-198 (a Q-251: tarefa do Jean) |
| Q-261 a Q-267 e Q-269 A foto e os tetos do dia | DEC-198 |
| Q-011 e Q-183 Marca, @ e domínio | DEC-203 |
| Q-270 O site indexado com o Toada só para os amigos | DEC-205 |
| Q-271 O que o responsável vê nos exames | DEC-206 |
| Q-272 O "Trocar e-mail" do responsável | DEC-207, substituída pela DEC-208 (o adolescente troca a qualquer hora) |
| Q-280 a Q-283 O esforço, a dor em "Outro lugar", a série a mais de 14 a 17 e a dor no peito nos eventos | DEC-238 |
| Q-295 A chamada única da página inicial | DEC-294 |
| Q-284 Os cortes do teste de campo | DEC-239 |
