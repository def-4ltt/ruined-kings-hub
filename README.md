# Ruined Kings Hub

Plataforma web para **Ruined Kings**, um sistema de RPG de mesa próprio. Os jogadores entram com a própria conta, cuidam da ficha e jogam numa mesa virtual em tempo real com o mestre.

Site: https://ruinedkings.site

## Funcionalidades

- **Contas e papéis**: login por e-mail e senha, recuperação de senha, papéis de mestre e jogador.
- **Fichas privadas**: cada jogador vê e edita só a própria ficha. O mestre vê todas e pode entregar fichas e itens. A regra vale no banco (Row Level Security), não só na tela.
- **Mesa virtual em tempo real**: grid hexagonal que se ajusta ao mapa, tokens com retrato por faixa de vida, iniciativa e turnos, névoa de guerra, régua, área em círculo, cone e linha, dados compartilhados (com rolagem secreta do mestre) e registro do combate.
- **Presença**: quem está online aparece na mesa. Avisos de turno e de alteração na ficha.
- **Ferramentas do mestre**: antagonistas com ficha própria e a Forja de itens.

## Stack

HTML, CSS e JavaScript sem framework · Supabase (PostgreSQL, Auth, Realtime, RLS) · Hostinger

## Arquivos

| Arquivo | O que é |
|---|---|
| `hub.html` | A aplicação |
| `shim.html` | Camada de dados e login sobre o Supabase |
| `build.py` | Junta os dois em `site/index.html` com a URL e a chave pública do projeto |
| `supabase.sql` | Tabelas, papéis e regras de acesso |

## Montar

1. Crie um projeto no Supabase e rode `supabase.sql` no SQL Editor, trocando antes o e-mail do mestre.
2. `python build.py <SUPABASE_URL> <SUPABASE_ANON_KEY>`
3. Suba `site/index.html` para qualquer hospedagem estática.

Desenvolvido com apoio de IA.
