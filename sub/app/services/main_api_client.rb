# MainApiClient: sub アプリから main の API を呼び出すクライアント
#
# 認証方式: HMAC-SHA256 署名トークン
#   - 両アプリで共有している SECRET_KEY_BASE を使って署名
#   - Authorization: Bearer {user_id}:{hmac_token} をヘッダーに付与
#   - main 側で同じ計算を行い検証することでユーザーを特定
require "net/http"
require "json"
require "openssl"

class MainApiClient
  MAIN_APP_URL = ENV.fetch("MAIN_APP_URL", "http://main:3000")

  def initialize(user_id)
    @user_id = user_id
    @secret  = Rails.application.credentials.secret_key_base ||
               ENV.fetch("SECRET_KEY_BASE")
  end

  # GET /api/v1/profile を叩いてログインユーザー情報を取得
  def profile
    get("/api/v1/profile")
  end

  private

  def get(path)
    uri = URI("#{MAIN_APP_URL}#{path}")
    req = Net::HTTP::Get.new(uri)
    req["Authorization"] = "Bearer #{@user_id}:#{hmac_token}"
    req["Accept"]        = "application/json"

    res = Net::HTTP.start(uri.host, uri.port) { |http| http.request(req) }

    {
      status: res.code.to_i,
      body:   JSON.parse(res.body)
    }
  rescue => e
    { status: 500, body: { error: e.message } }
  end

  # 共有シークレットで HMAC トークンを生成（main の検証ロジックと同一）
  def hmac_token
    OpenSSL::HMAC.hexdigest("SHA256", @secret, "user_id:#{@user_id}")
  end
end
