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

### 3. sub アプリで main の DB をセカンダリ接続して `current_user` を取得

**sub/config/database.yml**（抜粋）
```yaml
main_users_db:
  adapter: mysql2
  host: main_db        # main の MySQL に接続
  database: main_development
```

**sub/app/models/main_user.rb**
```ruby
class MainUsersRecord < ActiveRecord::Base
  self.abstract_class = true
  connects_to database: { writing: :main_users_db, reading: :main_users_db }
end

class MainUser < MainUsersRecord
  self.table_name = "users"  # main の users テーブルを参照
end
```

**sub/app/controllers/application_controller.rb**
```ruby
def current_user
  # Devise が保存する warden.user.user.key からユーザーIDを取得
  warden_key = session["warden.user.user.key"]
  user_id = warden_key[0][0] if warden_key.present?
  @current_user = MainUser.find_by(id: user_id)
end
```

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
3. sub アプリが main のセッションを認識し `current_user` の情報が表示されれば成功 ✅

## サブドメイン本番環境への適用

`www.example.com`（main）と `sub.example.com`（sub）のような構成でも同様に動作します。

| TLD | `tld_length` 設定 |
|---|---|
| `.com` / `.jp` など1階層 | `tld_length: 1`（デフォルト） |
| `.co.jp` など2階層 | `tld_length: 2` に変更 |

または `domain: ".example.com"` のように親ドメインを明示指定することもできます。
