# テンプレートの追加・変更

## リポジトリ構成

- `flake.nix` — `templates.<name>` を公開するだけ。inputs は持たない（`outputs = { self }: ...`）。
- `<name>/` — 各テンプレート本体。ディレクトリの中身がそのまま展開先にコピーされる。
- `docs/templates/<name>.md` — テンプレートごとのドキュメント。

## 追加手順

1. `<name>/` を作り、少なくとも `flake.nix`、`.envrc`（`use flake`）、`.gitignore`（`.direnv/` と `result` を含む）を置く。既存プロジェクトに重ねて展開する前提のテンプレート（`void` など）は、展開先の `.gitignore` と衝突するので `.gitignore` を置かない。
2. ルート `flake.nix` の `templates` にエントリを追加する（`path`、`description`、`welcomeText`）。
3. `docs/templates/<name>.md` を書く（下の「ドキュメントの書き方」参照）。
4. README.md のテンプレート表に1行追加する。
5. `git add` する（flake は git 管理下のファイルしか見ない。未追加だと展開されない）。

## 規約

### flake.nix

- `nixpkgs` は `github:NixOS/nixpkgs/nixos-unstable`。追加 input には `inputs.nixpkgs.follows = "nixpkgs"` を付ける。
- flake-utils は使わない。`nixpkgs.lib.genAttrs` で `x86_64-linux` / `aarch64-linux` / `aarch64-darwin` を回す `forAllSystems` を定義する（nixpkgs 26.11 で x86_64-darwin はサポート終了）。
- `devShells.<system>.default` を提供し、`formatter` には `pkgs.nixfmt` を使う（`nixfmt-rfc-style` は非推奨）。
- 非推奨の属性は使わない（例: `stdenv.isLinux` ではなく `stdenv.hostPlatform.isLinux`）。
- Nix ファイルは nixfmt で整形する。

### バージョン管理

- 言語のバージョンは、可能な限りその言語の標準的なバージョンファイルで決める（`rust-toolchain.toml`、`.python-version`、`go.mod`、`.node-version`）。
- バージョンファイルの値から nixpkgs の属性（`python314`、`go_1_27`、`nodejs_24` など）を選ぶ場合、該当属性が無ければ別のバージョンに黙って落とさず `throw` で分かりやすいエラーにする。
- 言語ツールが自前でツールチェーンをダウンロードする仕組みは無効にし、Nix のものを使わせる（`UV_PYTHON_DOWNLOADS=never`、`GOTOOLCHAIN=local`、pnpm の `manage-package-manager-versions=false` など）。

### スコープ

- テンプレートはシンプルな devShell のみにする。パッケージのビルド（crane、uv2nix など）は明示的に頼まれたときだけ追加する。
- テンプレート内に `flake.lock` はコミットしない（展開先で生成させる）。

## ドキュメントの書き方

`docs/templates/<name>.md` には次を書く:

- 含まれるもの（devShell に入るツール、展開されるファイル）
- 使い始め方
- バージョンの変え方
- 設定している環境変数とその理由
- 注意点（ハマりどころ）

ドキュメントやコメントは日本語で書く。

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

加えて、プロジェクト作成 → 依存追加 → ビルド/実行まで通すこと、バージョンファイルを書き換えて切り替わることを確認する。

テンプレートのディレクトリで直接 `nix develop` / `nix eval` を実行すると `flake.lock` が作られ、git の index にも intent-to-add で登録される。検証後は `rm <name>/flake.lock && git rm --cached -q <name>/flake.lock` で消す。
