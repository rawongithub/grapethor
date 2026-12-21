#!/usr/bin/env bash
set -euo pipefail

framework=${1:-minitest}
server=${2:-puma}
root=$PWD
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

gem build grapethor.gemspec --output "$work/grapethor.gem"
gem install --local --ignore-dependencies --no-document --install-dir "$work/gems" "$work/grapethor.gem"
export GEM_PATH="$work/gems:$(gem env gempath)"
cli="$work/gems/bin/grapethor"
cd "$work"
"$cli" new example --test "$framework" --server "$server"
cd example
"$cli" api v1
"$cli" resource people -a name:string
"$cli" endpoint checks status

export RACK_ENV=test
bundle install ${BUNDLE_LOCAL:+--local}
(cd "$root" && bundle exec bundle-audit check "$work/example")
bundle exec rake routes
bundle exec rake db:migrate
bundle exec rake
bundle exec ruby -rrack -rjson <<'RUBY'
app = Rack::MockRequest.new(Rack::Builder.parse_file("config.ru"))
paths = %w[/api/v1/checks/status /api/v1/people /api/swagger_doc /swagger/ /swagger/swagger-ui.css]
paths.each do |path|
  response = app.get(path)
  abort "#{path} returned #{response.status}" unless response.status == 200
  JSON.parse(response.body) if path.start_with?("/api/")
end
RUBY

bin/server -p 19292 >"$work/server.log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; wait "$pid" || true; rm -rf "$work"' EXIT
for attempt in {1..30}; do
  if curl -fsS http://127.0.0.1:19292/api/v1/checks/status 2>/dev/null | grep -q TODO; then
    exit 0
  fi
  kill -0 "$pid" 2>/dev/null || break
  sleep 1
done
cat "$work/server.log"
exit 1
