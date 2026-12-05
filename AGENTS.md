# AGENTS.md

個人用の Nix flake テンプレート集。`nix flake init -t <this-repo>#<name>` で各テンプレートを展開して使う。

- テンプレート一覧: [README.md](README.md)
- テンプレートごとの詳細: [docs/templates/](docs/templates/)
- 追加・変更の手順、規約、検証方法: [docs/contributing.md](docs/contributing.md)

## エージェント向けのルール

- テンプレートを追加・変更するときは、必ず [docs/contributing.md](docs/contributing.md) を読んでその規約と検証手順に従う。
- テンプレートの挙動（ツール、環境変数、バージョンの決め方）を変えたら、`docs/templates/<name>.md`、README.md の表、ルート `flake.nix` の `welcomeText` を合わせて更新する。
- 検証はリポジトリの外の一時ディレクトリで行い、作ったファイルは残さない。
- コミット・プッシュはユーザーに頼まれたときだけ行う。
- ドキュメントやコメントは日本語で書く。
