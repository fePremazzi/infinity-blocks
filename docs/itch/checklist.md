# Checklist do itch.io (fatia 9b)

O que só você pode fazer (login no itch.io e no GitHub), na ordem. Os textos estão em [page.md](page.md);
as imagens, nesta pasta.

## 1. Conta e página

- [ ] Crie a conta em https://itch.io/register (ou entre). Anote o seu **usuário** (aparece em `https://<usuário>.itch.io`).
- [ ] Em https://itch.io/game/new, preencha com o [page.md](page.md):
  - Title **Infinity Blocks**; o endereço fica `https://<usuário>.itch.io/infinity-blocks` (confira que o final é `infinity-blocks`);
  - Short description, Classification, Kind of project, Release status, Pricing;
  - Uploads: **não suba nada** (o butler faz isso);
  - Description, Genre, Tags, AI disclosure, Details;
  - Cover image `cover.png`; screenshots: `gameplay.gif` primeiro, depois as 5 de `screenshots/`.
- [ ] **Visibility & access: Draft.** Salve.

## 2. Chave do butler

- [ ] Em https://itch.io/user/settings/api-keys, **Generate new API key**. Copie a chave (ela não vai para lugar nenhum além do GitHub).

## 3. GitHub

Em https://github.com/fePremazzi/infinity-blocks/settings/environments:

- [ ] **New environment** → nome `release`.
- [ ] **Required reviewers**: marque você. Assim todo envio ao itch espera o seu "Approve" na aba Actions.
- [ ] **Environment secrets** → `BUTLER_API_KEY` = a chave do passo 2.
- [ ] **Environment variables** → `ITCH_TARGET` = `<usuário>/infinity-blocks`.

Me avise quando terminar (só o usuário, nunca a chave).

## 4. Primeira beta

Quando você disser "pode criar a tag", eu crio `v0.1.0-beta.1`. Aí:

- [ ] Na aba **Actions** do GitHub, o workflow **Release** roda: testes → build → GitHub pre-release. O job **itch.io** fica esperando: clique em **Review deployments → Approve**.
- [ ] No itch, a página ganha o arquivo do canal `windows-beta`. Em **Edit game → Uploads**, confira que está marcado **Windows** e que o nome aparece como "InfinityBlocks windows-beta".
- [ ] **Visibility & access: Restricted**. Em **Distribute → Download keys**, gere chaves para quem vai testar e mande o link de cada uma.
- [ ] Baixe pelo itch (ou pelo app do itch) e siga a seção "Fatia 9a" do [manual-tests.md](../manual-tests.md) com esse download.

## 5. Lançamento (depois da beta)

- [ ] Ajustes da beta viram versões `v0.1.0-beta.2`, `-beta.3`…
- [ ] Na 1.0.0: atualizo o CHANGELOG, você pede a tag `v1.0.0` (canal `windows`), troca Release status para **Released** e Visibility para **Public**.
