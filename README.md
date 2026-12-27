# Mondas

DataFrames e séries em Moi para análise de tabelas em memória.

## Instalação

Use uma distribuição do Moil com `moilang.library.runtime.files.Files` e o cliente mpkg. Em um projeto com `root.package=example` em `moislang.properties`, execute

```sh
export MOIL_REGISTRY=https://pub-aad4f2f2b08d47fe9c3ea1c04b421152.r2.dev
mpkg add mondas 0.1.0
mpkg fetch --offline
```

Salve como `Main.moi` e execute `moil run Main.moi`.

```moi
package example
import mondas.Mondas

func main(): int {
    let md = Mondas()
    let sales = md.csv("city,qty\nSalvador,10\nIlheus,2\nSalvador,4\n")
    if sales.error != "" { return 1 }
    let totals = sales.groupSum("city", "qty")
    if totals.error != "" { return 2 }
    let ranked = totals.sortByInt("qty", false)
    if ranked.at(0, "qty") != "14" { return 3 }
    return 0
}
```

## Leitura

| Arquivo | Texto em memória | Formato |
| --- | --- | --- |
| `md.readCsv(path)` | `md.csv(text)` | Vírgula, aspas duplicadas, campos multilinha, LF ou CRLF |
| `md.readTsv(path)` | `md.tsv(text)` | Tabulações e as mesmas regras de aspas |
| `md.readJson(path)` | `md.json(text)` | Array de objetos planos. Colunas na ordem da primeira ocorrência. Chaves ausentes e null viram campos vazios |
| `md.readXlsx(path)` | | Lê xl/worksheets/sheet1.xml. Use `md.readSheet(path, 2)` para sheet2.xml |

Verifique `df.error` antes de usar o resultado. Uma string vazia indica sucesso. Os cabeçalhos devem ser únicos e preenchidos. A primeira linha fornece os nomes em CSV, TSV e XLSX.

XLSX aceita ZIP convencional armazenado ou DEFLATE, XML sem prefixos, textos compartilhados e inline, valores numéricos brutos e valores de fórmulas já calculados. O número identifica o arquivo interno, independentemente da ordem visual das abas. Não aplica estilos, conversão de datas, recálculo ou validação completa de XML e CRC. Linhas omitidas no XML não são sintetizadas. Limite de 4 MiB por parte XML descompactada e um milhão de células para JSON e XLSX. Use arquivos confiáveis de pequeno porte.

## Operações

- `rows()`, `columns()`, `indexOf(name)`, `at(row,name)` e `column(name)` usam índices a partir de zero. Uma coluna desconhecida resulta em índice -1 ou série vazia. Acesso inválido no DataFrame retorna texto vazio.
- `head(n)`, `select(["a","b"])`, `filterEq(name,value)` e `dropNA()` retornam novas tabelas. Campos vazios representam dados ausentes.
- `sortByInt(name,ascending)` mantém empates na ordem original e coloca ausentes no fim. `groupSum(key,name)` preserva a ordem dos grupos. Ambas rejeitam texto não inteiro na coluna numérica.
- `toCsv()` devolve texto com cabeçalho e LF. Os dados ficam em strings, inclusive decimais JSON.
- Em uma série use `size()`, `count()` (preenchidos), `at(i)` com índice válido e `fillNA(value)`. Confira `numeric()` antes de `sum()`, `meanInt()`, `min()` e `max()`. As reduções ignoram ausentes, tratam texto inválido como zero e retornam zero sem dados. A média trunca a parte fracionária. Use inteiros e somas dentro da faixa de int.

## Testes

`make test` executa os contratos na VM. `make native` compila e executa o binário. `make integration` publica num registro temporário, instala o pacote em outro projeto, verifica o cache offline e executa os contratos nele. Para selecionar ferramentas use caminhos absolutos nas variáveis MOIL e MPKG.
