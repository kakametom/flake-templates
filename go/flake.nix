{
  description = "Go development environment";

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
          # go.mod の `go 1.xx` 行から pkgs.go_1_xx を選ぶ。go.mod が無ければ pkgs.go
          goModLines = lib.optionals (builtins.pathExists ./go.mod) (
            lib.splitString "\n" (builtins.readFile ./go.mod)
          );
          goVersion = lib.findFirst (m: m != null) null (
            map (builtins.match "go ([0-9]+)\\.([0-9]+).*") goModLines
          );
          goAttr = "go_${lib.concatStringsSep "_" goVersion}";
          go =
            if goVersion == null then
              pkgs.go
            else
              pkgs.${goAttr} or (throw "nixpkgs に ${goAttr} がありません。go.mod の go ディレクティブを変更してください");
        in
        {
          default = pkgs.mkShell {
            packages = [
              go
              pkgs.gopls
              pkgs.gotools
              pkgs.golangci-lint
              pkgs.delve
            ];

            env = {
              # go.mod の toolchain 指定で Go を勝手にダウンロードさせない
              GOTOOLCHAIN = "local";
            };

            # delve で cgo を含むコードをデバッグするときの警告を避ける
            hardeningDisable = [ "fortify" ];
          };
        }
      );

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
