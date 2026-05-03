# Local OpenGrok for AOSP

This workspace runs OpenGrok 1.14.11 against the local AOSP source tree:

`/Users/zoengpaang/OrbStack/ubuntu/home/zoengpaang/Work/AOSP/android`

OpenGrok data is kept in `data/`, generated configuration is kept in `etc/`, Tomcat runtime files are kept in `tomcat-base/`, and logs are kept in `logs/`.

The default setup uses the native macOS dependencies:

- Java 21 from Android Studio JBR
- Homebrew Tomcat
- Homebrew Universal Ctags

## Start

```sh
./scripts/start.sh
```

OpenGrok will be available at:

<http://localhost:8080/source/>

`start.sh` registers a user LaunchAgent named `com.opengrok.aosp`, so Tomcat keeps running after the command exits.

The first start only starts the web application. Start the AOSP indexer in the background with:

```sh
./scripts/index-background.sh
```

For AOSP this can take a while. Follow progress with:

```sh
./scripts/logs.sh
```

## Reindex

After syncing or changing source files, trigger a manual reindex:

```sh
./scripts/reindex.sh
```

Use `./scripts/index-background.sh` instead if you want the reindex to keep running after the terminal command returns.

Stop a running background indexer with:

```sh
./scripts/stop-indexer.sh
```

## Stop

```sh
./scripts/stop.sh
```

## Tuning Notes

The default config is tuned for fast source search rather than repository history:

- Git history indexing is disabled with `--disableRepository git`.
- `.repo`, `out`, build directories, and common binary build artifacts are ignored.
- The indexer uses `-Xmx8g` and `-T 8`.
- Economical xref mode is enabled with `-e` to reduce disk use and initial indexing time.

Native indexer tuning lives in `scripts/env.sh`.

## Docker Fallback

`docker-compose.yml` and `.env` are kept as a Docker-based alternative. In this environment DockerHub image pull failed because the Docker daemon received an invalid certificate for `registry-1.docker.io`, so the native setup is the active path.
