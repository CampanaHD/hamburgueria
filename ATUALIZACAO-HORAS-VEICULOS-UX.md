# Atualização — Horas extras e Veículos

## Correção de unidade de tempo
- Os cálculos internos de ponto continuam armazenados em minutos.
- A interface formata minutos como `HhMM` (ex.: 110 minutos = 1h50).
- Relatórios, histórico por ciclo, gráficos e metas convertem minutos para horas decimais somente quando necessário.
- Corrigida a projeção mensal que multiplicava minutos por 60 novamente.

## Projeção de fechamento
- Usa a média dos dias com horas extras registrados no mês atual.
- Quando ainda não há dias com extra, usa o histórico dos últimos três meses.
- Projeta somente dias futuros de trabalho: segunda a sexta; sábado apenas se houver jornada de sábado configurada.
- Domingos e sábados sem jornada não entram na projeção.
- Dias futuros já registrados não são contados novamente.
- Exibe média diária, dias restantes, horas e valor realizados, parte estimada e memória de cálculo.
- A projeção é bruta e indicativa; feriados e folgas individuais não cadastrados não são excluídos automaticamente.

## Acabamento visual
- Painel de projeção com composição visual realizado x estimativa e memória de cálculo expansível.
- Refinamento de tipografia, cartões, abas, gráficos, campos e responsividade nas áreas Hora Extra e Veículos.
- Cache do service worker atualizado para `si-v9`.

## Observações
- Não exige migração SQL.
- A projeção é uma simulação de continuidade da média observada, não uma promessa de horas extras futuras.
