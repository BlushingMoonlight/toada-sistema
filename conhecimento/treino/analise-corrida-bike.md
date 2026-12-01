---
id: treino.analise-corrida-bike
versao: 0.1.0
titulo: Análise da sessão de corrida e de bike com os dados do relógio (parecidas, menor mudança, gasto e padrões de risco)
area: treino
assina: CREF, CRM
vale_para:
  objetivos: todos
  niveis: todos
  faixa_etaria: 18+, 14-17
  condicoes: nenhuma
modo_profissional: nao
estado: rascunho
aprovado_por:
aprovado_em:
decisoes: DEC-051, DEC-058, DEC-063, DEC-078, DEC-081, DEC-082, DEC-083, DEC-085, DEC-087, DEC-088
fontes:
  - docs/pesquisa/integracoes-relogios.md (seções 1, 3 e 4)
  - docs/fluxo/motor.md (peças 15 a 18) e docs/fluxo/ia.md (seções 10 e 11)
  - Polar AccessLink v3 (https://www.polar.com/accesslink-api/) e o acordo da API (https://www.polar.com/en/legal/polar-api-agreement)
  - Buchheit M 2014, FC no exercício submáximo (https://pubmed.ncbi.nlm.nih.gov/24578692/)
  - Plews DJ e col. 2013, VFC e médias de vários dias (https://pubmed.ncbi.nlm.nih.gov/23852425/)
  - Heiderscheit BC e col. 2011, cadência +5 a +10% (https://pubmed.ncbi.nlm.nih.gov/20581720/)
  - Moore IS 2016, passada e oscilação vertical (https://pubmed.ncbi.nlm.nih.gov/26816209/)
  - Cerezuela-Espejo V e col. 2021, potência de corrida (https://pubmed.ncbi.nlm.nih.gov/32212955/)
  - Molina-Garcia P e col. 2022, VO2 máx do relógio (https://pubmed.ncbi.nlm.nih.gov/35072942/)
  - Shcherbina A e col. 2017 e Fuller D e col. 2020, calorias do relógio (https://pubmed.ncbi.nlm.nih.gov/28538708/ ; https://pubmed.ncbi.nlm.nih.gov/32897239/)
  - Impellizzeri FM e col. 2020, razão aguda/crônica (https://pubmed.ncbi.nlm.nih.gov/32502973/)
parametros:
  parecida_ritmo_faixa_pct: 5                # ritmo médio (ou potência, na bike) dentro de ±5% [proposta]
  parecida_distancia_faixa_pct: 25           # distância (ou duração) dentro de ±25% [proposta]
  parecida_janela_semanas: 8                 # as parecidas das últimas 8 semanas [proposta]
  tendencia_sessoes_min: 3                   # "evolução" só com 3 ou mais parecidas [proposta]
  tecnica_tendencia_sessoes_min: 5           # oscilação vertical e tempo de contato: 5 ou mais [proposta]
  menor_mudanca_fc_mesmo_ritmo_bpm: 3        # FC média no mesmo ritmo [proposta; conferir com o erro da medida]
  menor_mudanca_cadencia_ppm: 3              # passos por minuto [proposta]
  menor_mudanca_passada_pct: 3               # passada calculada [proposta; Moore 2016 fala em até 3% mais curta]
  menor_mudanca_potencia_bike_pct: 3         # potência média no mesmo percurso [proposta]
  menor_mudanca_oscilacao_vertical_pct: 5    # só tendência [proposta]
  menor_mudanca_tempo_contato_pct: 5         # só tendência [proposta]
  vo2max_tendencia_semanas: 4                # Running Index e VO2 máx: média de 4 semanas (a própria Polar)
  vfc_media_dias: 7                          # VFC pela média de 7 dias [Plews 2013, secundário para o número]
  linha_base_dias: 28                        # linha de base da VFC e da FC de repouso: 4 semanas [proposta]
  gasto_divergencia_media_max_pct: 25        # até 25% de diferença: média; acima: o menor (DEC-081) [proposta]
  juntar_sobreposicao_min_pct: 50            # mesmo treino: horários que se cruzam em ≥ 50% do mais curto (DEC-087) [proposta]
  juntar_pergunta_min_pct: 20                # de 20% a 50%: a Dani pergunta [proposta]
  risco_spo2_testes_min: 2                   # SpO2 baixa: 2 testes válidos com a classe "baixa" do relógio... (DEC-082)
  risco_spo2_janela_dias: 7                  # ...em 7 dias [proposta, para a revisão médica]
  risco_spo2_altitude_max_m: 1500            # acima disso, a SpO2 cai por causa da altitude [proposta, para a revisão médica]
  risco_fc_repouso_acima_base_bpm: 10        # FC de repouso 10 bpm acima da linha de base... [proposta, para a revisão médica]
  risco_fc_repouso_noites_seguidas: 3        # ...por 3 noites seguidas [proposta, para a revisão médica]
  risco_repeticao_dias_min: 14               # o mesmo padrão no máximo a cada 14 dias, salvo se piorar [proposta]
exercicios:
---

# Análise da sessão de corrida e de bike

**Rascunho para revisão do CREF** (a análise e o gasto) **e do médico** (os padrões de risco, DEC-058). Não vale para
o motor até `estado: aprovado` (DEC-051). Enquanto isso, o motor usa estes números como rascunho, e "Por que este
número" diz "regra fixa".

## Para quem vale

Quem conectou a Polar (entrega 3) ou a Zepp (entrega 6, DEC-084) e faz corrida, caminhada ou bike. De 14 a 17 também,
com as regras da seção própria (DEC-083). Sem relógio, só a regra 1 vale, pelo que a pessoa registrou (ritmo e
esforço).

## As regras

### 1. As sessões parecidas (DEC-088)

Uma sessão só é comparada com outra **parecida**:
- a mesma modalidade e o mesmo tipo de treino (leve, longo, intervalado, prova);
- o ritmo médio dentro de **±5%** (na bike, a potência média, ou a velocidade sem potenciômetro);
- a distância ou a duração dentro de **±25%**;
- de preferência o mesmo percurso, quando a rota mostrar (a rota nunca vai à IA);
- nas últimas **8 semanas**.

"Evolução" e "tendência" pedem **3 ou mais** parecidas (5 para a oscilação vertical e o tempo de contato). Com menos,
a Dani descreve a sessão e não compara. **[proposta]**

### 2. A menor mudança que importa

Só passa para a Dani a diferença maior que o ruído:

| Dado | Menor mudança (rascunho) | Ciência |
| --- | --- | --- |
| FC média no mesmo ritmo | 3 bpm | A FC submáxima é um bom marcador, lida contra o erro da medida (Buchheit 2014). O número é **proposta** |
| Cadência de corrida | 3 passos por minuto | +5% a +10% muda a carga no joelho e no quadril (Heiderscheit 2011). O número é **proposta** |
| Passada (calculada: velocidade ÷ cadência) | 3% | Perto da passada preferida, até 3% menor, faz bem à economia (Moore 2016). Nunca "melhor" só por ser maior |
| Potência na bike (potenciômetro) | 3% | **Proposta** |
| Oscilação vertical, tempo de contato | 5%, só como tendência | A associação com a economia é real (Moore 2016), mas a medida do pulso não tem validação. Sempre "medido pelo relógio, com margem de erro" |
| Potência de corrida pelo pulso | não entra na análise | Baixa repetibilidade (Cerezuela-Espejo 2021) |
| Running Index e VO2 máx do relógio | só a média de 4 semanas | O erro individual é grande (Molina-Garcia 2022); nunca a base do plano |

### 3. O contexto que explica

Junto com a sessão, por regra fixa:
- o sono das duas noites antes;
- a VFC pela média de **7 dias** contra a linha de base de **28 dias**;
- a FC de repouso contra a mesma linha de base;
- a carga da semana do Toada (esforço × minutos, DEC-063);
- o calor do dia.

A carga do relógio aparece ao lado, mas **a razão entre carga recente e crônica nunca vira risco de lesão**
(Impellizzeri 2020; DEC-063).

### 4. Juntar os treinos repetidos (DEC-087)

- **O mesmo treino:** a mesma modalidade e os horários que se cruzam em **50% ou mais** do treino mais curto.
- **Entre 20% e 50%:** a Dani pergunta "É o mesmo?".
- **Quem vale em cada campo:** o relógio, no que mede; a pessoa, no que diz e no que corrigiu.
- **Dois relógios:** vale o que tem as amostras de FC.
- **Nunca** conta duas vezes. **[proposta]**

### 5. O gasto do treino com os dois números (DEC-081)

- **O do Toada:**
  - o MET (Compendium 2024) pelo ritmo e pela subida **medidos**;
  - na bike com potenciômetro, pelo trabalho (kJ);
  - com FC, pela equação que o CREF escolher.
- **O do relógio:** o que a Polar ou a Zepp mandou.
- **O combinado:** com a diferença até **25%** do menor, a média; acima, **o menor**, e a Dani explica. O menor protege
  a meta e a energia disponível de um número inflado: as calorias do relógio erram 20% ou mais (Shcherbina 2017, Fuller
  2020).
- O combinado volta **50%** para a meta do dia (DEC-029) e entra inteiro na energia disponível. **[proposta]**

### 6. Os padrões de risco (DEC-082) — para a revisão médica

Nunca é diagnóstico. Vira **mensagem fixa indicando o médico, sem alarme** (`docs/fluxo/ia.md`, 9.9 a 9.11):

- **SpO2 baixa repetida:** 2 testes válidos em 7 dias com a classe "baixa" ou "muito baixa" **dada pelo próprio
  relógio**, abaixo de 1.500 m de altitude. O Toada não cria um corte próprio.
- **FC de repouso alta:** 10 bpm ou mais acima da linha de base, por 3 noites seguidas.
- **Ritmo irregular:** só quando o **próprio relógio** indicar. A Polar não classifica o ritmo; o Toada não lê o
  traçado.
- O mesmo padrão aparece no máximo uma vez a cada 14 dias, salvo se piorar.

## Os limites fixos por cima

- **Limite 9:** nenhum treino de corrida mais de 10% maior que o maior dos últimos 30 dias, agora pela distância e
  duração **medidas**, depois da regra 4 (`treino.corrida`).
- **Limite 12:** a energia disponível usa o gasto combinado da regra 5, inteiro.
- **Limite 14:** de 14 a 17, o longão sobe no máximo 5%, pela distância medida.
- Nenhuma análise afrouxa um limite. Com um sintoma de risco contado pela pessoa (dor no peito, falta de ar,
  desmaio), vale a mensagem 7.1 de `docs/design/voz.md` (DEC-071), antes de qualquer análise.

## De 14 a 17 anos

- O adolescente conecta sozinho (DEC-083) e vê a mesma análise de desempenho.
- **Sem calorias:** nem a do Toada, nem a do relógio.
- Sem peso, nada de gordura, sem comparar o VO2 máx com tabelas de idade.
- Os padrões de risco usam as mesmas regras; a mensagem indica o pediatra ou o hebiatra e sugere contar ao
  responsável, que não recebe os dados do relógio.

## Quando indica um profissional

- Os padrões de risco da regra 6, sempre: o médico (de 14 a 17, o pediatra ou o hebiatra).
- Dor que piora com a corrida ou o pedal, ou uma queda da forma que não se explica por sono, carga ou calor, durante
  semanas: o médico ou o fisioterapeuta (`treino.contraindicacoes`).
- Quem quer treinar por potência, limiares ou zonas de laboratório: um profissional de educação física (o Modo
  profissional abre o resto).

## O que muda no Modo profissional

Nada nesta versão. Os limiares do relógio (`limiares_relogio`) e o FTP da bike seguem os protocolos de corrida e de
bike no Modo profissional.

## Fontes

- `docs/pesquisa/integracoes-relogios.md`: o levantamento da Polar e da Zepp e a ciência de cada dado (20/11/2026).
- Polar AccessLink v3: https://www.polar.com/accesslink-api/ ; acordo da API: https://www.polar.com/en/legal/polar-api-agreement
- Buchheit 2014: https://pubmed.ncbi.nlm.nih.gov/24578692/
- Plews 2013: https://pubmed.ncbi.nlm.nih.gov/23852425/
- Heiderscheit 2011: https://pubmed.ncbi.nlm.nih.gov/20581720/
- Moore 2016: https://pubmed.ncbi.nlm.nih.gov/26816209/
- Cerezuela-Espejo 2021: https://pubmed.ncbi.nlm.nih.gov/32212955/
- Molina-Garcia 2022: https://pubmed.ncbi.nlm.nih.gov/35072942/
- Shcherbina 2017: https://pubmed.ncbi.nlm.nih.gov/28538708/ ; Fuller 2020: https://pubmed.ncbi.nlm.nih.gov/32897239/
- Impellizzeri 2020: https://pubmed.ncbi.nlm.nih.gov/32502973/

## Para o revisor

1. **As menores mudanças** (3 bpm, 3 passos por minuto, 3%, 5%) são **proposta**. A literatura pede ler a mudança
   contra o erro da medida de cada pessoa (Buchheit 2014); decidir se o número é fixo ou sai da variação da própria
   pessoa (por exemplo, meio desvio-padrão das parecidas).
2. **As faixas das parecidas** (±5% de ritmo, ±25% de distância, 8 semanas): **proposta**.
3. **A equação do gasto pela FC:** escolher (Keytel 2005 é a candidata comum; não conferida nesta rodada).
4. **A regra do combinado** (média até 25%, o menor acima): **proposta**, em cima da decisão do Jean de mostrar os dois
   números (DEC-081).
5. **Os padrões de risco (médico):** confirmar os números (2 testes em 7 dias; 1.500 m; 10 bpm por 3 noites) e o
   texto das mensagens 9.9 a 9.11. Eles usam a classe do próprio relógio para o SpO2, para o Toada não criar um corte
   de oxigênio.
6. **A cadência:** a análise só **descreve** a mudança. Decidir se, com dor no joelho registrada, a Dani pode sugerir
   subir a cadência de 5% a 10% (Heiderscheit 2011), ou se isso fica para o profissional.
