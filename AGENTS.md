# AGENTS.md

個人用の Nix flake テンプレート集。`nix flake init -t <this-repo>#<name>` で各テンプレートを展開して使う。

## 構成

- `flake.nix` — `templates.<name>` を公開するだけ。inputs は持たない（`outputs = { self }: ...`）。
- `<name>/` — 各テンプレート本体。ディレクトリの中身がそのまま展開先にコピーされる。
  - `rust/` — rust-overlay + `rust-toolchain.toml` による devShell、direnv 対応。
  - `python/` — Nix の Python（`.python-version` で選択）+ uv + ruff の devShell、direnv 対応。依存は uv が `.venv` で管理する。
  - `go/` — go.mod の `go 1.xx` 行から `pkgs.go_1_xx` を選ぶ devShell（gopls / gotools / golangci-lint / delve）、direnv 対応。`GOTOOLCHAIN=local`。
  - `node/` — `.node-version` のメジャー版から `pkgs.nodejs_xx` を選ぶ devShell（pnpm）、direnv 対応。

## テンプレート追加の手順

1. `<name>/` を作り、少なくとも `flake.nix`、`.envrc`（`use flake`）、`.gitignore`（`.direnv/` を含む）を置く。
2. ルート `flake.nix` の `templates` にエントリを追加する（`path`、`description`、必要なら `welcomeText`）。
3. README.md のテンプレート表に1行追加する。
4. `git add` する（flake は git 管理下のファイルしか見ない。未追加だと展開されない）。

## テンプレートの規約

- 既存の `rust/flake.nix` に合わせる:
  - `nixpkgs` は `github:NixOS/nixpkgs/nixos-unstable`。追加 input は `inputs.nixpkgs.follows = "nixpkgs"` を付ける。
  - flake-utils は使わない。`nixpkgs.lib.genAttrs` で `x86_64-linux` / `aarch64-linux` / `x86_64-darwin` / `aarch64-darwin` を回す `forAllSystems` を定義する。
  - `devShells.<system>.default` を提供し、`formatter` には `pkgs.nixfmt` を使う（`nixfmt-rfc-style` は非推奨）。
- 言語のバージョンは、可能な限りその言語のバージョンファイル（例: `rust-toolchain.toml`）で決める。
- テンプレートはシンプルな devShell のみにする。パッケージのビルド（crane など）は明示的に頼まれたときだけ追加する。
- テンプレート内に `flake.lock` はコミットしない（展開先で生成させる）。
- Nix ファイルは nixfmt（RFC スタイル）で整形する。

## 検証

テンプレートを追加・変更したら、リポジトリの外（一時ディレクトリ）で必ず確認する:

```sh
nix flake show .                       # templates が列挙されること
tmp=$(mktemp -d) && cd "$tmp"
nix flake init -t /path/to/flake-templates#<name>
git init -q && git add -A
nix develop -c <言語のバージョン確認コマンド>   # 例: cargo --version
nix flake check
nix fmt -- --check flake.nix
```

## その他

- コミットはユーザーに頼まれたときだけ行う。
- ドキュメントやコメントは日本語で書く。
