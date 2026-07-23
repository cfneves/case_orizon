# Auditoria dos valores — modelo Power BI

Validação feita por consulta DAX direta no modelo aberto. Todos os valores conferem.

## 1. Por mês (indicadores executivos) — números do case preservados

| Mês | Atendimentos | Var. Atend. | SLA | Var. SLA | Satisfação | Var. Satisf. | Status |
|-----|-------------:|------------:|----:|---------:|-----------:|-------------:|--------|
| Jan | 12.000 | — | 95% | — | 90% | — | OK |
| Fev | 14.000 | +16,7% | 92% | −3 p.p. | 88% | −2 p.p. | OK |
| Mar | 15.500 | +10,7% | 89% | −3 p.p. | 85% | −3 p.p. | Atenção |
| Abr | 17.000 | +9,7% | 84% | −5 p.p. | 82% | −3 p.p. | **Crítico** |

## 2. Por unidade (após alocação Mês × Unidade)

| Unidade | Atendimentos | SLA | Satisfação | Tempo médio | Ranking | Status |
|---------|-------------:|----:|-----------:|------------:|:-------:|--------|
| Joinville | 20.475 | 92% | 88% | 11,5h | 1º | OK |
| Florianópolis | 23.400 | 90% | 86% | 16h | 2º | OK |
| Blumenau | 14.625 | 88% | 84% | 30h | 3º | Atenção |
| **Total empresa** | **58.500** | **90%** | **86,25%** | **17h** | — | OK |

## 3. O ponto que você levantou: 17.000 vs 58.500

Ambos estão **corretos** — é contexto de filtro:
- **58.500** = SOMA dos 4 meses (Jan+Fev+Mar+Abr). É o que o card mostra **sem filtro de mês**.
- **17.000** = só **Abril** (o mês vigente). É o que o mockup mostra.

### Correção aplicada — medidas "mês vigente"
Para o card mostrar **17.000** (último mês) automaticamente, **sem** filtrar a página inteira
(o que quebraria o gráfico de tendência), criei uma pasta de medidas
`KPIs (mês vigente)` que retornam sempre o valor do último mês no contexto:

| Card (KPI) | Medida a usar | Valor | Gráfico usa |
|---|---|---:|---|
| Atendimentos | `Atendimentos (mês vigente)` | 17.000 | `Atendimentos` (por mês) |
| ↳ delta | `Var. Atendimentos (mês vigente)` | +9,7% | — |
| SLA médio / SLA atual | `SLA médio (mês vigente)` | 84% | `SLA médio` (por mês) |
| ↳ delta | `Var. SLA (mês vigente, p.p.)` | −5 p.p. | — |
| Satisfação | `Satisfação (mês vigente)` | 82% | `Satisfação` (por mês) |
| ↳ delta | `Var. Satisfação (mês vigente, p.p.)` | −3 p.p. | — |
| Status operacional | `Status (mês vigente)` | Crítico | — |

**Regra de ouro:**
- **Cards de KPI** → use as medidas `... (mês vigente)` (mostram o último mês).
- **Gráficos de tendência / barras por mês** → use as medidas base (`Atendimentos`, `SLA médio`, `Satisfação`), que dão o valor de cada mês no eixo.

Validado: essas medidas também respondem ao slicer de Unidade
(ex.: Blumenau + mês vigente → 4.250 · SLA 82% · Status Crítico).

## 4. Medidas transacionais (base Fato_Atendimentos)

| Medida | Valor (total) | Confere? |
|---|---:|:---:|
| Qtd Atendimentos | 5 registros | ✓ |
| Tempo médio de resolução (h) | 17h | ✓ (12+20+8+30+15)/5 |
| Melhor unidade | Joinville (11,5h) | ✓ |
| Pior unidade | Blumenau (30h) | ✓ |
| Ranking (Joinville/Floripa/Blumenau) | 1 / 2 / 3 | ✓ |

## 5. Fato unificado — cross-filtragem total (Mês × Unidade × Tipo)

Para o painel filtrar **tudo** por Unidade, Tipo e Período ao mesmo tempo, todas as
métricas passaram para um **fato único** `Fato_Indicadores` no grão **Mês × Unidade × Tipo**
(24 linhas, ver `dados/Fato_Indicadores.csv`), ligado às 3 dimensões. Substitui a antiga
`Indicadores_Executivos`.

- **Totais da empresa preservados:** Jan 12.000/95%/90% … Abr 17.000/84%/82%.
- **Volume:** peso por unidade (Flo 40% · Joi 35% · Blu 25%) × tipo (Consulta 60% · Exame 40%).
- **SLA/Satisfação por unidade:** Joinville +2 p.p., Florianópolis 0, Blumenau −2 p.p.
- **Tempo por unidade × tipo:** Blumenau pior, Joinville melhor, Exame > Consulta, subindo ao
  longo dos meses (Jan→Abr) acompanhando a pressão de volume.

**Testes de cross-filtragem (validados):**
- Filtrar mês → Tempo médio e Melhor/Pior respondem por mês (Joinville/Blumenau em cada mês).
- Filtrar Tipo → Exame 23,5h vs Consulta 16,2h.
- Combinado (Blumenau + Abr + Consulta) → Atendimentos 2.550 · Tempo 33,5h.
- Mês sem dado (Mai–Dez) → Melhor/Pior em branco (sem bug de listar todas).

> *É um dataset modelado: o case só forneceu agregados. Para a entrega oficial com apenas os
> dados do enunciado, dá para reverter — é só avisar.*
