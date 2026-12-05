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
      };
    };
}
