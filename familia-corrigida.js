/* Ciclo de vida dos grupos familiares: evita reaproveitar vínculos e histórico de grupos encerrados. */
(()=>{
  const notify=m=>typeof toast==='function'?toast(m):alert(m);
  const oldLoadFamily=window.loadFamily;
  if(typeof oldLoadFamily==='function') window.loadFamily=async function(){
    if(!user||!sb)return;
    const cleanup=await sb.rpc('cleanup_my_family_state');
    if(cleanup.error) console.warn('Limpeza de vínculos familiares:',cleanup.error.message);
    const pr=await sb.from('profiles').select('family_code,full_name,email').eq('id',user.id).maybeSingle();
    if(!pr.error&&pr.data){profile={...profile,...pr.data};}
    await oldLoadFamily.apply(this,arguments);
  };
  window.createFamily=async function(){
    if(!user||!sb)return;
    const {data,error}=await sb.rpc('create_family_group');
    if(error)return notify('Não foi possível criar o grupo: '+error.message);
    profile.family_code=data||profile.family_code;
    await loadFamily(); renderPage();
    notify('Novo grupo criado. Ele começa sem integrantes adicionais e sem lançamentos antigos.');
  };
  window.leaveFamily=async function(){
    if(!user||!sb||!familyOwnerId)return notify('Você não está em um grupo familiar.');
    const owner=familyOwnerId;
    const own=owner===user.id;
    const msg=own?'Encerrar seu grupo? Os integrantes serão desvinculados e os lançamentos e rendas compartilhados desse grupo serão apagados. Seus lançamentos pessoais e desafios não serão afetados.':'Sair deste grupo? Os registros do grupo continuarão disponíveis para os demais integrantes.';
    if(!confirm(msg))return;
    const {error}=await sb.rpc('leave_family_group',{p_owner_id:owner});
    if(error)return notify('Não foi possível atualizar o grupo: '+error.message);
    await loadFamily(); renderPage();
    notify(own?'Grupo encerrado. Você poderá criar um novo grupo vazio.':'Você saiu do grupo. Agora poderá criar seu próprio grupo.');
  };
})();
