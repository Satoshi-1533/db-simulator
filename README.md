# db-simulator

データベースの内部動作を、触って学べるシミュレーター。

B+ツリーの構築、クエリの実行、ロックの競合など、普段は見えないデータベースの中身を可視化します。Railsのコードがデータベース内部で何をしているかを追えることが、このプロジェクトの核です。

## できること（予定）

- B+ツリーにキーを挿入して、ノード分割の様子を見る
- インデックスあり／なしで、ページ読み込み数がどう変わるか比べる
- トランザクション同士のロック待ちとデッドロックを再現する
- `User.lock.find(1)` のようなRailsのコードから、発行されるSQL、B+ツリーの探索、行ロックの取得までを一続きで追う

## 構成

```
ユーザー
  │ HTTPS
  ▼
Cloudflare Pages（front/ : Vue）
  │ API呼び出し（JSON）
  ▼
Cloud Run（app/ : Rails API + Puma）
```

### front/ — Vue（Cloudflare Pages）

- Vue 3 + Viteでビルドした静的ファイルをCloudflare Pagesに配置
- B+ツリーなどの描画はSVGを手書きし、描画ライブラリに依存しない
- シミュレーションの状態はlocalStorageに自動保存し、再訪時に前回の続きから始められる。共有したいときだけURLパラメータに変換してコピーできる。サーバー側に保存を持たない
- ページ表示時にAPIへ軽いpingを打ち、操作前にバックエンドを起こしておく

### app/ — Rails API（Cloud Run）

- Rails APIモード。データベースは使わず、計算ロジックは純粋なRubyクラスとしてモデル層に置く
- B+ツリーの分割・合流などの計算はRails側で行い、各ステップをJSONで返す。フロントは描画に専念する
- Dockerイメージ化してCloud Runにデプロイ。Pumaがコンテナ内で待ち受ける
- CORSはCloudflare Pagesのドメインだけを許可する
- ログイン機能は持たない。状態はフロント側（localStorage／共有用URLパラメータ）で完結する

### infra/ — Terraform

GCP側のリソースをTerraformで管理します。

- Artifact Registry（Dockerイメージ置き場）
- Cloud Runサービス（最大インスタンス数を制限し、請求が頭打ちになるようにする）
- サービスアカウント（デプロイ用と実行用を分離）
- Workload Identity Pool / Provider（GitHub ActionsとのOIDC連携）
- 予算アラート

TerraformのstateはGCSバケットに置き、リポジトリには含めません。

## デプロイ

- **フロント**: Cloudflare PagesのGitHub連携で、`main` へのpushで自動ビルド・デプロイ。PRごとにプレビューURLが発行される
- **バックエンド**: GitHub ActionsからOIDC（Workload Identity Federation）でGCPに認証し、DockerイメージをビルドしてArtifact Registryへpush、Cloud Runへデプロイ。サービスアカウントキーは作らない
- CIではRailsのテストとVueのビルド確認を走らせ、通ったときだけデプロイする

## 設計方針

- **依存を最小限に**: ライブラリは必要になってから足す。描画もSVG手書きから始める
- **請求が読めること**: Cloud Runの最大インスタンス数制限、予算アラート、Cloudflare側のレート制限で、アクセスが増えても請求が跳ねない形にする
- **仕事の構成を活かす**: フロントVue／バックエンドRailsという実務と同じ構成で作る

## 開発状況

構築中。まずはB+ツリーのシミュレーション（挿入・ノード分割・探索）から実装しています。
