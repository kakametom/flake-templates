# go

go.mod の `go` ディレクティブに合わせて Go を選ぶ devShell。

```sh
nix flake init -t github:kakametom/flake-templates#go
```

## 含まれるもの

| ファイル | 内容 |
| ---- | ---- |
| `flake.nix` | devShell と `nix fmt`（nixfmt） |
| `.envrc` | `use flake` |
| `.gitignore` | `.direnv/`、`result` |

devShell に入るもの: Go、gopls、gotools（goimports など）、golangci-lint、delve

## 使い始め方

```sh
git init && git add -A
direnv allow        # または nix develop
go mod init example.com/myapp
git add go.mod      # flake から go.mod を見えるようにする
```

## バージョンの変え方

`go.mod` の `go 1.xx` 行で決まる（`go 1.26` や `go 1.26.3` から `pkgs.go_1_26` を選ぶ）。

- `go.mod` が無い、または git 管理下に無い場合は nixpkgs の `pkgs.go`（最新版）を使う。
- nixpkgs に無いバージョンを書くと評価エラーになる。使えるバージョンは nixpkgs の `go_1_*` 属性を参照。

## 環境変数・設定

| 設定 | 値 | 理由 |
| ---- | ---- | ---- |
| `GOTOOLCHAIN` | `local` | go.mod の `toolchain` 指定で Go が別バージョンを勝手にダウンロードしないように |
| `hardeningDisable` | `fortify` | delve で cgo を含むコードをデバッグするときの警告を避ける |

## 注意点

- `go mod init` の後に `git add go.mod` しないと、go.mod の指定が無視されて最新版が使われる。
