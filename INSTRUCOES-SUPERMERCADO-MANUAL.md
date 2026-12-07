# Atualização — Cadastro manual de notas de supermercado

## O que mudou
- Removidos do fluxo de supermercado os leitores de código de barras, QR Code, chave de acesso e importação de XML.
- O cadastro agora é um formulário manual: estabelecimento, CNPJ opcional, data, número da nota opcional e observações.
- Os produtos são adicionados um por vez, com quantidade, unidade, preço unitário e desconto.
- O sistema calcula o total dos itens e compara com o total informado na nota.
- Se houver diferença, é necessário revisar ou confirmar explicitamente que ela foi conferida.
- Ao concluir, é criada uma despesa em Lançamentos com a descrição `Supermercado — Nome do estabelecimento` e o valor total da nota.
- O lançamento tem um botão **Ver supermercado** para abrir a nota e seus produtos.
- A aba Supermercado mantém o histórico de notas e os detalhes de cada compra.

## Instalação
1. Substitua os arquivos do projeto pelos arquivos desta pasta e publique no GitHub Pages.
2. No Supabase, abra **SQL Editor** e execute `ATUALIZACAO-NOVAS-FUNCOES.sql` (migração consolidada de supermercado, desafios e correção da Família).
3. Depois da publicação, faça `Ctrl + F5` no site.

A migração é compatível com as tabelas `grocery_purchases` e `grocery_items` criadas pela versão anterior do módulo. Ela adiciona as colunas que faltam e ajusta as políticas de acesso.

## Como usar
1. Abra **Supermercado** no menu ou clique em **Compras de supermercado** na aba Lançamentos.
2. Informe o estabelecimento e a data. O CNPJ é opcional.
3. Preencha os dados de um produto e clique em **Adicionar produto**. Repita para os demais itens.
4. Informe o total impresso na nota e confira a soma calculada automaticamente.
5. Clique em **Conferir e concluir nota**. A compra é salva no histórico e o lançamento financeiro é criado.

Se excluir uma nota pelo detalhe dela, o sistema também tenta excluir o lançamento financeiro vinculado.
