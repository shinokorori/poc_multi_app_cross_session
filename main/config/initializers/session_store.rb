Rails.application.config.session_store :cookie_store,
  key: "_multi_rails_session",
  domain: :all,
  tld_length: 1,
  same_site: :lax
