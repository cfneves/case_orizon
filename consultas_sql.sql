/* ============================================================
   PARTE 1 - ANÁLISE DE DADOS E SQL
   Base: tabela transacional Atendimento (dados/Atendimento.csv)
   ============================================================ */

/* ------------------------------------------------------------
   Questão 1
   Unidade, quantidade de atendimentos, tempo médio de resolução,
   ordenado da maior para a menor quantidade de atendimentos.
   ------------------------------------------------------------ */
SELECT
    Unidade,
    COUNT(AtendimentoID)     AS QtdAtendimentos,
    AVG(TempoResolucaoHoras) AS TempoMedioResolucao
FROM Atendimento
GROUP BY Unidade
ORDER BY QtdAtendimentos DESC;


/* ------------------------------------------------------------
   Questão 2
   Unidades cujo tempo médio de resolução é superior à média
   geral de todas as unidades.

   Nota de fundamentação: "média geral" pode ser lida de duas formas
   - (a) média de TODOS os atendimentos, ponderada por volume: 17h
         (12+20+8+30+15)/5 -> é a que esta consulta usa (AVG global).
   - (b) média das médias por unidade, não ponderada: (16+11,5+30)/3 ~= 19,17h
         (Florianópolis 16h, Joinville 11,5h, Blumenau 30h).
   Neste dataset o resultado é o mesmo nas duas leituras (só Blumenau,
   30h, fica acima em ambos os casos), mas a escolha importa em bases
   maiores/desbalanceadas: (a) é sensível ao volume de cada unidade,
   (b) trata todas as unidades com peso igual. Optei por (a) — média
   global — por ser a leitura mais direta de "média geral de todas as
   unidades" e a mais comum em SQL puro (AVG sobre a tabela toda).
   ------------------------------------------------------------ */
SELECT
    Unidade,
    AVG(TempoResolucaoHoras) AS TempoMedioUnidade
FROM Atendimento
GROUP BY Unidade
HAVING AVG(TempoResolucaoHoras) > (
        SELECT AVG(TempoResolucaoHoras)
        FROM Atendimento
    )
ORDER BY TempoMedioUnidade DESC;


/* ------------------------------------------------------------
   Questão 3  ***  WINDOW FUNCTION  ***
   Ranking dos atendimentos por tempo de resolução DENTRO de
   cada unidade.
   - PARTITION BY Unidade  -> reinicia o ranking a cada unidade
   - ORDER BY ... DESC      -> maior tempo recebe posição 1
   - RANK()                 -> preserva empates
                              (usar ROW_NUMBER() p/ posição única)
   ------------------------------------------------------------ */
SELECT
    Unidade,
    AtendimentoID,
    TempoResolucaoHoras,
    RANK() OVER (
        PARTITION BY Unidade
        ORDER BY TempoResolucaoHoras DESC
    ) AS RankingTempoResolucao
FROM Atendimento
ORDER BY Unidade, RankingTempoResolucao;
