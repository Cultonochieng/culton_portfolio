# culton_portfolio

Personal portfolio and live BEAM runtime inspector built with Erlang/OTP 26, Cowboy 2.12, `bbmustache`, and `jsx`.

## Architecture

The OTP supervision tree runs an HTTP listener on port `8080` alongside two WebSocket channels and a local DETS-backed contact store:

- `/` and section routes (`/about`, `/skills`, `/projects`, `/certificates`, `/contact`) rendered server-side from `priv/templates/*.mustache`
- `/beam` and `/ws/beam` streaming live BEAM VM process, scheduler, and memory telemetry from `cp_beam_inspector`
- `/ws/visitors` broadcasting active socket counts via `cp_visitor_counter` and `cp_ws_registry`
- `/api/contact` handling contact form submissions in `cp_contact_handler` and `cp_contact_store`
- `/cv` serving the static CV PDF directly through `cowboy_static`

## Running locally

```bash
rebar3 compile
rebar3 shell
```

The app listens on `http://localhost:8080`.

## Production release

Build a self-contained OTP release with ERTS bundled:

```bash
rebar3 as prod release
_build/prod/rel/culton_portfolio/bin/culton_portfolio foreground
```

Or build and run via Docker (`Dockerfile` and `fly.toml` target `jnb` on port `8080`):

```bash
docker build -t culton-portfolio .
docker run -p 8080:8080 culton-portfolio
```
