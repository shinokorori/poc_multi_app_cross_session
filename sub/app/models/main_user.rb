# MainUsersRecord: main DB への接続専用の abstract base クラス
# connects_to は ActiveRecord::Base の直接サブクラス (abstract) にのみ使用可能
class MainUsersRecord < ActiveRecord::Base
  self.abstract_class = true
  connects_to database: { writing: :main_users_db, reading: :main_users_db }
end

# MainUser: main アプリの users テーブルをセカンダリDBとして参照するモデル
#
# セッション共通化の仕組み：
#   - Main アプリと Sub アプリは同じ secret_key_base を共有
#   - 同じ Cookie 名 (_multi_rails_session) を使用
#   - セッションに保存された "warden.user.user.key" から user ID を取得
#   - その ID でこのモデルを検索することで current_user を実現
class MainUser < MainUsersRecord
  self.table_name = "users"

  # 最低限の属性アクセスのみ（Devise は不要）
  # email, encrypted_password, created_at, updated_at などが使用可能

  def to_s
    email
  end
end
