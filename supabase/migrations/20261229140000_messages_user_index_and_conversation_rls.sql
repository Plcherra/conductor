-- Speed up per-user message lookups and keep writes inside the owner's conversations.

create index if not exists messages_user_id_idx
  on public.messages (user_id);

do $$
begin
  if not exists (
    select 1
    from pg_indexes
    where schemaname = 'public'
      and tablename = 'messages'
      and (
        indexdef ilike '%(conversation_id)%'
        or indexdef ilike '%(conversation_id,%'
      )
  ) then
    create index messages_conversation_id_idx
      on public.messages (conversation_id);
  end if;
end
$$;

drop policy if exists messages_own on public.messages;
drop policy if exists messages_select_own on public.messages;
drop policy if exists messages_delete_own on public.messages;
drop policy if exists messages_insert_own on public.messages;
drop policy if exists messages_update_own on public.messages;

create policy messages_select_own on public.messages
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy messages_delete_own on public.messages
  for delete to authenticated
  using ((select auth.uid()) = user_id);

create policy messages_insert_own on public.messages
  for insert to authenticated
  with check (
    (select auth.uid()) = user_id
    and exists (
      select 1
      from public.conversations
      where conversations.id = messages.conversation_id
        and conversations.user_id = (select auth.uid())
    )
  );

create policy messages_update_own on public.messages
  for update to authenticated
  using (
    (select auth.uid()) = user_id
    and exists (
      select 1
      from public.conversations
      where conversations.id = messages.conversation_id
        and conversations.user_id = (select auth.uid())
    )
  )
  with check (
    (select auth.uid()) = user_id
    and exists (
      select 1
      from public.conversations
      where conversations.id = messages.conversation_id
        and conversations.user_id = (select auth.uid())
    )
  );
