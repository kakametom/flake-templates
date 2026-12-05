# python

Python 本体は Nix、ライブラリは uv で管理する devShell。

```sh
nix flake init -t github:kakametom/flake-templates#python
```

## 含まれるもの

| ファイル | 内容 |
| ---- | ---- |
| `flake.nix` | devShell と `nix fmt`（nixfmt） |
| `.python-version` | Python のバージョン（`3.14`） |
| `.envrc` | `use flake` |
| `.gitignore` | `.venv/`、`__pycache__/`、`*.py[cod]`、`.direnv/`、`result` |

devShell に入るもの: Python、uv、ruff

## 使い始め方

```sh
git init && git add -A
direnv allow        # または nix develop
uv init
uv add requests
uv run python main.py
```

## バージョンの変え方

`.python-version` を編集する（例: `3.13`）。メジャー.マイナーから `pkgs.python313` のような nixpkgs の属性を選ぶ。nixpkgs に無いバージョンを書くと評価エラーになる。

## 環境変数

| 変数 | 値 | 理由 |
| ---- | ---- | ---- |
| `UV_PYTHON` | Nix の Python のパス | uv に devShell の Python を使わせる |
| `UV_PYTHON_DOWNLOADS` | `never` | uv が Python を勝手にダウンロードしないように |
| `LD_LIBRARY_PATH`（Linux のみ） | libstdc++、zlib | PyPI のバイナリ wheel（numpy など）が共有ライブラリを見つけられるように |

shellHook で `PYTHONPATH` を unset している（Nix の Python が設定する値が `.venv` と混ざらないように）。

## 注意点

- `uv init` は `pyproject.toml` に `requires-python = ">=<現在のバージョン>"` を書く。後で `.python-version` を下げる場合は `requires-python` も直さないと `uv sync` が失敗する。
- 上記以外の共有ライブラリを要求する wheel（GUI 系など）は、`flake.nix` の `LD_LIBRARY_PATH` に追加する。
