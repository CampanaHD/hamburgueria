# Recuperação Veículos e Hora Extra

Esta atualização recupera recursos avançados removidos/simplificados.

## Veículos
- Relatórios avançados de abastecimento: gasto, litros, preço médio, consumo, custo por km e comparativo mês atual/anterior.
- Gráficos de 12 meses, preço/L e eficiência (km/L).
- Comparativo entre veículos, abastecimento mais recente x anterior, histórico tanque-cheio a tanque-cheio, ranking de postos e CSV.
- Painel de ritmo/intervalos e gasto por dia da semana.
- Diário de KM, trajetos e previsão do próximo abastecimento continuam disponíveis.

## Hora Extra
- Registro diário de ponto, intervalo real ou fixo, pausas, adicional por tipo de dia e DSR.
- Relatórios por ciclo, tendência e dias da semana.
- Nova tela **Comparar dias** com ranking, barras por dia da semana, média diária e valores estimados.
- Metas de horas ou valor, recomendação de ritmo, salário/benefícios, 13º e calculadora de férias.
- Recuperadas as telas de férias: data de admissão, períodos aquisitivos, prazo concessivo, registro de férias gozadas/vendidas e histórico.
- Configurações de jornada, fechamento do ciclo, divisor e intervalo.

## Banco de dados
Execute `ATUALIZACAO-HORAEXTRA-RECUPERACAO.sql` no Supabase se as tabelas `overtime_extra_settings` e `overtime_vacations` ainda não existirem.
A atualização completa também inclui os comandos de criação dessas tabelas e políticas RLS.

As configurações e registros de férias têm fallback local, e a tela de férias permite enviar registros locais para a nuvem após aplicar a migração.
