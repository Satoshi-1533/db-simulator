# ファイル構造

```
db-simulator/
  README.md
  .github/
    workflows/
      ci.yml
      deploy-backend.yml
  app/                          # Rails API
    app/
      controllers/
        api/
          btree_controller.rb
      models/
        btree/
          tree.rb               # B+ツリー本体
          node.rb
          step.rb               # ステップ記録
    config/
    test/
      models/
        btree/
          tree_test.rb
    Dockerfile
    Gemfile
  front/                        # Vue
    src/
      components/
        BTreeCanvas.vue         # SVG描画
        StepControls.vue
      composables/
        useLocalState.ts        # localStorage保存
        useShareUrl.ts          # 共有URL生成
      api/
        btree.ts                # API呼び出し
      App.vue
      main.ts
    package.json
    vite.config.ts
  infra/                        # Terraform
    main.tf
    cloud_run.tf
    artifact_registry.tf
    iam.tf
    workload_identity.tf
    budget.tf
    variables.tf
    outputs.tf
```

## 方針

- Rails前提の構成。B+ツリーのロジックは `app/app/models/btree/` に置く
- ロジック自体はActiveRecordに依存させず、純粋なRubyクラスにする（DBを使わないため）。テストが速く、シミュレーションの種類を増やすときも同じ形で並べられる
- フロントは描画コンポーネントと状態管理のcomposableを分ける。localStorageと共有URLは別ファイルにする
- Terraformはリソースごとにファイルを分ける
