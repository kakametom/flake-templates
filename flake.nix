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

        go = {
          path = ./go;
          description = "Go devShell (gopls + golangci-lint + delve + direnv)";
          welcomeText = ''
            # Go template
            - `go mod init <module>` でプロジェクトを作成し、`git add go.mod`
            - `direnv allow` で devShell を有効化
            - Go のバージョンは go.mod の `go 1.xx` 行で決まる（go.mod が無ければ nixpkgs の最新）
          '';
        };

        node = {
          path = ./node;
          description = "Node.js devShell (pnpm + direnv)";
          welcomeText = ''
            # Node.js template
            - `pnpm init` でプロジェクトを作成、`pnpm add <pkg>` で依存を追加
            - `direnv allow` で devShell を有効化
            - Node.js のバージョンは `.node-version` のメジャー版で変更（例: `22`）
          '';
        };

        kubernetes = {
          path = ./kubernetes;
          description = "Kubernetes devShell (kind + kubectl + direnv)";
          welcomeText = ''
            # Kubernetes 学習用テンプレート
            - Docker を起動し、プロジェクトのルートで `direnv allow` を実行
            - `kind create cluster --config kind.yaml` でクラスタを作成し、`kubectl get nodes` で確認
            - クラスタ名は展開先のパスから決まり、接続設定とキャッシュは `.direnv/kube/` に保存
            - 学習後は `kind delete cluster` で削除
            - nginx を動かす手順は展開先の `README.md` を参照
          '';
        };

        void = {
          path = ./void;
          description = "TypeScript / Void (Cloudflare Workers) devShell (pnpm + cf + Playwright + mise + direnv)";
          welcomeText = ''
            # Void template
            Void のプロジェクトを作ってから、その中でこのテンプレートを展開する想定。
            - `echo .direnv/ >> .gitignore && git add -A && direnv allow` で devShell を有効化
            - Playwright は Nix のブラウザに合わせて `pnpm add -D @playwright/test@$NIX_PLAYWRIGHT_VERSION`
            - Node.js のバージョンは `.node-version` のメジャー版で変更
            - 詳細: https://github.com/kakametom/flake-templates/blob/main/docs/templates/void.md
          '';
        };
      };
    };
}
