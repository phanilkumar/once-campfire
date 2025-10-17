# Once‑Campfire Docker commands

This image runs in production and starts all processes via `bin/boot` reading the `Procfile` (web, redis, workers). If port 3000 is busy on your host, map to 3001.

## Build the image
```bash
docker build -t campfire .
```

## Generate a secret (required in production)
Use Ruby or OpenSSL:
```bash
export SECRET_KEY_BASE=$(ruby -rsecurerandom -e 'print SecureRandom.hex(64)')
# or
export SECRET_KEY_BASE=$(openssl rand -hex 64)
```

## Run the full stack (web + redis + workers)
- Host port 3001 (recommended if 3000 is busy):
```bash
docker run --rm --name campfire \
  -p 3001:3000 \
  -e SECRET_KEY_BASE="$SECRET_KEY_BASE" \
  campfire
```
- Host port 3000 (if free):
```bash
docker run --rm --name campfire -p 3000:3000 -e SECRET_KEY_BASE="$SECRET_KEY_BASE" campfire
```

## Run with persistence (mount db, storage, logs)
```bash
docker run --rm --name campfire \
  -p 3001:3000 \
  -e SECRET_KEY_BASE="$SECRET_KEY_BASE" \
  -v "$PWD/db:/rails/db" \
  -v "$PWD/storage:/rails/storage" \
  -v "$PWD/log:/rails/log" \
  campfire
```

## Run in background and manage
```bash
# Start in background
docker run -d --name campfire -p 3001:3000 -e SECRET_KEY_BASE="$SECRET_KEY_BASE" campfire

# Tail logs
docker logs -f campfire

# Stop container
docker stop campfire

# Remove container (if needed)
docker rm -f campfire
```

## Web‑only (skip workers and redis)
Override the default command to run only Puma:
```bash
docker run --rm --name campfire \
  -p 3001:3000 \
  -e SECRET_KEY_BASE="$SECRET_KEY_BASE" \
  campfire bin/rails s -b 0.0.0.0 -p 3000
```

## Rails console and tasks
```bash
# Console (ephemeral)
docker run -it --rm \
  -e SECRET_KEY_BASE="$SECRET_KEY_BASE" \
  -v "$PWD/db:/rails/db" -v "$PWD/storage:/rails/storage" \
  campfire bin/rails console

# Migrate (ephemeral)
docker run --rm \
  -e SECRET_KEY_BASE="$SECRET_KEY_BASE" \
  -v "$PWD/db:/rails/db" -v "$PWD/storage:/rails/storage" \
  campfire bin/rails db:migrate

# Prepare DB (create + migrate) (ephemeral)
docker run --rm \
  -e SECRET_KEY_BASE="$SECRET_KEY_BASE" \
  -v "$PWD/db:/rails/db" -v "$PWD/storage:/rails/storage" \
  campfire bin/rails db:prepare
```

## Exec into a running container
```bash
docker exec -it campfire bash
```

## Using an env file
```bash
echo "SECRET_KEY_BASE=$SECRET_KEY_BASE" > .env

docker run --rm --name campfire \
  -p 3001:3000 \
  --env-file .env \
  campfire
```

## Notes
- Inside the container, Puma binds to `0.0.0.0:$PORT` (default `3000`).
- The image is production‑oriented; code changes require rebuilding unless you mount app dirs and accept trade‑offs.
- If host port 3000 is occupied (e.g., by Docker Desktop), use `-p 3001:3000` and visit http://localhost:3001`.
