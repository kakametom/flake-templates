{
  description = "Kubernetes learning environment with kind";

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
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.kind
            pkgs.kubectl
          ];

          shellHook = ''
            # プロジェクトごとに接続先とキャッシュを分ける
            export KUBECONFIG="$PWD/.direnv/kube/config"
            export KUBECACHEDIR="$PWD/.direnv/kube/cache"
            export KIND_CLUSTER_NAME="kubernetes-$(printf %s "$PWD" | cksum | cut -d ' ' -f 1)"
          '';
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
