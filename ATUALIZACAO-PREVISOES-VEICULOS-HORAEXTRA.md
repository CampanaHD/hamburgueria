# Atualização — previsões de manutenção e horas extras

## Veículos
- A aba Manutenção lista todos os lançamentos do tipo manutenção, mesmo sem próxima troca cadastrada.
- Mantém status de vencimento quando existe km/data prevista.
- Inclui recomendações iniciais por faixa de quilometragem para categorias sem histórico.
- As recomendações são estimativas e devem ser confirmadas pelo manual do veículo/oficina.

## Hora Extra
- Inclui previsão de fechamento do mês atual em horas e valor bruto.
- Usa média dos dias registrados no mês; quando ainda não há registros, usa os últimos três meses como referência.
- Projeta os dias restantes de segunda a sábado, sem domingos.
- A previsão é recalculada após cada registro e fica identificada como estimativa.

Não exige migração SQL: utiliza os registros e campos já existentes.
