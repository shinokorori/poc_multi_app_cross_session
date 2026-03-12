module Api
  class BaseController < ActionController::API
    include ActionController::Cookies

    # API でも session (Warden) を読み取るために必要
    include ActionController::Helpers
    helper_method :current_user, :user_signed_in?

    private

    def current_user
      return @current_user if defined?(@current_user)

      # Main アプリ側で Devise がセットしたセッションキー
      warden_key = session["warden.user.user.key"]
      return nil unless warden_key

      user_id = warden_key[0][0]
      @current_user = MainUser.find_by(id: user_id)
    end

    def user_signed_in?
      current_user.present?
    end

    def authenticate_user!
      unless user_signed_in?
        render json: { error: "権限がありません" }, status: :unauthorized
      end
    end
  end
end
