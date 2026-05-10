-module(cp_template).

-export([render/2]).

render(Page, Context) ->
    TemplateDir = template_dir(),
    LayoutFile = filename:join(TemplateDir, "layout.mustache"),
    PageFile = filename:join(TemplateDir, atom_to_list(Page) ++ ".mustache"),
    {ok, LayoutBin} = file:read_file(LayoutFile),
    {ok, PageBin} = file:read_file(PageFile),
    LayoutTpl = bbmustache:parse_binary(LayoutBin),
    PageRendered = bbmustache:compile(bbmustache:parse_binary(PageBin), Context,
        [{key_type, atom}]),
    FullContext = Context#{content => iolist_to_binary(PageRendered)},
    bbmustache:compile(LayoutTpl, FullContext, [{key_type, atom}]).

template_dir() ->
    PrivDir = code:priv_dir(culton_portfolio),
    filename:join(PrivDir, "templates").
