#!/bin/sh
# Fills in Render-specific settings, then runs the image's own entrypoint.
set -eu

# Without a password, anyone who finds the URL can use the app and the AI
# provider keys stored in it. Refuse to start rather than leave that open.
if [ -z "${OPEN_NOTEBOOK_PASSWORD:-}" ]; then
  echo "OPEN_NOTEBOOK_PASSWORD is required: it protects the app and its API." >&2
  exit 1
fi
# Provider keys saved in the app are encrypted with this key.
if [ -z "${OPEN_NOTEBOOK_ENCRYPTION_KEY:-}" ]; then
  echo "OPEN_NOTEBOOK_ENCRYPTION_KEY is required: it encrypts stored provider keys." >&2
  exit 1
fi

# The Blueprint passes SurrealDB's private address as host:port. The
# background worker's database library would append the port again, so give
# both the API and the worker a full URL.
if [ -z "${SURREAL_URL:-}" ] && [ -n "${SURREAL_ADDRESS:-}" ]; then
  export SURREAL_URL="ws://${SURREAL_ADDRESS}/rpc"
fi

# The browser calls the API through this service's public URL. Without
# API_URL, the app would point it at port 5055, which Render doesn't expose.
# Upstream allows API calls from any website when a password is set; limit
# that to this service. Set both yourself if you add a custom domain.
if [ -n "${RENDER_EXTERNAL_URL:-}" ]; then
  export API_URL="${API_URL:-$RENDER_EXTERNAL_URL}"
  export CORS_ORIGINS="${CORS_ORIGINS:-$RENDER_EXTERNAL_URL}"
fi

exec /app/scripts/docker-entrypoint.sh "$@"
