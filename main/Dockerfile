FROM ruby:3.2-slim

RUN apt-get update -qq && apt-get install -y \
  build-essential \
  default-mysql-client \
  libmariadb-dev \
  libyaml-dev \
  nodejs \
  git \
  curl \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh
ENTRYPOINT ["entrypoint.sh"]

EXPOSE 3000
CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0"]
