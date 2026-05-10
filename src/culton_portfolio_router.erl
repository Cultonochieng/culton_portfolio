-module(culton_portfolio_router).

-export([start/0]).

start() ->
    Dispatch = cowboy_router:compile([
        {'_', [
            %% Main portfolio page (all sections)
            {"/", cp_page_handler, #{page => home}},
            {"/about", cp_page_handler, #{page => about}},
            {"/skills", cp_page_handler, #{page => skills}},
            {"/projects", cp_page_handler, #{page => projects}},
            {"/certificates", cp_page_handler, #{page => certificates}},
            {"/contact", cp_page_handler, #{page => contact}},

            %% Live BEAM viewer page
            {"/beam", cp_page_handler, #{page => beam_viewer}},

            %% Contact form API
            {"/api/contact", cp_contact_handler, #{}},

            %% WebSocket endpoint for live BEAM data
            {"/ws/beam", cp_ws_handler, #{}},

            %% WebSocket endpoint for live visitor count (home page)
            {"/ws/visitors", cp_ws_visitor_handler, #{}},

            %% Static files
            {"/static/[...]", cowboy_static,
                {priv_dir, culton_portfolio, "static",
                    [{mimetypes, cow_mimetypes, all}]}},

            %% Direct CV download
            {"/cv", cowboy_static,
                {priv_file, culton_portfolio, "static/docs/CV_Culton_Ochieng.pdf"}}
        ]}
    ]),

    Port = application:get_env(culton_portfolio, port, 8080),
    {ok, _} = cowboy:start_clear(
        http_listener,
        [{port, Port}],
        #{env => #{dispatch => Dispatch}}
    ),
    ok.
