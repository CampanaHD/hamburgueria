# Correção de cartão de crédito e parcelas futuras

## O que foi ajustado
- Ao salvar um lançamento pago com forma **Crédito**, o cartão escolhido no campo **Cartão de crédito** é gravado explicitamente em `transactions.card_id`.
- O formulário impede salvar uma compra no crédito sem selecionar um cartão quando a coluna `card_id` está disponível.
- O histórico de Lançamentos e o bloco de últimos lançamentos do Início deixam de exibir parcelas futuras de compras de cartão. A parcela cuja data já chegou continua aparecendo normalmente.
- As parcelas futuras continuam armazenadas no banco e continuam disponíveis para o planejamento e para a área **Cartões**, que é onde devem ser acompanhadas.

## Como atualizar
1. Faça backup da pasta/site atual.
2. Extraia o ZIP e publique os arquivos substituindo a versão anterior.
3. Não é necessário executar SQL adicional para estas duas correções, desde que a estrutura já tenha a coluna `transactions.card_id` e as tabelas `credit_cards` e `card_purchases` usadas pelo módulo de cartões.
4. Para corrigir um lançamento antigo cujo cartão não foi gravado, abra **Lançamentos → Editar**, selecione novamente **Crédito → Nubank** e salve. O nome do cartão não pode ser recuperado automaticamente se o registro antigo não guardou `card_id` nem o nome do cartão nas observações.

## Observação
As parcelas futuras não são apagadas nem canceladas: apenas deixam de aparecer como movimentações já realizadas no histórico principal. Elas permanecem na área de Cartões/planejamento.
