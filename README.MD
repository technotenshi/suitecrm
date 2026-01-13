# SuiteCRM Local Dev

This repo contains a Docker-based local environment for SuiteCRM 7.

## Prerequisites

- Docker and Docker Compose
- SuiteCRM 7 zip file placed at the repo root (example: `SuiteCRM-7.15.0.zip`)

## Setup

1) Create the database data directory:

```sh
mkdir -p ./db/data
```

2) Extract SuiteCRM into `./suite`:

```sh
mkdir -p ./suite
unzip SuiteCRM-7.15.0.zip -d ./suite
# If the zip creates a nested folder, move its contents up one level:
if [ -d ./suite/SuiteCRM-7.15.0 ]; then
  mv ./suite/SuiteCRM-7.15.0/* ./suite/
  rmdir ./suite/SuiteCRM-7.15.0
fi
```

3) Fix permissions for SuiteCRM writable directories (important)

SuiteCRM generates assets under ./suite/cache (CSS/JS). Nginx serves these as static files and must be able to read and traverse these directories. If permissions are too restrictive, you will see nginx errors like:
"stat() ... failed (13: Permission denied)" and the browser will report wrong MIME types or missing JS/CSS.

Run:

```sh
# Baseline: readable + traversable
chmod -R 755 ./suite

# Writable directories: allow PHP-FPM to write and nginx to read
chmod -R 775 ./suite/cache ./suite/custom ./suite/modules ./suite/themes ./suite/data ./suite/upload
```

4) Create your environment file from the template:

```sh
cp .env.sample .env
```

Fill in the database values, then set UID and GID to your current user:

```sh
id -u   # UID
id -g   # GID
```

Example `.env` values:

```env
MYSQL_ROOT_PASSWORD=change_me
MYSQL_DATABASE=suitecrm
MYSQL_USER=suitecrm
MYSQL_PASSWORD=change_me
UID=1000
GID=1000
```

5) Build and start the containers:

```sh
docker compose up -d --build
```

## Notes

- The `./db/data` directory must exist before the database container starts.
- The `./suite` directory is mounted into `/opt/app` in the containers.
- If JS/CSS returns 404 and nginx logs show "(13: Permission denied)" for files under /opt/app/cache, re-run the chmod commands above.
