module Api
  module V1
    class ProfileController < BaseController
      # GET /api/v1/profile
      # ログイン中ユーザーのプロフィール情報を返すサンプルエンドポイント
      def show
        render json: {
          status: "ok",
          message: "main アプリの API からこんにちは！",
          user: {
            id: current_api_user.id,
            email: current_api_user.email,
            created_at: current_api_user.created_at
          },
          meta: {
            app: "main (Rails #{Rails.version})",
            authenticated_by: "HMAC-SHA256 / shared SECRET_KEY_BASE"
          }
        }
      end
    end
  end
end
