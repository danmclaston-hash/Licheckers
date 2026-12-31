# Licheckers game server

Plays online games for the app: quick pairing, friend challenges, clocks,
draw / takeback / rematch, chat, watching (TV) and live Arena and Swiss
tournaments. Every move is checked with the same rules code as the app.

## Run it on your computer (development mode)

    cd server
    dart pub get
    dart run bin/server.dart

Without `SUPABASE_URL` it keeps everything in memory and trusts any token
written as `id:Name`. That is only for testing on your own machine.

## Run it for real

Set these environment variables on the cloud host (never in the code):

| Name | What |
|---|---|
| `SUPABASE_URL` | your Licheckers Supabase project URL |
| `SUPABASE_ANON_KEY` | the public (anon / publishable) key |
| `SUPABASE_SERVICE_KEY` | a secret key, `sb_secret_...` (never the public one) |
| `PORT` | given by the host, default 8080 |

Build and start the container from the repository root:

    docker build -f server/Dockerfile -t licheckers-server .
    docker run -p 8080:8080 --env-file server.env licheckers-server

Check it works: open `https://<your-host>/health`, it answers `ok`.
The app connects to `wss://<your-host>/ws`.

## Tests

    dart test
