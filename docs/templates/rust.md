# rust

rust-overlay で Rust ツールチェーンを用意する devShell。

```sh
nix flake init -t github:kakametom/flake-templates#rust
```

## 含まれるもの

| ファイル | 内容 |
| ---- | ---- |
| `flake.nix` | devShell と `nix fmt`（nixfmt） |
| `rust-toolchain.toml` | ツールチェーンの指定（stable） |
| `.envrc` | `use flake` |
| `.gitignore` | `/target`、`.direnv/`、`result` |

devShell に入るもの:

- Rust ツールチェーン（rustc、cargo、rustfmt、clippy、rust-src、rust-analyzer）
- pkg-config、cargo-edit、cargo-watch

## 使い始め方

```sh
git init && git add -A
direnv allow        # または nix develop
cargo init
```

## バージョンの変え方

`rust-toolchain.toml` を編集する。rustup と同じ形式で、`pkgs.rust-bin.fromRustupToolchainFile` が読む。

```toml
[toolchain]
channel = "nightly-2026-12-01"   # "stable" / "beta" / "1.90.0" なども可
components = ["rustfmt", "clippy", "rust-src", "rust-analyzer"]
targets = ["wasm32-unknown-unknown"]   # 必要なら
```

rust-src を含めているので、rust-analyzer は追加設定なしで標準ライブラリを解決できる。

## 注意点

- 新しいバージョンが使えない場合は `nix flake update rust-overlay` で rust-overlay を更新する。
