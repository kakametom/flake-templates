{
  description = "Personal flake templates";

  outputs =
    { self }:
    {
      templates = {
        rust = {
          path = ./rust;
          description = "Rust devShell (rust-overlay + direnv)";
          welcomeText = ''
            # Rust template
            - `cargo init` でプロジェクトを作成
            - `direnv allow` で devShell を有効化
            - ツールチェーンは `rust-toolchain.toml` で変更
          '';
        };

        python = {
          path = ./python;
          description = "Python devShell (uv + ruff + direnv)";
          welcomeText = ''
            # Python template
            - `uv init` でプロジェクトを作成、`uv add <pkg>` で依存を追加
            - `direnv allow` で devShell を有効化
            - Python のバージョンは `.python-version` で変更（例: `3.13`）。
              `uv init` の後で下げる場合は `pyproject.toml` の `requires-python` も直す
          '';
        };
      };
    };
}
