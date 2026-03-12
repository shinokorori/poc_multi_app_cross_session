module Api
  class UsersController < BaseController
    before_action :authenticate_user!

    # GET /api/user/info
    # SPA クライアント向けのエンドポイント。
    # セカンダリ DB 直接参照 (MainUser) により、高速にユーザー情報を組み立てて返す
    def info
      render json: {
        status: "ok",
        user: {
          id: current_user.id,
          email: current_user.email,
          created_at: current_user.created_at,
          source: "Secondary DB Reference (MainUser)"
        }
      }
    end
  end
end
