# Correção da exibição de cartões e parcelas futuras

## O que foi corrigido
- A lista visual principal de Lançamentos é montada em `abas.js`; agora ela também exclui parcelas de cartão com data futura.
- O filtro é aplicado antes dos totais, contadores, gráficos e agrupamentos da lista, evitando que parcelas futuras contaminem os indicadores do histórico.
- Compras no crédito passam a exibir o nome do cartão junto de “Pagamento: Crédito”, usando o vínculo `card_id` e, como alternativa de compatibilidade, a anotação `Cartão: Nome`.
- O formulário salva o `card_id` escolhido e registra o nome do cartão nas observações para facilitar a identificação em históricos antigos.
- A data atual é montada em formato ISO local (`AAAA-MM-DD`), evitando comparações incorretas entre datas.

## Atualização
Substitua os arquivos do projeto pelos arquivos deste pacote e publique novamente no GitHub Pages. Depois, faça uma atualização forçada do navegador (Ctrl+F5) para evitar que arquivos JavaScript antigos fiquem no cache.

## Registros antigos
Para uma compra antiga que foi salva sem `card_id` e sem anotação do cartão, abra **Lançamentos > Editar**, selecione novamente **Crédito** e o cartão correto e salve. A associação não pode ser deduzida com segurança se nunca foi armazenada.

## Observação
A correção de parcelas futuras afeta a lista principal de Lançamentos e seus indicadores. Os registros futuros permanecem no banco e continuam disponíveis no módulo Cartões para projeção das faturas.
