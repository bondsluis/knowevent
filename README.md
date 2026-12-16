# KNOWEVENT

Simulador para promotores de concertos: escolhe-se um artista, uma sala e um preço de bilhete e o site prevê a ocupação, os bilhetes vendidos, a receita e o lucro. Os dados vêm do ficheiro `V5_BONDS.AI.xlsx`.

## Estrutura

```
knowevent/
├── public/               ← o que vai para o ar (o Netlify publica esta pasta)
│   ├── index.html        ← o site inteiro (HTML + CSS + JS num só ficheiro)
│   └── config.js         ← URL e chave pública do Supabase (vazio por agora)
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

### Ligar ao site (quando chegar a altura)
1. No Supabase: **Project Settings → API** copie *Project URL* e a chave **anon public**.
2. No Netlify: **Site configuration → Environment variables** adicione `SUPABASE_URL` e `SUPABASE_ANON_KEY`.
3. No próximo deploy, `scripts/build-config.sh` escreve-as em `public/config.js` e o site passa a tê-las em `window.KNOWEVENT_CONFIG`.

Importante:
- **Nunca** ponha a chave `service_role` no site nem no GitHub. Só a `anon`.
- O `schema.sql` liga a segurança por linhas (RLS): por defeito só utilizadores autenticados conseguem ler, e ninguém escreve a partir do browser. Cachets e rendas são dados comerciais, por isso não estão abertos ao público.
- Hoje o site ainda usa os dados embutidos no `index.html`; ligá-lo às tabelas é o passo seguinte.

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
