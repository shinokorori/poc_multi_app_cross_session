# Multi-Rails 共通セッション実験

Rails バージョンが異なる2つのアプリ間で、Devise のセッションを共有する実験環境です。

## 構成

```
multi_rails/
├── docker-compose.yml   # 全サービス統合
├── main/                # Rails 7.1 + MySQL 8.0 + Devise（認証）
└── sub/                 # Rails 8.0 + MySQL 8.4（セッション参照のみ）
```

| サービス | URL | 役割 |
|---|---|---|
| main | http://localhost:3000 | ログイン・ユーザー管理（Devise） |
| sub  | http://localhost:3001 | main のセッションを読み取る |
| main_db | port 3306 | MySQL 8.0（main アプリ専用） |
| sub_db  | port 3307 | MySQL 8.4（sub アプリ専用） |

## セッション共通化の仕組み

3つの条件を揃えることで、異なるアプリ間でセッションを共有しています。

### 1. `secret_key_base` を共有
Cookie は HMAC で署名されており、署名に使われる `secret_key_base` が一致しないと読み取れません。
`docker-compose.yml` の環境変数 `SECRET_KEY_BASE` で両アプリに同じ値を設定しています。

### 2. Cookie 名・ドメインを統一
両アプリの `config/initializers/session_store.rb` を同じ設定にしています。

```ruby
Rails.application.config.session_store :cookie_store,
  key: "_multi_rails_session",   # 同じCookie名
  domain: :all,                  # 親ドメイン全体に送信
  tld_length: 1,
  same_site: :lax
```

### 3. sub アプリのハイブリッド・アーキテクチャ (SPA化)

Sub アプリケーションは **SPA (Single Page Application)** として構築されており、データの参照（Read）と更新（Write）で異なる戦略をとります。

#### Read 操作（高頻度で呼ばれるため Secondary DB 直参照）
1. SPA (フロントエンド) が `fetch('/api/user/info')` で Sub の API を叩く
2. Sub API はセッション（共有 Cookie）の `warden.user.user.key` から ID を取得
3. **Secondary DB** 接続を使って `MainUser.find(id)` で Main の DB を直接読み取る（高速・低負荷）

#### Write 操作（Main のコールバックを発火させるため API 経由）
1. SPA が `POST /api/user/update` など Sub の API を叩く
2. Sub API は共有 `SECRET_KEY_BASE` を用いて HMAC-SHA256 署名付きの HTTP リクエストを生成
3. サーバー間通信で Main アプリの Web API (e.g. `POST main:3000/api/v1/profile`) をコール

これにより、**「フロントからは Sub の API だけが見える」「Main サーバーに無駄な READ 負荷をかけない」「Write ロジックは一箇所にまとまる」**という理想的な構成を実現しています。

## 起動方法

```bash
# ビルド（初回のみ）
docker compose build

# 起動
docker compose up -d

# ログ確認
docker compose logs -f main
docker compose logs -f sub
```

起動時に main アプリのマイグレーション（`users` テーブル作成）が自動実行されます。

## テスト手順

1. http://localhost:3000/users/sign_up でユーザー登録・ログイン
2. http://localhost:3001/ にアクセス
3. JS (Fetch) によって非同期に `current_user` の情報が表示されれば成功 ✅

## サブドメイン本番環境への適用

`www.example.com`（main）と `sub.example.com`（sub）のような構成でも同様に動作します。

| TLD | `tld_length` 設定 |
|---|---|
| `.com` / `.jp` など1階層 | `tld_length: 1`（デフォルト） |
| `.co.jp` など2階層 | `tld_length: 2` に変更 |

または `domain: ".example.com"` のように親ドメインを明示指定することもできます。
