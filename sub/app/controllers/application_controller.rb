class ApplicationController < ActionController::Base
  helper_method :current_user, :user_signed_in?

  private

  # Deviseのwarden経由で保存されたuser_idを使ってMainUserを取得
  # Deviseはセッションに "warden.user.user.key" => [[user_id], authenticatable_salt] を保存する
  def current_user
    return @current_user if defined?(@current_user)

    warden_key = session["warden.user.user.key"]
    if warden_key.present?
      # warden_key の形式: [[user_id], "salt_string"]
      user_id = warden_key[0][0]
      @current_user = MainUser.find_by(id: user_id)
    else
      @current_user = nil
    end
  end

  def user_signed_in?
    current_user.present?
  end
end
