# GUIA DE VISUAIS — Performance Operacional (Power BI)

Guia campo a campo para montar cada página seguindo o layout do HTML de referência.
Convenção de cor: **fx** = ícone de formatação condicional → **Estilo de formato: "Valor do campo"** → escolher a medida de cor.

Dimensões para eixos/slicers:
`Dim_Unidade[Unidade]` · `Dim_TipoAtendimento[TipoAtendimento]` · `Dim_Tempo[MesAno]` (eixo) / `Dim_Tempo[Data]` (período).

---

## 🟦 PÁGINA 1 — VISÃO ESTRATÉGICA (Diretoria)

**Slicers (rail):** apenas `Dim_Tempo[MesAno]` (período). *(Diretoria = consolidado; sem Unidade.)*

### KPIs (cards)
| Card | Valor | Sub-texto / delta | Cor |
|---|---|---|---|
| Atendimentos | `Atendimentos (mês vigente)` | `Var. Atendimentos (mês vigente)` | delta: `Var. Atendimentos cor` (neutro) |
| SLA médio | `SLA médio (mês vigente)` | `Var. SLA (mês vigente, p.p.)` + texto "meta 90%" | delta: `Var. SLA cor` |
| Satisfação | `Satisfação (mês vigente)` | `Var. Satisfação (mês vigente, p.p.)` | delta: `Var. Satisfação cor` |
| Status operacional | `Status (mês vigente)` | `Status contexto (mês vigente)` | valor: `Status cor` |

### Gráficos
| Visual | Eixo | Valores | Cor |
|---|---|---|---|
| Tendência de SLA e Satisfação (linhas) | `Dim_Tempo[MesAno]` | `SLA médio` + `Satisfação` | linhas: azul (SLA) / laranja (Satisfação) |
| Volume de atendimentos (colunas) | `Dim_Tempo[MesAno]` | `Atendimentos` | azul |

---

## 🟦 PÁGINA 2 — VISÃO ANALÍTICA (Gestores)

**Slicers (rail):** `Dim_Unidade[Unidade]` · `Dim_TipoAtendimento[TipoAtendimento]` · `Dim_Tempo[MesAno]`.

### KPIs (cards)
| Card | Valor | Sub-texto | Cor |
|---|---|---|---|
| Melhor unidade | `Melhor unidade` | `Melhor unidade · detalhe` (11,5h · ranking 1º) | `Melhor unidade cor` (verde) |
| Pior unidade | `Pior unidade` | `Pior unidade · detalhe` (30h · ranking 3º) | `Pior unidade cor` (vermelho) |
| Tempo médio geral | `Tempo médio de resolução (h)` | `Qtd de unidades` (3 unidades) | neutro |
| SLA atual | `SLA médio (mês vigente)` | `SLA atual · detalhe` (abr · crítico) | `Status cor` |

### Gráficos e tabelas
| Visual | Eixo / Linhas | Valores / Colunas | Cor |
|---|---|---|---|
| Comparativo entre unidades (barras) | `Dim_Unidade[Unidade]` | `Tempo médio de resolução (h)` | barras: `Cor por desempenho (unidade)` |
| Alertas de SLA (tabela) | Colunas: `Dim_Tempo[MesAno]` · `SLA médio` · `Situação (alerta)` | — | col. Situação: `Status cor (por mês)` |
| Detalhamento por unidade (matriz) | Linhas: `Dim_Unidade[Unidade]` | `Qtd Atendimentos` · `Tempo médio de resolução (h)` · `Ranking por tempo (unidade)` | opcional: `Cor por desempenho (unidade)` |

---

## 🟦 PÁGINAS 3 a 6 — Documentação (texto/imagem)
Modelagem & DAX · SQL · Análise de Negócio · Índice — **não usam medidas**. São caixas de texto / imagens (o conteúdo está no HTML de referência e no README).

---

## 📁 Medidas por pasta (no Power BI)

**Aba 1 · Visão Estratégica**
`Atendimentos` · `Var. Atendimentos (mês ant.)` · `SLA médio` · `Var. SLA (p.p.)` · `Satisfação` · `Var. Satisfação (p.p.)` · `Status operacional`
› subpasta **KPIs (mês vigente):** `Atendimentos (mês vigente)` · `Var. Atendimentos (mês vigente)` · `SLA médio (mês vigente)` · `Var. SLA (mês vigente, p.p.)` · `Satisfação (mês vigente)` · `Var. Satisfação (mês vigente, p.p.)` · `Status (mês vigente)` · `Status contexto (mês vigente)`

**Aba 2 · Visão Analítica**
`Qtd Atendimentos` · `Tempo médio de resolução (h)` · `Ranking por tempo (unidade)` · `Var. Qtd Atendimentos (mês ant.)` · `Melhor unidade` · `Pior unidade` · `Situação (alerta)`
› subpasta **Detalhe dos cards:** `Melhor unidade · detalhe` · `Pior unidade · detalhe` · `Qtd de unidades` · `SLA atual · detalhe`

**Formatação (cores)**
`Status cor` · `Status cor (por mês)` · `Cor por desempenho (unidade)` · `Melhor unidade cor` · `Pior unidade cor` · `Var. SLA cor` · `Var. Satisfacao cor` · `Var. Atendimentos cor`

---

## 🎨 Como aplicar qualquer cor (padrão)
1. Selecione o visual/card/coluna.
2. Formatar → propriedade de **Cor** (fonte do valor, barras, ou fonte da coluna) → **fx**.
3. **Estilo de formato: "Valor do campo"** (não "Regras").
4. Escolha a medida de cor da tabela acima → **OK**.

## 📌 Regras de contexto (por que os números batem)
- **Cards de KPI** usam as medidas `... (mês vigente)` → mostram o último mês (ex.: Abril 17.000 / 84% / 82% / Crítico).
- **Gráficos por mês** usam as medidas base → valor de cada mês no eixo.
- **Tempo / Ranking / Melhor / Pior / Qtd (contagem)** vêm da amostra transacional (estáveis por unidade; respondem a Unidade e Tipo).
- **Atendimentos (volume) / SLA / Satisfação** vêm do fato unificado (respondem a Mês + Unidade + Tipo).
