# flake-templates

個人用の Nix flake テンプレート集。

## 使い方

```sh
# 一覧
nix flake show github:kakametom/flake-templates

# 新規ディレクトリに展開
nix flake new -t github:kakametom/flake-templates#rust my-project

# 既存ディレクトリに展開
nix flake init -t github:kakametom/flake-templates#rust

# ローカルから
nix flake init -t ~/Work/flake-templates#rust
```

### private リポジトリへの認証

このリポジトリは private なので、`github:` で参照するには Nix に GitHub トークンを渡す必要がある（渡さないと 404 になる）。

**`GH_TOKEN` / `GITHUB_TOKEN` は Nix に読まれない。** 代わりに `access-tokens` 設定を使う。

```sh
# その都度指定（一番安全）
nix flake init -t github:kakametom/flake-templates#rust \
  --option access-tokens "github.com=$(gh auth token)"

# 環境変数で指定（zsh / bash）
export NIX_CONFIG="access-tokens = github.com=$(gh auth token)"
```

```fish
# 環境変数で指定（fish）
set -gx NIX_CONFIG "access-tokens = github.com="(gh auth token)
```

- `NIX_CONFIG` は `nix.conf` に追記される扱い。既に使っている場合は改行区切りで足す。
- シェルの設定ファイルで export すると全子プロセスからトークンが見える点に注意。
- 一度取得した flake はキャッシュされるため、トークンなしでも動いて見えることがある。`--refresh` を付けてもキャッシュが使われたため、認証を確認するときは `XDG_CACHE_HOME` を空ディレクトリ（絶対パス）に向けて実行する。

## テンプレート

| 名前 | 内容 |
| ---- | ---- |
| `rust` | rust-overlay + `rust-toolchain.toml` による devShell、direnv 対応 |

## テンプレートの追加

1. `<name>/` ディレクトリを作り、`flake.nix` などを置く
2. ルートの `flake.nix` の `templates` にエントリを追加
3. `git add` する（flake は git 管理下のファイルしか参照しない）
4. `nix flake show .` で確認
