# Banco de dados e painel administrativo — Clique Certo

## Arquivos
- `supabase/schema.sql`: tabelas, índices e políticas de segurança (RLS).
- `supabase-config.js`: URL e chave pública do projeto Supabase.
- `admin/index.html`: painel administrativo em `https://cliquecerto.dev.br/admin/`.

## Configuração
1. Crie um projeto no Supabase.
2. Abra SQL Editor e execute todo o conteúdo de `supabase/schema.sql`.
3. Em Authentication > Users, crie o usuário administrativo.
4. Copie o UUID desse usuário e execute no SQL Editor:
   `insert into public.admin_users (user_id) values ('UUID_DO_USUARIO');`
5. Em Project Settings > API, copie Project URL e a chave publishable (ou anon) para `supabase-config.js`.
6. Publique a branch `feature/banco-dados-painel` após revisar/mesclar com `main`.

## Segurança
- Não coloque a chave `service_role` no site.
- RLS protege os dados; somente usuários cadastrados em `admin_users` podem ler/alterar leads e administrar o conteúdo.
- O público pode inserir contatos e ler somente projetos/serviços publicados.
- Restrinja o login administrativo a pessoas autorizadas e use senha forte.

## Próxima integração
O formulário público já existente em `index.html` precisa enviar seus campos para `public.leads`. Essa ligação será feita usando os IDs/names reais do formulário atual para preservar o layout e os efeitos existentes.
