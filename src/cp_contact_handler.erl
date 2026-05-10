-module(cp_contact_handler).

-export([init/2]).

init(Req0, State) ->
    case cowboy_req:method(Req0) of
        <<"POST">> ->
            handle_post(Req0, State);
        _ ->
            Req = cowboy_req:reply(405,
                #{<<"content-type">> => <<"application/json">>},
                jsx:encode(#{error => <<"Method not allowed">>}),
                Req0),
            {ok, Req, State}
    end.

handle_post(Req0, State) ->
    {ok, Body, Req1} = cowboy_req:read_urlencoded_body(Req0),
    Name = proplists:get_value(<<"name">>, Body, <<>>),
    Email = proplists:get_value(<<"email">>, Body, <<>>),
    Message = proplists:get_value(<<"message">>, Body, <<>>),
    case validate(Name, Email, Message) of
        ok ->
            {ok, _Id} = cp_contact_store:save(#{
                name => Name,
                email => Email,
                message => Message
            }),
            Req = cowboy_req:reply(200,
                #{<<"content-type">> => <<"application/json">>},
                jsx:encode(#{ok => true, message => <<"Message received. I'll get back to you.">>}),
                Req1),
            {ok, Req, State};
        {error, Reason} ->
            Req = cowboy_req:reply(400,
                #{<<"content-type">> => <<"application/json">>},
                jsx:encode(#{ok => false, error => Reason}),
                Req1),
            {ok, Req, State}
    end.

validate(Name, _Email, _Message) when byte_size(Name) =:= 0 ->
    {error, <<"Name is required">>};
validate(Name, _Email, _Message) when byte_size(Name) > 100 ->
    {error, <<"Name is too long">>};
validate(_Name, Email, _Message) when byte_size(Email) =:= 0 ->
    {error, <<"Email is required">>};
validate(_Name, Email, Message) ->
    case binary:match(Email, <<"@">>) of
        nomatch ->
            {error, <<"Invalid email address">>};
        _ ->
            validate_message(Message)
    end.

validate_message(Message) when byte_size(Message) =:= 0 ->
    {error, <<"Message is required">>};
validate_message(Message) when byte_size(Message) > 2000 ->
    {error, <<"Message is too long">>};
validate_message(_Message) ->
    ok.
