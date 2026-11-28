#!/bin/sh
# Boots the local Supabase stack from supabase/config.toml exactly like `supabase start` on the host:
# same containers and ports, migrations + seed applied on first start, then serves the Edge Functions.
set -eu

# The CLI reaches the stack at 127.0.0.1:<port>. Inside this container that is the container itself,
# so forward those ports to the ones the stack publishes on the host. Ports come from config.toml (api, db, studio...).
for port in $(sed -n 's/^port = \([0-9][0-9]*\)$/\1/p' supabase/config.toml); do
  socat "TCP-LISTEN:${port},fork,reuseaddr,bind=127.0.0.1" "TCP:host.docker.internal:${port}" &
done

stop() {
  echo "Stopping the Supabase stack (data is kept for next time)..."
  supabase stop || true
  exit 0
}
trap stop INT TERM

supabase start
supabase status

echo
echo "Stack is up. The app is on http://localhost:3000. To connect it to this stack, put the Project URL and"
echo "Publishable key above into .env (SUPABASE_URL, SUPABASE_ANON_KEY) and run: docker compose up --build"
echo "For the phone app, put them in dart_defines.json and run:"
echo "  flutter run --dart-define-from-file=dart_defines.json"
echo

# Optional secrets: supabase/functions/.env, or the same names in the root .env (passed in by compose).
# Without them the functions answer "not_configured" and the app uses its on-device fallbacks.
env_file=supabase/functions/.env
if [ ! -f "$env_file" ]; then
  env_file=/tmp/functions.env # inside this container only, never in the repo
  env | grep -E '^(SARVAM_API_KEY|LLM_API_KEY|LLM_BASE_URL|LLM_MODEL)=.' > "$env_file" || true
fi
if [ -s "$env_file" ]; then
  supabase functions serve --env-file "$env_file" &
else
  echo "No SARVAM_API_KEY / LLM_API_KEY set: cloud speech and LLM analysis are off; the app uses on-device fallbacks."
  supabase functions serve &
fi
wait $!
