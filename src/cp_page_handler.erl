-module(cp_page_handler).

-export([init/2]).

init(Req, #{page := Page} = State) ->
    Context = build_context(Page),
    Body = cp_template:render(Page, Context),
    Req2 = cowboy_req:reply(200,
        #{<<"content-type">> => <<"text/html; charset=utf-8">>},
        Body, Req),
    {ok, Req2, State}.

build_context(beam_viewer) ->
    base_context(<<"BEAM Viewer — Live Erlang VM Introspection">>);
build_context(_Page) ->
    Context = base_context(<<"Software Developer & Linguistics Student">>),
    Context#{
        %% Hero
        tagline => <<"Building fault-tolerant systems with Erlang, Rust & Python">>,
        hero_roles => jsx:encode([
            <<"Software Developer">>,
            <<"Erlang/OTP Engineer">>,
            <<"Full-Stack Builder">>,
            <<"Systems Thinker">>
        ]),
        hero_intro => <<"Software developer based in Kenya, building systems that stay up, handle concurrency without breaking a sweat, and solve real problems. Currently finishing my degree while shipping production code.">>,
        photo_url => <<"/static/images/Culton-scaled.webp">>,

        %% About
        about_p1 => <<"I'm a software developer and Linguistics & IT student at Maseno University, graduating December 2026. I got into programming because I like building things that work — reliably, under load, without hand-holding.">>,
        about_p2 => <<"I gravitate toward languages that force you to think about systems — Erlang for concurrency and fault tolerance, Rust for memory safety and performance, Python for getting things done fast. My linguistics background gives me a unique edge in NLP, content evaluation, and cross-cultural communication.">>,
        about_p3 => <<"Previously interned at the Kenya Rural Roads Authority doing IT support. Currently building production systems as a full-stack developer. Looking for opportunities where I can build backend systems and distributed applications.">>,

        %% Quick facts
        location => <<"Migori County, Kenya">>,
        education_short => <<"B.A. Linguistics & IT — Maseno University">>,
        focus_areas => <<"Backend · Distributed Systems · Fault Tolerance">>,
        languages_spoken => <<"English (Advanced) · Swahili (Native)">>,

        %% Experience
        experiences => [
            #{
                role => <<"Full-Stack Developer">>,
                company => <<"Pintorex Construction">>,
                period => <<"2024 — Present">>,
                location => <<"Remote">>,
                description => <<"Building and maintaining a production Node.js/Express web application with Tailwind CSS frontend. Implemented authentication with bcrypt, security hardening with Helmet.js, rate limiting, and a document generation system. The site serves as both a public-facing website and a secure client portal.">>,
                tech_tags => [
                    #{tag => <<"Node.js">>},
                    #{tag => <<"Express">>},
                    #{tag => <<"Tailwind CSS">>},
                    #{tag => <<"bcrypt">>},
                    #{tag => <<"Helmet.js">>}
                ],
                is_current => true
            },
            #{
                role => <<"IT Support Intern">>,
                company => <<"Kenya Rural Roads Authority (KeRRA)">>,
                period => <<"May — Jul 2025">>,
                location => <<"Migori, Kenya">>,
                description => <<"Provided comprehensive IT support for the regional office. Troubleshot hardware and software issues, managed data entry and digital scanning workflows, drafted technical reports, and maintained operational readiness of computer systems.">>,
                tech_tags => [
                    #{tag => <<"IT Support">>},
                    #{tag => <<"Data Management">>},
                    #{tag => <<"Technical Writing">>}
                ],
                is_current => false
            }
        ],

        %% Skill categories
        skill_categories => [
            #{
                category_name => <<"Systems & Backend">>,
                category_icon => <<"server">>,
                skills_list => [
                    #{skill_name => <<"Erlang/OTP">>, skill_level => <<"75">>},
                    #{skill_name => <<"Rust">>, skill_level => <<"65">>},
                    #{skill_name => <<"Python">>, skill_level => <<"80">>}
                ]
            },
            #{
                category_name => <<"Web Development">>,
                category_icon => <<"code">>,
                skills_list => [
                    #{skill_name => <<"JavaScript ES6+">>, skill_level => <<"75">>},
                    #{skill_name => <<"Node.js">>, skill_level => <<"70">>},
                    #{skill_name => <<"HTML5 / CSS3">>, skill_level => <<"85">>},
                    #{skill_name => <<"Tailwind CSS">>, skill_level => <<"75">>},
                    #{skill_name => <<"Angular">>, skill_level => <<"60">>}
                ]
            },
            #{
                category_name => <<"Security">>,
                category_icon => <<"shield">>,
                skills_list => [
                    #{skill_name => <<"Authentication (bcrypt)">>, skill_level => <<"70">>},
                    #{skill_name => <<"Security Hardening">>, skill_level => <<"65">>},
                    #{skill_name => <<"Rate Limiting">>, skill_level => <<"70">>},
                    #{skill_name => <<"Input Sanitization">>, skill_level => <<"65">>}
                ]
            },
            #{
                category_name => <<"Infrastructure & Tools">>,
                category_icon => <<"cloud">>,
                skills_list => [
                    #{skill_name => <<"Docker">>, skill_level => <<"65">>},
                    #{skill_name => <<"Linux">>, skill_level => <<"75">>},
                    #{skill_name => <<"Git">>, skill_level => <<"80">>},
                    #{skill_name => <<"Fly.io / Render">>, skill_level => <<"60">>}
                ]
            }
        ],

        %% Projects
        projects => [
            #{
                project_name => <<"Pintorex Construction">>,
                project_desc => <<"Full-stack production web application for a construction company. Features a quotation generator, secure document portal, project gallery, and responsive design.">>,
                project_long => <<"Built with Express.js backend and Tailwind CSS frontend. Implements bcrypt authentication, Helmet.js security headers, express-rate-limit, input sanitization with validator.js, and session management. Deployed on Render with CI/CD.">>,
                project_url => <<"https://pintorexconstruction.onrender.com/">>,
                project_tech => [
                    #{tag => <<"Node.js">>},
                    #{tag => <<"Express">>},
                    #{tag => <<"Tailwind CSS">>},
                    #{tag => <<"bcrypt">>},
                    #{tag => <<"Render">>}
                ],
                is_external => true
            },
            #{
                project_name => <<"This Portfolio">>,
                project_desc => <<"The site you're looking at right now. Built entirely in Erlang — Cowboy HTTP server, OTP supervision trees, live BEAM process visualization over WebSocket.">>,
                project_long => <<"No frameworks. Cowboy serves HTTP and WebSocket connections. bbmustache renders templates. A gen_server supervisor tree manages visitor counting, BEAM introspection, WebSocket registry, and contact storage via DETS. Deployed to Fly.io in Johannesburg.">>,
                project_url => <<"/beam">>,
                project_tech => [
                    #{tag => <<"Erlang/OTP">>},
                    #{tag => <<"Cowboy">>},
                    #{tag => <<"bbmustache">>},
                    #{tag => <<"WebSocket">>},
                    #{tag => <<"Fly.io">>}
                ],
                is_external => false
            },
            #{
                project_name => <<"Voting Tech System">>,
                project_desc => <<"A technology-based voting system designed to improve election integrity. Presented at the 57th National Kenya Science & Engineering Fair.">>,
                project_long => <<"Developed a computer science project addressing election fairness through technology. Competed in the Computer Science category at the national level, earning Position 1 at the sub-county stage.">>,
                project_url => <<"#">>,
                project_tech => [
                    #{tag => <<"Computer Science">>},
                    #{tag => <<"Civic Tech">>},
                    #{tag => <<"Research">>}
                ],
                is_external => false
            }
        ],

        %% Certificates
        certificates => [
            #{
                cert_name => <<"Kenya Science & Engineering Fair">>,
                cert_issuer => <<"National Science Fair">>,
                cert_detail => <<"Position 1, Computer Science — 57th National Fair (2019)">>,
                cert_icon => <<"trophy">>
            },
            #{
                cert_name => <<"Getting Started with Cybersecurity">>,
                cert_issuer => <<"Online Certification">>,
                cert_detail => <<"Foundations of cybersecurity principles and practices">>,
                cert_icon => <<"shield">>
            },
