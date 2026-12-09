# A base de alimentos (dados/alimentos)

O que é: os dados de onde sai a base de alimentos do Toada (`toada.alimentos` e `toada.medidas_caseiras`), para quem
mexe no `sql/027_alimentos.sql` ou no `scripts/gerar_alimentos.mjs`. DEC-182.

O `sql/027_alimentos.sql` é **gerado**: nunca edite à mão. `node scripts/gerar_alimentos.mjs` grava o SQL a partir dos
dois CSV desta pasta, e `node scripts/gerar_alimentos.mjs --conferir` (na Action "Conferir n8n e SQL") acusa o SQL que
não bate com os dados. Como o 027 já aplicado nunca é editado, uma correção na base vira um CSV novo e um SQL novo, com
o próximo número.

## As fontes

| Arquivo | Fonte | O que traz |
| --- | --- | --- |
| `taco.csv` | NEPA/UNICAMP. **Tabela Brasileira de Composição de Alimentos (TACO)**. 4ª ed. revisada e ampliada. Campinas: NEPA/UNICAMP, 2011. Tabela 1 (composição centesimal) e Tabela 2 (minerais). | Os 597 alimentos, por 100 g (por 100 ml nos líquidos, como a TACO os mede): energia, proteína, carboidrato, lipídios, fibra, sódio, cálcio, ferro, potássio, magnésio e zinco |
| `medidas.csv` | IBGE. **Pesquisa de Orçamentos Familiares 2008-2009: Tabela de Medidas Referidas para os Alimentos Consumidos no Brasil**. Rio de Janeiro: IBGE, 2011. ISBN 978-85-240-4196-9. | 178 medidas caseiras de 87 alimentos da TACO, em gramas (ou ml), com o código, o alimento, a preparação, a medida e o texto de referência do IBGE em cada linha |

- **Licença da TACO:** "É permitida a reprodução parcial ou total desta obra, desde que citada a fonte." A citação vai
  aqui e no cabeçalho do `sql/027`, e cada alimento guarda a fonte na coluna `fonte`.
- **Licença do IBGE:** a publicação diz "© IBGE. 2011" e não traz uma frase sobre reprodução. As medidas entram citadas
  (cada linha guarda de onde veio), e o Jean aceitou assim (DEC-198).
- Os PDFs não ficam no repositório. Foram baixados de
  `nepa.unicamp.br/wp-content/uploads/sites/27/2023/10/taco_4_edicao_ampliada_e_revisada.pdf` e
  `biblioteca.ibge.gov.br/visualizacao/livros/liv101742.pdf`.

## Como refazer os CSV

Só quando as fontes mudarem:

```sh
pdftotext -layout taco_4_edicao_ampliada_e_revisada.pdf t.txt
pdftotext -layout liv101742.pdf m.txt
node scripts/gerar_alimentos.mjs --extrair t.txt m.txt   # grava taco.csv e medidas.csv
node scripts/gerar_alimentos.mjs                         # grava o SQL (com o próximo número, se o 027 já foi aplicado)
```

A extração lê as colunas pela posição no texto, tira o número de nota grudado no fim do valor e para se não achar os
597 alimentos.

## A regra do vazio

`NA` (não aplicável), `Tr` (traço), `*` (análise a refazer) e a célula em branco (análise não feita) viram **vazio**,
nunca zero. Vazio quer dizer "a base não sabe": a lupa de sódio fica vazia sem o sódio, e a soma do dia conta o item
sem aquele número e marca o total como incompleto.

**Limite conhecido:** o leite de vaca integral (458) tem `*` na energia, na proteína, no carboidrato e nos lipídios na
própria TACO. Esses quatro ficam vazios; quem registrar o leite integral vê a refeição sem esses números até uma fonte
nova (ou o rótulo, pelo código de barras do PR 21b).

## A conferência à mão (18 alimentos, mais uma célula em branco)

