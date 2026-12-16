# KNOWEVENT

Simulador para promotores de concertos: escolhe-se um artista, uma sala e um preço de bilhete e o site prevê a ocupação, os bilhetes vendidos, a receita e o lucro. Os dados vêm do ficheiro `V5_BONDS.AI.xlsx`.

## Estrutura

```
knowevent/
├── public/               ← o que vai para o ar (o Netlify publica esta pasta)
│   ├── index.html        ← o site inteiro (HTML + CSS + JS num só ficheiro)
│   └── config.js         ← URL e chave pública do Supabase (cole aqui)
├── supabase/
│   ├── schema.sql        ← tabelas da base de dados (artistas, salas, eventos, vendas, previsões)
│   └── seed.sql          ← dados iniciais tirados da folha V5 (32 salas, 16 artistas, 19 eventos)
├── scripts/
│   └── build-config.sh   ← gera public/config.js a partir das variáveis do Netlify
├── netlify.toml          ← configuração do Netlify
├── .env.example          ← modelo das variáveis de ambiente
└── .gitignore
```

O site não precisa de servidor nem de base de dados para funcionar: abre-se `public/index.html` diretamente no browser e já funciona. Só usa a internet para carregar as fontes do Google.

---

## 1. Pôr no ar já (Netlify Drop, sem conta GitHub)

1. Vá a **https://app.netlify.com/drop** (crie conta grátis ou entre).
2. Arraste o ficheiro **`knowevent-netlify-drop.zip`** (ou a pasta `public/`) para a página.
3. Em poucos segundos recebe um endereço tipo `https://nome-aleatorio.netlify.app`.
4. Para mudar o nome: **Site configuration → Change site name** (ex.: `knowevent.netlify.app`).
5. Para atualizar mais tarde: **Deploys → arraste de novo** a pasta/zip.

> Nota: um site criado por arrastar não está ligado ao GitHub. Quando fizer o passo 2, o mais simples é criar um site novo ligado ao repositório e apagar este.

## 2. Pôr no GitHub

### Opção A, pelo browser (sem instalar nada)
1. Em **https://github.com/new** crie um repositório chamado `knowevent` (Private, sem README).
2. Na página do repositório vazio clique em **uploading an existing file**.
3. Descomprima `knowevent-repo.zip` e arraste **o conteúdo** da pasta `knowevent/` (incluindo `public/`, `supabase/`, `netlify.toml`...).
   Ficheiros que começam por ponto (`.gitignore`, `.env.example`) podem ficar escondidos no Mac/Windows: mostre ficheiros ocultos ou crie-os depois com **Add file → Create new file**.
4. Clique **Commit changes**.

### Opção B, pelo terminal
```bash
cd knowevent
git init
git add .
git commit -m "KNOWEVENT v1"
git branch -M main
git remote add origin https://github.com/SEU-UTILIZADOR/knowevent.git
git push -u origin main
```

## 3. Ligar o GitHub ao Netlify (deploy automático)

1. No Netlify: **Add new site → Import an existing project → GitHub** e escolha `knowevent`.
2. O Netlify lê o `netlify.toml` sozinho (pasta a publicar: `public`). Clique **Deploy**.
3. A partir daí, cada alteração enviada para o GitHub (`git push` ou edição no site do GitHub) atualiza o site automaticamente.

---

## 4. Base de dados: Supabase (próximo passo)

Porquê Supabase: é Postgres a sério (SQL, relações entre artistas/salas/eventos, bom para análise e para treinar o modelo), tem plano grátis, autenticação de utilizadores incluída, API automática para o site e exporta tudo para CSV/Excel. Liga-se bem ao Netlify.

### Criar a base
1. Crie conta em **https://supabase.com** → **New project** (região: *West EU (Ireland)* ou *Central EU (Frankfurt)*).
2. **SQL Editor → New query** → cole `supabase/schema.sql` → **Run**.
3. Nova query → cole `supabase/seed.sql` → **Run** (carrega os dados da folha V5).
4. Em **Table Editor** já vê as tabelas preenchidas; a vista `event_results` mostra a % de ocupação e se esgotou.

### Ligar ao site
1. **Supabase → SQL Editor → New query** → cole `supabase/02_site_access.sql` → **Run**.
   Abre leitura pública (só leitura) a cidades, artistas, salas, ouvintes, eventos e vendas, que o site já mostra hoje. Cachets, rendas e previsões continuam privados. Cria as vistas `site_events`, `site_artists` e `site_venues` que o site lê, e acrescenta os ouvintes do Spotify da folha que faltavam.
2. **Supabase → Project Settings → API** (ou *Data API* / *API Keys*): copie o **Project URL** e a chave **anon public** (nos projetos novos chama-se **publishable**, começa por `sb_publishable_`).
3. Abra `public/config.js` num editor de texto (Bloco de Notas / TextEdit) e cole os dois valores entre as aspas:
   ```js
   window.KNOWEVENT_CONFIG = {
     SUPABASE_URL: "https://abcdefgh.supabase.co",
     SUPABASE_ANON_KEY: "sb_publishable_..."
   };
   ```
4. Volte a publicar: arraste a pasta `public/` para **Deploys** no Netlify (ou faça commit no GitHub).
5. Confirme: no fim da página aparece **"Dados: Supabase (N eventos)."**. Se aparecer **"Dados: embutidos."**, o site não conseguiu ler o Supabase e está a usar os dados que traz dentro (abra a consola do browser, F12, para ver o erro).

Alternativa com GitHub: em vez de editar `config.js`, defina `SUPABASE_URL` e `SUPABASE_ANON_KEY` em **Netlify → Site configuration → Environment variables**; o `scripts/build-config.sh` escreve-as no `config.js` em cada deploy. (Num site arrastado não há build, por isso aí tem de ser no `config.js`.)

O que o site lê do Supabase: eventos históricos, ouvintes por artista/cidade e salas. Se um artista existir nos dois lados, ganha o valor do Supabase. Cachets e rendas continuam a vir dos dados embutidos.

Para acrescentar dados novos: **Table Editor** → tabela `events` (+ `ticket_sales_snapshots` com os bilhetes vendidos) ou `artist_listeners`. O site lê-os no próximo carregamento, sem novo deploy.

Importante:
- **Nunca** ponha a chave `service_role` / `secret` no site nem no GitHub. Só a `anon` / `publishable`, que é pública por natureza.
- Escrever na base só pelo painel do Supabase; o site só lê.

### O que cada tabela guarda
| Tabela | Conteúdo |
|---|---|
| `cities` | Cidades (Lisboa, Porto, ...) |
| `artists` | Artistas |
| `venues` | Salas, lotação, se está ativa |
| `artist_listeners` | Ouvintes mensais do Spotify por artista, cidade e data (tendências) |
| `events` | Concertos: artista, sala, data, preço, lugares à venda |
| `ticket_sales_snapshots` | Bilhetes vendidos ao longo do tempo (curva de vendas) |
| `artist_cachets` / `venue_rents` | Custos de artistas e salas |
| `model_versions` | Versões do modelo e coeficientes (V5 já incluída) |
| `predictions` | Cada previsão feita, para comparar mais tarde com o resultado real |

## Limitações conhecidas do modelo
- Treinado com poucos eventos (11 no modelo V5; 19 no histórico).
- O coeficiente da capacidade foi ajustado à mão.
- Com os 19 eventos o efeito do preço fica positivo (preço misturado com a fama do artista): são precisos mais dados.
