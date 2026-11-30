# Atualização — navegação, inteligência financeira e planos

## O que foi alterado
- Atalhos diários reorganizados em Início, Lançamentos, Veículos e Hora extra.
- A navegação lateral prioriza os módulos de uso diário e mantém as demais áreas agrupadas.
- Removido o botão de ordenar da barra do menu; a personalização continua em Configurações.
- Configurações de navegação incluem quatro atalhos principais configuráveis no mobile, visibilidade, ordem e posição.
- Painel financeiro de insights acrescentado à Central Financeira, Painel Plus, Relatórios e Calendário: resumo do mês, seis meses de tendência, comparação de despesas, gastos por categoria vs histórico, projeção do mês, média móvel e contas próximas.
- Acesso rápido no Início inclui Veículos, Hora Extra, Calendário e Central Financeira.
- Botão Sair também no cabeçalho para facilitar no celular.
- Login rápido guarda apenas o e-mail se o usuário marcar a opção; a senha não é salva. O Supabase já restaura sessões persistentes automaticamente.
- Planos atualizados com informações dos módulos recentes. Toggle mensal/anual; preços sugeridos: Premium R$ 9,90/mês ou R$ 99/ano; Completo R$ 19,90/mês ou R$ 199/ano (aprox. 17% de desconto anual).

## Limitações de cobrança
Checkout anual não foi integrado a gateway: CTA anual direciona ao suporte WhatsApp com o plano e período preenchidos. Configure links de checkout mensal/anual no bloco `PLAN_CONFIG` quando o gateway estiver disponível.

## Dados e migrações
Não há SQL novo nesta atualização. Os insights usam lançamentos, contas e dados já carregados pelo app.
