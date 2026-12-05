{
  description = "TypeScript / Void (Cloudflare Workers) development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (
        pkgs:
        let
          inherit (pkgs) lib;
          isLinux = pkgs.stdenv.hostPlatform.isLinux;
          # .node-version の "24" / "v24.1.0" などからメジャー版を取り、pkgs.nodejs_24 を選ぶ
          major = lib.versions.major (lib.removePrefix "v" (lib.trim (builtins.readFile ./.node-version)));
          nodeAttr = "nodejs_${major}";
          nodejs = pkgs.${nodeAttr} or (throw "nixpkgs に ${nodeAttr} がありません。.node-version を変更してください");
          playwright = pkgs.playwright-driver;
        in
        {
          default = pkgs.mkShell {
            packages = [
              nodejs
              pkgs.pnpm
              pkgs.mise
              pkgs.cf # Cloudflare の公式 CLI
            ];

            env = {
              # package.json の packageManager / devEngines 指定で pnpm を勝手にダウンロードさせない
              pnpm_config_manage_package_manager_versions = "false";
              # mise はタスク実行用。更新の警告は Nix で更新するので出さない
              MISE_HIDE_UPDATE_WARNING = "1";
            }
            # Linux では Playwright のブラウザを Nix から渡す（npm 版のブラウザは NixOS で動かない）。
            # macOS では Playwright 自身のダウンロードに任せる。
            // lib.optionalAttrs isLinux {
              PLAYWRIGHT_BROWSERS_PATH = "${playwright.browsers}";
              PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD = "1";
              PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";
              NIX_PLAYWRIGHT_VERSION = playwright.version;
            };

            # @playwright/test のバージョンが Nix のブラウザと合っていなければ警告する
            shellHook = lib.optionalString isLinux ''
              pw_pkg=node_modules/@playwright/test/package.json
              if [ -f "$pw_pkg" ]; then
                pw_version=$(node -p "require('./$pw_pkg').version")
                if [ "$pw_version" != "$NIX_PLAYWRIGHT_VERSION" ]; then
                  echo "warning: @playwright/test $pw_version と Nix のブラウザ ($NIX_PLAYWRIGHT_VERSION) が一致しません。" >&2
                  echo "         pnpm add -D @playwright/test@$NIX_PLAYWRIGHT_VERSION を実行してください。" >&2
                fi
              fi
            '';
          };
        }
      );

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
