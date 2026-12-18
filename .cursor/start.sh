#!/usr/bin/env bash
set -euo pipefail

sudo service postgresql start

if (echo >/dev/tcp/127.0.0.1/3000) >/dev/null 2>&1; then
  exit 0
fi

export DATABASE_URL="postgresql://ubuntu@127.0.0.1:5432/lifeplan"
export DATABASE_DIRECT_URL="$DATABASE_URL"
cd lifeplan
exec npm run dev -- --port 3000
