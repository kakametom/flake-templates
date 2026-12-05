# node

`.node-version` に合わせて Node.js を選び、pnpm を使う devShell。

```sh
nix flake init -t github:kakametom/flake-templates#node
```

## 含まれるもの

| ファイル | 内容 |
| ---- | ---- |
| `flake.nix` | devShell と `nix fmt`（nixfmt） |
| `.node-version` | Node.js のバージョン（`24`） |
| `.envrc` | `use flake` |
| `.gitignore` | `node_modules/`、`dist/`、`.direnv/`、`result` |

devShell に入るもの: Node.js（npm 同梱）、pnpm

## 使い始め方

```sh
git init && git add -A
direnv allow        # または nix develop
pnpm init
pnpm add <pkg>
```

## バージョンの変え方

`.node-version` を編集する。メジャー版だけを使うので `22`、`v22.1.0` のどちらの書き方でもよく、`pkgs.nodejs_22` が選ばれる。nixpkgs に無いバージョンを書くと評価エラーになる。

## 環境変数

| 変数 | 値 | 理由 |
| ---- | ---- | ---- |
| `pnpm_config_manage_package_manager_versions` | `false` | package.json の `packageManager` 指定を見て pnpm が別バージョンを勝手にダウンロードしないように |

## 注意点

- `pnpm init` は package.json の `packageManager` / `devEngines` に、インストールされている pnpm とは異なるバージョンを書くことがある。上の設定により Nix の pnpm がそのまま使われ、動作に支障はない。
- `pnpm init` が書く `devEngines` のせいで、`npm run` は「packageManager が pnpm ではない」としてエラーになる。スクリプトは `pnpm run` で実行する。
