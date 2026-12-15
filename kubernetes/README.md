# Kubernetes 学習環境

Kind で Docker 上にコントロールプレーンとワーカーを 1 台ずつ作り、nginx をデプロイしてブラウザで確認します。

## 1. 環境を準備する

Flakes を有効にした Nix、Git、direnv、Docker が必要です。direnv のシェルフックを有効にし、Docker を起動してください。以下のコマンドはこの README があるディレクトリで実行します。

```sh
docker info
git init
git add .envrc .gitignore flake.nix kind.yaml README.md
direnv allow
```

direnv の読み込みが終わったら、ツールと接続設定の保存先を確認します。

```sh
kind version
kubectl version --client
echo "$KUBECONFIG"
```

`KUBECONFIG` がこのプロジェクトの `.direnv/kube/config` を指していることを確認してください。認証情報と kubectl のキャッシュは Git 管理外の `.direnv/kube/` に保存されます。

## 2. クラスタを作る

```sh
kind create cluster --config kind.yaml
kubectl wait --for=condition=Ready nodes --all --timeout=120s
kubectl get nodes
```

両方のノードが `Ready` になれば準備完了です。既存のクラスタで学習を再開するときは、`kubectl get nodes` で状態を確認するだけで始められます。

## 3. nginx を動かす

```sh
kubectl create deployment hello --image=nginx:alpine
kubectl rollout status deployment/hello
kubectl get pods -o wide
kubectl port-forward deployment/hello 8080:80
```

`NODE` 列で Pod の配置先を確認できます。ポート転送中に [http://localhost:8080](http://localhost:8080) を開くと nginx の初期画面が表示されます。確認後は Ctrl+C で転送を止めます。

## 4. 後片付け

nginx だけを削除してクラスタを残す場合は、次を実行します。

```sh
kubectl delete deployment hello
```

クラスタ内のデータも含めて削除する場合は、次を実行します。

```sh
kind delete cluster
```

ディレクトリを出ると direnv が環境変数を元に戻します。クラスタは動き続けます。クラスタ名はプロジェクトの絶対パスから決まるため、ディレクトリの移動や改名の前に削除してください。