#{
                cert_name => <<"Youth in Hospitality">>,
                cert_issuer => <<"Hilton Nairobi">>,
                cert_detail => <<"Careers@HiltonLive — Hospitality industry exposure (2018)">>,
                cert_icon => <<"star">>
            }
        ],

        %% Education
        education => [
            #{
                degree => <<"B.A. Linguistics & Information Technology">>,
                institution => <<"Maseno University">>,
                edu_period => <<"2022 — 2026 (Expected Dec 2026)">>,
                is_current => true
            },
            #{
                degree => <<"Kenya Certificate of Secondary Education (KCSE)">>,
                institution => <<"Ofafa Jericho High School, Nairobi">>,
                edu_period => <<"2017 — 2021">>,
                is_current => false
            }
        ],

        %% Community
        community => [],

        %% Contact
        email => <<"piersonochieng@gmail.com">>,
        phone => <<"+254 797 719 379">>,
        linkedin_url => <<"https://www.linkedin.com/in/cultonochieng-a654611b4">>,
        github_url => <<"https://github.com/Cultonochieng">>,

        %% Live data
        visitor_count => cp_visitor_counter:get_count()
    }.

base_context(Title) ->
    {{Year, _, _}, _} = calendar:universal_time(),
    #{
        title => Title,
        name => <<"Culton Ochieng">>,
        year => integer_to_binary(Year)
    }.
