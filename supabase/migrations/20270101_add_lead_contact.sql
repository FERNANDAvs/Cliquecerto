-- Clique Certo: permitir que o formulário guarde telefone OU e-mail de retorno.
alter table public.leads
  add column if not exists contact text;

alter table public.leads
  alter column email drop not null;

drop policy if exists "Public can submit leads" on public.leads;
create policy "Public can submit leads" on public.leads
  for insert to anon, authenticated
  with check (
    char_length(name) between 2 and 120
    and char_length(message) between 5 and 5000
    and (
      (email is not null and char_length(email) between 5 and 254)
      or
      (contact is not null and char_length(contact) between 5 and 254)
    )
    and status = 'novo'
    and source = 'site'
  );
