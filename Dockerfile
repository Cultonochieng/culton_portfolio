FROM erlang:26-alpine AS builder

RUN apk add --no-cache git

WORKDIR /app

COPY rebar.config rebar.lock* ./
RUN rebar3 compile || true

COPY config/ config/
COPY src/ src/
COPY priv/ priv/

RUN rebar3 as prod release

FROM alpine:3.19

RUN apk add --no-cache openssl ncurses-libs libstdc++ libgcc

WORKDIR /app

COPY --from=builder /app/_build/prod/rel/culton_portfolio ./

ENV PORT=8080
EXPOSE 8080

CMD ["bin/culton_portfolio", "foreground"]
