# Ajuste de categorias — Cartões e Lançamentos

## O que mudou
- O campo Categoria do formulário de compras no cartão agora é uma lista suspensa alimentada pelas categorias ativas do sistema, incluindo categorias personalizadas cadastradas em Configurações.
- Ao editar uma compra antiga, se a categoria não estiver mais ativa, ela continua disponível para preservar o registro.
- Na lista de Lançamentos, os identificadores agora deixam explícito o que é **Categoria**, **Conta** e **Pagamento**. Assim, por exemplo, Nubank aparece como conta utilizada, sem ser confundido com a categoria do gasto.
- A gravação mantém categoria e conta em campos separados (`category` e `account_id`).

## Instalação
Substitua os arquivos do projeto pelo conteúdo deste ZIP no GitHub Pages e atualize o navegador com Ctrl + F5. Não há alteração de banco de dados e não é necessário executar SQL.
