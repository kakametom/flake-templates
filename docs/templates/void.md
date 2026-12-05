# void

TypeScript + [Void](https://void.cloud)（Cloudflare Workers）のフルスタック開発用 devShell。想定スタックは次のとおり。

| 用途 | 採用 |
| ---- | ---- |
| フロント / バックエンド | Void（React / Hono） |
| CSS・UI | Tailwind / React Aria・Astryx |
| 入力検証 | Valibot |
| API・通信 | fate |
| 認証 / ORM | Void（Better Auth / Drizzle） |
| DB / インフラ | D1 / Cloudflare（Queues） |
| IaC | cf CLI |
| テスト | Vitest・Playwright |
| 開発ツール | pnpm・Biome・mise |

テンプレートが提供するのは **Nix で入れるべきもの** だけで、アプリの依存（Void、React、Biome、Vitest など）は Void のスターターと pnpm で package.json に入れる。

## 含まれるもの

| ファイル | 内容 |
| ---- | ---- |
| `flake.nix` | devShell と `nix fmt`（nixfmt） |
| `.node-version` | Node.js のバージョン（`24`） |
| `.envrc` | `use flake` |

devShell に入るもの:

- Node.js（`.node-version` で選択）、pnpm
- `cf`（Cloudflare の公式 CLI）
- mise（タスクランナーとして）
- Linux のみ: Playwright のブラウザ（`playwright-driver.browsers`）

`.gitignore` は含めない（Void が生成するものと衝突するため）。

## 使い始め方

`void init` は `flake.nix` などがあるディレクトリを「空のプロジェクト」と見なさずスターターを生成しない。そのため **先に Void でプロジェクトを作り、そこへテンプレートを重ねる**。

```sh
mkdir my-app && cd my-app

# テンプレートの devShell を借りて Void のプロジェクトを作る
# （先に pnpm init しないと Void は npm を選ぶ）
nix develop 'github:kakametom/flake-templates?dir=void' -c sh -c \
  'pnpm init && pnpm dlx void init --toolchain vite --framework react --starter sqlite --deploy cloudflare --git'

# テンプレートを重ねる
nix flake init -t github:kakametom/flake-templates#void
echo .direnv/ >> .gitignore
git add -A
direnv allow        # または nix develop

# テスト・開発ツール
pnpm add -D @playwright/test@$NIX_PLAYWRIGHT_VERSION vitest @biomejs/biome
pnpm add valibot

pnpm dev            # http://localhost:5173
pnpm void db migrate
pnpm void deploy    # 初回はログインを求められる
```

`void init` のオプションを省くと対話式で選べる。`--toolchain vite` にしているのは、Lint/Format に Vite+ 同梱の Oxc ではなく Biome を使うため。

## バージョンの変え方

- Node.js: `.node-version` を編集する（`22`、`v24.1.0` などメジャー版だけを見る）。nixpkgs に無いバージョンだと評価エラーになる。Void 1.13 は `^24.22.0 || >=26.12.0` を要求する。
- Playwright: Nix のブラウザに `@playwright/test` を合わせる。`nix flake update` で nixpkgs を更新したら `pnpm add -D @playwright/test@$NIX_PLAYWRIGHT_VERSION` をやり直す。
- その他（Void、Biome、Vitest など）: package.json で管理する。

## 環境変数

| 変数 | 値 | 理由 |
| ---- | ---- | ---- |
| `pnpm_config_manage_package_manager_versions` | `false` | `packageManager` / `devEngines` の指定で pnpm が別バージョンを勝手にダウンロードしないように |
| `MISE_HIDE_UPDATE_WARNING` | `1` | mise は Nix で更新するので更新の警告を出さない |
| `PLAYWRIGHT_BROWSERS_PATH` | Nix のブラウザ | Linux のみ。npm でダウンロードしたブラウザは NixOS では動かない |
| `PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD` | `1` | Linux のみ。`playwright install` でのダウンロードを止める |
| `PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS` | `true` | Linux のみ。NixOS では依存ライブラリの検査が誤検知する |
| `NIX_PLAYWRIGHT_VERSION` | 例: `1.64.1` | Linux のみ。Nix のブラウザに対応する `@playwright/test` のバージョン |

## 注意点

- **Playwright のバージョン**: `@playwright/test` が Nix のブラウザと違うバージョンだと `Executable doesn't exist at .../chromium_headless_shell-XXXX` で失敗する。devShell に入るとき不一致なら警告を出す。macOS では Nix のブラウザを使わず、`pnpm exec playwright install` で入れる。
- **workerd（ローカル実行環境）**: Void の開発サーバーとローカル D1 は npm の `workerd` バイナリで動く。これは通常の Linux 向けの動的リンクバイナリなので、NixOS では [nix-ld](https://github.com/nix-community/nix-ld) が有効になっている必要がある。
- **mise**: ツールのバージョンは Nix が管理する。`mise.toml` には `[tasks]` や `[env]` だけを書き、`[tools]` は書かない（書くと mise が Node.js などを別途ダウンロードする）。
- **Biome**: nixpkgs の biome は入れていない。エディタ連携も含めて、package.json で固定した `@biomejs/biome` を使う。
- **pnpm のビルドスクリプト**: pnpm はデフォルトで依存のビルドスクリプトを実行しない。Void は `pnpm-workspace.yaml` の `allowBuilds` に workerd や esbuild を登録するので、新たに必要になったら `pnpm approve-builds` で追加する。
- **デプロイの認証**: `void deploy` の初回は対話でログインする。CI では `CLOUDFLARE_API_TOKEN` を使う。トークンをリポジトリや `.envrc` に書かない。
