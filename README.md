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

## テンプレート

| 名前 | 内容 |
| ---- | ---- |
| `rust` | rust-overlay + `rust-toolchain.toml` による devShell、direnv 対応 |
| `python` | Nix の Python（`.python-version` で選択）+ uv + ruff の devShell、direnv 対応 |
| `go` | go.mod の go ディレクティブで Go を選択 + gopls / golangci-lint / delve の devShell、direnv 対応 |
| `node` | Node.js（`.node-version` で選択）+ pnpm の devShell、direnv 対応 |

## テンプレートの追加

1. `<name>/` ディレクトリを作り、`flake.nix` などを置く
2. ルートの `flake.nix` の `templates` にエントリを追加
3. `git add` する（flake は git 管理下のファイルしか参照しない）
4. `nix flake show .` で確認
