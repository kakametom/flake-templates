{
  description = "Node.js development environment (pnpm)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (
        pkgs:
        let
          inherit (pkgs) lib;
          # .node-version の "24" / "v24.1.0" などからメジャー版を取り、pkgs.nodejs_24 を選ぶ
          major = lib.versions.major (lib.removePrefix "v" (lib.trim (builtins.readFile ./.node-version)));
          nodeAttr = "nodejs_${major}";
          nodejs = pkgs.${nodeAttr} or (throw "nixpkgs に ${nodeAttr} がありません。.node-version を変更してください");
        in
        {
          default = pkgs.mkShell {
            packages = [
              nodejs
              pkgs.pnpm
            ];

            env = {
              # package.json の packageManager 指定で pnpm を勝手にダウンロードさせない
              pnpm_config_manage_package_manager_versions = "false";
            };
          };
        }
      );

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
