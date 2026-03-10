#!/bin/bash
set -e

# Remove a potentially pre-existing server.pid for Rails.
rm -f /app/tmp/pids/server.pid

# Wait for the sub database to be ready
until mysql -h "$DB_HOST" -u "$DB_USERNAME" -p"$DB_PASSWORD" --skip-ssl -e "SELECT 1" &>/dev/null; do
  echo "Waiting for sub database connection..."
  sleep 2
done

# Wait for the main database to be ready
until mysql -h "$MAIN_DB_HOST" -u "$MAIN_DB_USERNAME" -p"$MAIN_DB_PASSWORD" --skip-ssl -e "SELECT 1" &>/dev/null; do
  echo "Waiting for main database connection..."
  sleep 2
done

echo "All databases are ready!"

# Run sub app migrations if needed
bundle exec rails db:create db:migrate 2>/dev/null || true

exec "$@"
