# flake-templates

個人用の Nix flake テンプレート集。各テンプレートはdevShell と direnv 設定を提供する。

## 使い方

```sh
# 一覧
nix flake show github:kakametom/flake-templates

# 新規ディレクトリに展開
nix flake new -t github:kakametom/flake-templates#<name> my-project

# 既存ディレクトリに展開
nix flake init -t github:kakametom/flake-templates#<name>
```

展開後は `git add -A` してから `direnv allow`（または `nix develop`）で devShell に入る。

## テンプレート

| 名前 | 内容 | バージョンの決め方 | ドキュメント |
| ---- | ---- | ---- | ---- |
| `rust` | rust-overlay の Rust ツールチェーン | `rust-toolchain.toml` | [docs/templates/rust.md](docs/templates/rust.md) |
| `python` | Python + uv + ruff | `.python-version` | [docs/templates/python.md](docs/templates/python.md) |
| `go` | Go + gopls / gotools / golangci-lint / delve | `go.mod` の `go` 行 | [docs/templates/go.md](docs/templates/go.md) |
| `node` | Node.js + pnpm | `.node-version` | [docs/templates/node.md](docs/templates/node.md) |
| `kubernetes` | Kubernetes 学習用の kind + kubectl（接続設定はプロジェクト内） | ツールは nixpkgs、ノードは kind の既定イメージまたは `kind.yaml` | [docs/templates/kubernetes.md](docs/templates/kubernetes.md) |
| `void` | TypeScript / Void（Cloudflare Workers）+ pnpm + cf + Playwright + mise | `.node-version` | [docs/templates/void.md](docs/templates/void.md) |

## ドキュメント

- [docs/templates/](docs/templates/) — テンプレートごとの使い方と注意点
- [docs/contributing.md](docs/contributing.md) — テンプレートの追加手順・規約・検証方法
