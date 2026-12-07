# Recuperação dos módulos Veículos e Hora Extra

Esta versão mantém os recursos recentes de Compras de supermercado (cadastro manual), Desafios financeiros e Família, e restaura os módulos completos de Veículos e Hora Extra a partir do pacote anterior mais completo.

## O que foi restaurado

- Veículos: histórico e filtros, comparativos/indicadores, plano de manutenção, registro de manutenções mesmo sem próxima troca, sugestões e previsões de manutenção, frota, abastecimentos e despesas.
- Hora Extra: painel de registros, projeção de fechamento, relatórios, comparação de dias, metas por horas ou valor, salário e benefícios, férias, data de admissão, configurações de jornada/intervalo de almoço e dia de fechamento.
- Cache do navegador atualizado para forçar a carga dos arquivos novos.

## Instalação

1. Substitua os arquivos publicados pelos arquivos desta pasta `salario-inteligente`.
2. Execute `ATUALIZACAO-NOVAS-FUNCOES.sql` no SQL Editor do Supabase. O script inclui a criação idempotente das tabelas `overtime_extra_settings` e `overtime_vacations`, usadas pelas configurações avançadas e pelo histórico de férias.
3. Publique o site e pressione `Ctrl + F5`.

Não apague tabelas existentes. A migração usa `CREATE TABLE IF NOT EXISTS` e recria apenas as políticas específicas dessas duas tabelas.

## Validação realizada

- `node --check` em todos os arquivos JavaScript.
- Integridade do ZIP verificada com `unzip -t`.
- Confirmada a presença dos módulos recentes de supermercado manual e desafios/família.
- Não foi possível executar gravações reais na conta Supabase nem validar dados de produção nesta sessão.
