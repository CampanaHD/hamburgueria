# Atualização — estoque de peças e data de transferência

1. Antes de publicar os arquivos, abra o Supabase → SQL Editor.
2. Execute `ATUALIZACAO-ESTOQUE-PECAS-TRANSFERENCIAS.sql`.
3. Publique o conteúdo da pasta `salario-inteligente` no GitHub Pages, substituindo os arquivos anteriores.
4. Atualize o site com Ctrl+F5.

## Como registrar uma peça
- Em Veículos → Manutenção, use **Registrar peça comprada**.
- Informe veículo, peça, quantidade, data, valor, fornecedor e forma de pagamento/cartão.
- A compra entra em Lançamentos/Contas uma única vez, na data da compra. A peça fica marcada como **Em estoque**.
- Quando instalar, crie uma manutenção e selecione a peça em **Usar peça já comprada**. O sistema registra a manutenção com valor zero, vincula a peça e não gera nova despesa.

## Transferências
Em Contas bancárias → Transferir, agora é possível escolher a data no calendário, além da conta de destino, valor e observação. A movimentação respeita a data escolhida.

A validação feita nesta entrega é estática (sintaxe e integridade do ZIP); não houve teste conectado à conta Supabase do usuário.
