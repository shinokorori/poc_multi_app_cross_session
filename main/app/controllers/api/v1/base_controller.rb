module Api
  module V1
    class BaseController < ActionController::API
      before_action :authenticate_api_user!

      private

      # Authorization: Bearer {user_id}:{hmac_token} を検証する
      def authenticate_api_user!
        token_header = request.headers["Authorization"]
        unless token_header&.start_with?("Bearer ")
          render json: { error: "認証トークンがありません" }, status: :unauthorized and return
        end

        bearer = token_header.sub("Bearer ", "")
        user_id_str, provided_token = bearer.split(":", 2)

        if user_id_str.blank? || provided_token.blank?
          render json: { error: "トークン形式が不正です" }, status: :unauthorized and return
        end

        # 共有シークレットで HMAC を再計算して検証
        expected_token = generate_hmac_token(user_id_str)
        unless ActiveSupport::SecurityUtils.secure_compare(expected_token, provided_token)
          render json: { error: "トークンが無効です" }, status: :unauthorized and return
        end

        @current_api_user = User.find_by(id: user_id_str.to_i)
        unless @current_api_user
          render json: { error: "ユーザーが見つかりません" }, status: :unauthorized
        end
      end

      def current_api_user
        @current_api_user
      end

      def generate_hmac_token(user_id)
        secret = Rails.application.credentials.secret_key_base ||
                 ENV.fetch("SECRET_KEY_BASE")
        OpenSSL::HMAC.hexdigest("SHA256", secret, "user_id:#{user_id}")
      end
    end
  end
end
