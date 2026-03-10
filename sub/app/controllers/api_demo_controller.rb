class ApiDemoController < ApplicationController
  def index
    unless user_signed_in?
      render plain: "ログインしていないため API を呼び出せません（先に localhost:3000 でログインしてください）",
             status: :unauthorized
      return
    end

    client   = MainApiClient.new(current_user.id)
    @result  = client.profile
  end
end
