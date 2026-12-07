# Atualização — Desafios financeiros e grupos familiares

## O que foi corrigido

- A página **Desafios financeiros** voltou a ter um link próprio no menu Planejamento e no menu Mais do celular.
- O módulo de desafios foi reintegrado à versão de supermercado manual, com criação de objetivos, aportes, progresso e histórico.
- A aba Família continua permitindo registrar renda pessoal/doméstica sem precisar estar em um grupo.
- Ao encerrar um grupo do qual você é responsável, a atualização apaga os lançamentos e rendas compartilhados daquele grupo, remove os integrantes e libera a criação de um grupo novo.
- Ao sair de um grupo de outra pessoa, apenas seu vínculo é removido; o histórico continua para o responsável e os demais participantes.
- A criação e entrada em grupos agora bloqueiam vínculos ativos duplicados e limpam vínculos de grupos já encerrados.
- Lançamentos pessoais, contas, cartões, desafios e compras de supermercado não são apagados ao encerrar um grupo.

## Instalação

1. Faça backup do projeto atual.
2. Substitua os arquivos do site pelo conteúdo do ZIP.
3. No Supabase, execute `ATUALIZACAO-NOVAS-FUNCOES.sql` uma única vez no SQL Editor. O arquivo cria/atualiza as tabelas dos desafios, rendas familiares e compras manuais, além das funções de ciclo de vida do grupo.
4. Publique o site e aguarde o GitHub Pages.
5. Abra o site e pressione `Ctrl + F5`.

## Como limpar o grupo antigo

- Se você criou o grupo com seu pai e sua conta é a responsável, entre em **Família → Gerenciar grupo → Sair / encerrar grupo** e confirme. Isso encerra o grupo antigo, apaga somente o livro compartilhado e desvincula os integrantes.
- Depois clique em **Criar grupo familiar**. O novo grupo terá um novo código, sem os integrantes e lançamentos compartilhados do grupo anterior.
- Se seu pai era o responsável, use **Sair / encerrar grupo** na sua conta. Isso apenas remove seu vínculo; não apaga os dados do grupo dele. Depois você poderá criar o seu.

## Observações

A limpeza de grupo é deliberada e irreversível para os dados compartilhados do grupo encerrado. Os lançamentos financeiros pessoais de cada conta permanecem intactos. A renda pessoal cadastrada sem grupo também é preservada pela limpeza automática.