Conferidos linha a linha contra o texto da TACO: 1 (arroz integral cozido), 53 (pão francês), 91 (batata inglesa
cozida), 116 (couve refogada), 182 (banana prata), 214 (laranja pêra), 260 (azeite extra virgem), 319 (sardinha em
óleo), 410 (peito de frango grelhado), 458 (leite integral, os quatro `*`), 471 (café), 488 (ovo cozido), 494 (açúcar
refinado), 518 (shoyu, 5024 mg de sódio), 524 (maionese), 540 (feijoada), 561 (feijão carioca cozido) e 589
(castanha-do-Brasil), e o 160 (purê de tomate), com a célula de lipídios em branco. O teste
`testes/sql/comida.sql` confere de novo parte deles no banco.

## Como uma medida entra

Uma medida do IBGE só entra num alimento da TACO quando:

1. o alimento e a preparação do IBGE são os mesmos da TACO (arroz cozido com arroz cozido, nunca com arroz cru);
2. o texto de referência do IBGE nomeia a mesma medida (o script recusa, por exemplo, uma "colher de sopa" cuja
   referência fala em "pedaço");
3. a medida é de uso caseiro claro. Fora ficaram as referências só em "pedaço" ou "porção" (o cuscuz saiu por isso) e
   as que dariam duas medidas com o mesmo nome no mesmo alimento (fica a mais comum).

Saíram na revisão, por fugirem da regra 1: a "unidade pequena" da manga Tommy (231), que vinha da manga espada, e a
"unidade" da torrada de pão francês (63), que vinha da torrada industrializada.

O nome da medida é o do IBGE em minúsculas; "Colher de arroz/servir" vira "colher de servir". Nos líquidos, a medida é
em ml. O alimento sem medida aparece só em gramas.

## A família e as marcas

Ficam no `scripts/gerar_alimentos.mjs`, cada regra com a frase de onde veio:

- **Família** (para as trocas): os nomes e os exemplos da seção 2 do
  [ideias-refeicao.md](../../conhecimento/nutricao/ideias-refeicao.md). Entra quem é um dos exemplos ou está no grupo da
  TACO de mesmo nome; o doce, a calda, o xarope, o concentrado, a farinha e o industrializado ficam sem família.
- **Fonte de ferro, de cálcio, leguminosa, fruta ou verdura e tempero:** "Os grupos que o app conta" e "Como cada
  registro conta" do [grupos-semana.md](../../conhecimento/micronutrientes/grupos-semana.md). O suco e o tempero
  (salsa e cebolinha) não contam como fruta ou verdura.
- **Origem animal:** carnes, peixes, ovos, leite e derivados, mel e manteiga ficam marcados; o resto fica vazio (não
  sabe), nunca "não". Os alergênicos ficam vazios: não há regra escrita (DEC-198: o CRN escreve).
- **Líquido:** as bebidas, os sucos, o leite fluido, a bebida láctea, o extrato de soja fluido e o leite de coco. A lupa
  de sódio usa o corte de 300 mg por 100 ml neles e de 600 mg por 100 g no resto
  ([sodio-lupa.md](../../conhecimento/micronutrientes/sodio-lupa.md)).

## O Open Food Facts (os produtos do código de barras)

Os produtos embalados não estão nesta pasta: entram um a um, quando alguém lê o código de barras (workflow 32,
`sql/028_codigo_barras.sql`, DEC-184), com a fonte `off` e a porção do rótulo como a medida "porção".

- **Fonte:** Open Food Facts, a API v2 de leitura (`world.openfoodfacts.org/api/v2/product/<código>`), sem login, com
  o User-Agent do Toada. Só o código sai do Toada.
- **Licença:** o banco do Open Food Facts é ODbL 1.0, e cada dado, DbCL 1.0. A tela que mostra um produto dele mostra
  "Dados do produto: © Open Food Facts contributors, sob a licença ODbL." A base do Toada não é publicada; se um dia
  for, o que veio do Open Food Facts sai sob a ODbL (DEC-198). As fotos dos produtos (CC BY-SA) não são usadas.
- **O que entra:** os números por 100 g (ou 100 ml), com o sódio e os minerais passados de g para mg; o que falta, não
  é número ou passa do teto da coluna fica vazio, nunca zero. Os alergênicos não entram (DEC-198, até a regra do CRN).
