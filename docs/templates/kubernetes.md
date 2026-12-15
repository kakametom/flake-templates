# kubernetes

Kind でローカルに Kubernetes クラスタを作り、kubectl で操作するためのテンプレート。

## 含まれるもの

- `flake.nix` — `kind` と `kubectl` を提供し、devShell の起動時に環境変数を設定する。
- `.envrc` — direnv の `use flake` で devShell を読み込む。
- `kind.yaml` — コントロールプレーン 1 台とワーカー 1 台の構成。ワーカーを増やすには `nodes` に `- role: worker` を追加する。
- `.gitignore` — 認証情報を含む `.direnv/` と Nix の `result` を除外する。
- [README.md](../../kubernetes/README.md) — 展開先で使えるクラスタの操作手順。

## 使い始め方

ホストで Docker を起動し、`docker info` が成功することを確認する。direnv のシェルフックを有効にしておく。

```sh
nix flake new -t github:kakametom/flake-templates#kubernetes kubernetes-lab
cd kubernetes-lab
git init
git add -A
direnv allow
```

環境が読み込まれたら、プロジェクトのルートでクラスタを作成する。

```sh
kind create cluster --config kind.yaml
kubectl get nodes
```

両方のノードが `Ready` になったら、nginx をデプロイして Pod の配置先を確認できる。

```sh
kubectl create deployment hello --image=nginx:alpine
kubectl rollout status deployment/hello
kubectl get pods -o wide
```

ディレクトリを出ると direnv が環境変数を元に戻す。クラスタは動き続けるので、不要になったらプロジェクト内で `kind delete cluster` を実行する。クラスタ内の学習データも削除される。

## 環境変数

| 変数 | 値と目的 |
| ---- | ---- |
| `KUBECONFIG` | 展開先の `.direnv/kube/config` の絶対パス。Kind と kubectl が普段の `~/.kube/config` を変更しないようにする。 |
| `KUBECACHEDIR` | 展開先の `.direnv/kube/cache` の絶対パス。kubectl のキャッシュを分ける。 |
| `KIND_CLUSTER_NAME` | `kubernetes-` に展開先の絶対パスのチェックサムを付けた名前。同じ Docker 上でプロジェクトごとにクラスタを区別する。 |

## バージョンの変え方

- Kind と kubectl は展開先の `flake.lock` で固定する。`nix flake update nixpkgs` でまとめて更新できる。
- Kubernetes は Kind の既定のノードイメージを使う。固定する場合は、使用中の Kind が対応する `kindest/node` のタグを `kind.yaml` の各ノードの `image` に指定する。変更を反映するにはクラスタを削除して作り直す。

## 注意点

- `nix develop` を直接使う場合もプロジェクトのルートから起動する。ディレクトリを移動・改名するとクラスタ名が変わるため、移動前にクラスタを削除しておく。
- `.direnv/` を消した場合、クラスタが残っていれば環境を読み込み直して `kind export kubeconfig` で接続設定を再生成できる。
- コンテナとイメージはホストの Docker が管理する。
