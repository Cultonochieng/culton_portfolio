// ============================================
// CULTON OCHIENG — ALIEN TECH INTERACTIVE ENGINE
// ============================================

(function() {
    'use strict';

    // --- 1. Hex Grid Background ---
    function initHexGrid() {
        var canvas = document.getElementById('hex-grid-canvas');
        if (!canvas) return;
        var ctx = canvas.getContext('2d');

        function resize() {
            canvas.width = window.innerWidth;
            canvas.height = window.innerHeight;
            draw();
        }

        function draw() {
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            var size = 40;
            var h = size * Math.sqrt(3);
            var cols = Math.ceil(canvas.width / (size * 1.5)) + 2;
            var rows = Math.ceil(canvas.height / h) + 2;

            ctx.strokeStyle = 'rgba(6, 182, 212, 0.04)';
            ctx.lineWidth = 0.5;

            for (var row = -1; row < rows; row++) {
                for (var col = -1; col < cols; col++) {
                    var x = col * size * 1.5;
                    var y = row * h + (col % 2 === 0 ? 0 : h / 2);
                    drawHex(ctx, x, y, size * 0.55);
                }
            }
        }

        function drawHex(ctx, x, y, r) {
            ctx.beginPath();
            for (var i = 0; i < 6; i++) {
                var angle = (Math.PI / 3) * i - Math.PI / 6;
                var px = x + r * Math.cos(angle);
                var py = y + r * Math.sin(angle);
                if (i === 0) ctx.moveTo(px, py);
                else ctx.lineTo(px, py);
            }
            ctx.closePath();
            ctx.stroke();
        }

        resize();
        window.addEventListener('resize', resize);
    }

    // --- 2. Particle System ---
    function initParticles() {
        var canvas = document.getElementById('particle-canvas');
        if (!canvas) return;
        var ctx = canvas.getContext('2d');
        var particles = [];
        var mouse = { x: -1000, y: -1000 };
        var isMobile = window.innerWidth < 768;
        var count = isMobile ? 35 : 80;
        var maxDist = isMobile ? 100 : 160;

        function resize() {
            canvas.width = window.innerWidth;
            canvas.height = window.innerHeight;
        }
        resize();
        window.addEventListener('resize', resize);
        document.addEventListener('mousemove', function(e) { mouse.x = e.clientX; mouse.y = e.clientY; });

        for (var i = 0; i < count; i++) {
            particles.push({
                x: Math.random() * canvas.width,
                y: Math.random() * canvas.height,
                vx: (Math.random() - 0.5) * 0.3,
                vy: (Math.random() - 0.5) * 0.3,
                r: Math.random() * 1.5 + 0.3,
                isCyan: Math.random() > 0.3
            });
        }

        function animate() {
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            for (var i = 0; i < particles.length; i++) {
                var p = particles[i];
                p.x += p.vx; p.y += p.vy;
                if (p.x < 0) p.x = canvas.width;
                if (p.x > canvas.width) p.x = 0;
                if (p.y < 0) p.y = canvas.height;
                if (p.y > canvas.height) p.y = 0;

                var dx = p.x - mouse.x, dy = p.y - mouse.y;
                var dist = Math.sqrt(dx * dx + dy * dy);
                if (dist < 150) {
                    var force = (150 - dist) / 150;
                    p.x += (dx / dist) * force * 2.5;
                    p.y += (dy / dist) * force * 2.5;
                }

                var color = p.isCyan ? '6, 182, 212' : '16, 185, 129';
                ctx.beginPath();
                ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2);
                ctx.fillStyle = 'rgba(' + color + ', 0.5)';
                ctx.fill();

                for (var j = i + 1; j < particles.length; j++) {
                    var p2 = particles[j];
                    var ddx = p.x - p2.x, ddy = p.y - p2.y;
                    var d = Math.sqrt(ddx * ddx + ddy * ddy);
                    if (d < maxDist) {
                        ctx.beginPath();
                        ctx.moveTo(p.x, p.y);
                        ctx.lineTo(p2.x, p2.y);
                        ctx.strokeStyle = 'rgba(6, 182, 212, ' + (0.12 * (1 - d / maxDist)) + ')';
                        ctx.lineWidth = 0.5;
                        ctx.stroke();
                    }
                }
            }
            requestAnimationFrame(animate);
        }
        animate();
    }

    // --- 3. Cursor Glow ---
    function initCursorGlow() {
        var glow = document.getElementById('cursor-glow');
        if (!glow || 'ontouchstart' in window) return;
        document.addEventListener('mousemove', function(e) {
            glow.style.left = e.clientX + 'px';
            glow.style.top = e.clientY + 'px';
            glow.classList.add('active');
        });
        document.addEventListener('mouseleave', function() { glow.classList.remove('active'); });
    }

    // --- 4. Typing Effect ---
    function initTypingEffect() {
        var el = document.getElementById('typing-text');
        if (!el) return;
        var roles;
        try { roles = JSON.parse(el.getAttribute('data-roles')); } catch (e) { return; }
        if (!roles || roles.length === 0) return;

        var roleIndex = 0, charIndex = 0, isDeleting = false;
        function type() {
            var current = roles[roleIndex];
            if (isDeleting) {
                charIndex--;
                el.textContent = current.substring(0, charIndex);
                if (charIndex === 0) { isDeleting = false; roleIndex = (roleIndex + 1) % roles.length; setTimeout(type, 400); }
                else setTimeout(type, 20);
            } else {
                charIndex++;
                el.textContent = current.substring(0, charIndex);
                if (charIndex === current.length) { isDeleting = true; setTimeout(type, 2500); }
                else setTimeout(type, 60);
            }
        }
        setTimeout(type, 800);
    }

    // --- 5. Scroll Animations ---
    function initScrollAnimations() {
        var elements = document.querySelectorAll('[data-animate]');
        if (elements.length === 0) return;
        var observer = new IntersectionObserver(function(entries) {
            entries.forEach(function(entry) {
                if (entry.isIntersecting) { entry.target.classList.add('animate-in'); observer.unobserve(entry.target); }
            });
        }, { threshold: 0.08, rootMargin: '0px 0px -40px 0px' });
        elements.forEach(function(el) { observer.observe(el); });
    }

    // --- 6. Skill Bars + Counters ---
    function initSkillBars() {
        var bars = document.querySelectorAll('.skill-bar');
        if (bars.length === 0) return;
        var observer = new IntersectionObserver(function(entries) {
            entries.forEach(function(entry) {
                if (entry.isIntersecting) {
                    var bar = entry.target;
                    var level = parseInt(bar.getAttribute('data-level'), 10);
                    bar.style.width = level + '%';
                    var item = bar.closest('.skill-item');
                    if (item) {
                        var counter = item.querySelector('.skill-counter');
                        if (counter) animateCounter(counter, 0, level, 1200);
                    }
                    observer.unobserve(bar);
                }
            });
        }, { threshold: 0.2 });
        bars.forEach(function(bar) { observer.observe(bar); });
    }

    function animateCounter(el, start, end, duration) {
        var startTime = null;
        function step(ts) {
            if (!startTime) startTime = ts;
            var progress = Math.min((ts - startTime) / duration, 1);
            el.textContent = Math.floor(progress * (end - start) + start) + '%';
            if (progress < 1) requestAnimationFrame(step);
        }
        requestAnimationFrame(step);
    }

    // --- 7. 3D Tilt ---
    function initTiltCards() {
        if ('ontouchstart' in window) return;
        document.querySelectorAll('.tilt-card').forEach(function(card) {
            card.addEventListener('mousemove', function(e) {
                var r = card.getBoundingClientRect();
                var x = (e.clientX - r.left) / r.width - 0.5;
                var y = (e.clientY - r.top) / r.height - 0.5;
                card.style.transform = 'perspective(800px) rotateX(' + (y * -8) + 'deg) rotateY(' + (x * 8) + 'deg)';
            });
            card.addEventListener('mouseleave', function() {
                card.style.transform = 'perspective(800px) rotateX(0) rotateY(0)';
            });
        });
    }

    // --- 8. Active Nav ---
    function initActiveNav() {
        var sections = document.querySelectorAll('section[id]');
        var links = document.querySelectorAll('.nav-link');
        if (sections.length === 0) return;
        window.addEventListener('scroll', function() {
            var pos = window.scrollY + 200;
            sections.forEach(function(s) {
                if (pos >= s.offsetTop && pos < s.offsetTop + s.offsetHeight) {
                    var id = s.getAttribute('id');
                    links.forEach(function(l) {
                        l.classList.toggle('active', l.getAttribute('href') === '/#' + id);
                    });
                }
            });
        });
    }

    // --- 9. Smooth Scroll ---
    function initSmoothScroll() {
        document.querySelectorAll('a[href^="/#"]').forEach(function(link) {
            link.addEventListener('click', function(e) {
                var target = document.querySelector(link.getAttribute('href').replace('/', ''));
                if (target) { e.preventDefault(); target.scrollIntoView({ behavior: 'smooth', block: 'start' }); }
            });
        });
    }

    // --- 10. Mobile Menu ---
    function initMobileMenu() {
        var toggle = document.getElementById('menu-toggle');
        var menu = document.getElementById('mobile-menu');
        if (!toggle || !menu) return;

        function closeMenu() {
            menu.classList.add('hidden');
            var icon = document.getElementById('menu-icon');
            if (icon) icon.setAttribute('d', 'M4 6h16M4 12h16M4 18h16');
        }

        toggle.addEventListener('click', function() {
            var isHidden = menu.classList.toggle('hidden');
            var icon = document.getElementById('menu-icon');
            if (icon) icon.setAttribute('d', isHidden ? 'M4 6h16M4 12h16M4 18h16' : 'M6 18L18 6M6 6l12 12');
        });
        menu.querySelectorAll('a').forEach(function(l) { l.addEventListener('click', closeMenu); });
        window.addEventListener('scroll', function() { if (!menu.classList.contains('hidden')) closeMenu(); });
    }

    // --- 11. Navbar Scroll ---
    function initNavbarScroll() {
        var navbar = document.getElementById('navbar');
        if (!navbar) return;
        window.addEventListener('scroll', function() {
            navbar.classList.toggle('nav-scrolled', window.scrollY > 50);
        });
    }

    // --- 12. Contact Form ---
    function initContactForm() {
        var form = document.getElementById('contact-form');
        var status = document.getElementById('contact-status');
        var submit = document.getElementById('contact-submit');
        if (!form) return;

        form.addEventListener('submit', function(e) {
            e.preventDefault();
            var span = submit.querySelector('span');
            submit.disabled = true;
            if (span) span.textContent = 'Sending...';
            status.classList.add('hidden');

            fetch('/api/contact', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: new URLSearchParams(new FormData(form)).toString()
            })
            .then(function(r) { return r.json(); })
            .then(function(data) {
                if (data.ok) {
                    status.textContent = data.message;
                    status.className = 'text-sm text-center py-2 rounded text-cyan-400 bg-cyan-500/10';
                    form.reset();
                } else {
                    status.textContent = data.error || 'Something went wrong.';
                    status.className = 'text-sm text-center py-2 rounded text-red-400 bg-red-500/10';
                }
            })
            .catch(function() {
                status.textContent = 'Network error. Please try again.';
                status.className = 'text-sm text-center py-2 rounded text-red-400 bg-red-500/10';
            })
            .finally(function() {
                submit.disabled = false;
                var span = submit.querySelector('span');
                if (span) span.textContent = 'Send Message';
            });
        });
    }

    // --- 13. Project Expand ---
    function initProjectExpand() {
        document.querySelectorAll('.project-expand').forEach(function(btn) {
            btn.addEventListener('click', function() {
                var card = btn.closest('.project-card');
                if (!card) return;
                var desc = card.querySelector('.project-long');
                if (!desc) return;
                var expanded = desc.classList.toggle('expanded');
                desc.classList.remove('hidden');
                btn.textContent = expanded ? '- Less' : '+ Details';
            });
        });
    }

    // --- 14. Certificate Icons ---
    function initCertIcons() {
        var icons = {
            trophy: '<svg class="w-5 h-5 text-cyan-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 3h14M9 3v2a3 3 0 006 0V3M5 3a2 2 0 00-2 2v2a5 5 0 004 4.9V17h2v4h6v-4h2v-5.1A5 5 0 0021 7V5a2 2 0 00-2-2"/></svg>',
            shield: '<svg class="w-5 h-5 text-cyan-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"/></svg>',
            users: '<svg class="w-5 h-5 text-cyan-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"/></svg>',
            star: '<svg class="w-5 h-5 text-cyan-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11.049 2.927c.3-.921 1.603-.921 1.902 0l1.519 4.674a1 1 0 00.95.69h4.915c.969 0 1.371 1.24.588 1.81l-3.976 2.888a1 1 0 00-.363 1.118l1.518 4.674c.3.922-.755 1.688-1.538 1.118l-3.976-2.888a1 1 0 00-1.176 0l-3.976 2.888c-.783.57-1.838-.197-1.538-1.118l1.518-4.674a1 1 0 00-.363-1.118l-3.976-2.888c-.784-.57-.38-1.81.588-1.81h4.914a1 1 0 00.951-.69l1.519-4.674z"/></svg>',
            server: '<svg class="w-5 h-5 text-cyan-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 12h14M5 12a2 2 0 01-2-2V6a2 2 0 012-2h14a2 2 0 012 2v4a2 2 0 01-2 2M5 12a2 2 0 00-2 2v4a2 2 0 002 2h14a2 2 0 002-2v-4a2 2 0 00-2-2m-2-4h.01M17 16h.01"/></svg>',
            code: '<svg class="w-5 h-5 text-cyan-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 20l4-16m4 4l4 4-4 4M6 16l-4-4 4-4"/></svg>',
            cloud: '<svg class="w-5 h-5 text-cyan-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 15a4 4 0 004 4h9a5 5 0 10-.1-9.999 5.002 5.002 0 10-9.78 2.096A4.001 4.001 0 003 15z"/></svg>'
        };
        document.querySelectorAll('.cert-icon').forEach(function(el) {
            var name = el.getAttribute('data-icon');
            if (name && icons[name]) el.innerHTML = icons[name];
        });
    }

    // --- 15. Visitor WebSocket ---
    function initVisitorWS() {
        var el = document.getElementById('nav-visitors');
        if (!el) return;
        var proto = location.protocol === 'https:' ? 'wss:' : 'ws:';
        var delay = 1000;
        function connect() {
            var ws = new WebSocket(proto + '//' + location.host + '/ws/visitors');
            ws.onmessage = function(e) {
                try {
                    var msg = JSON.parse(e.data);
                    if (msg.type === 'visitors') el.textContent = msg.count;
                } catch (err) {}
            };
            ws.onclose = function() { setTimeout(function() { delay = Math.min(delay * 2, 30000); connect(); }, delay); };
            ws.onopen = function() { delay = 1000; };
        }
        connect();
    }

    // --- Init ---
    document.addEventListener('DOMContentLoaded', function() {
        initHexGrid();
        initParticles();
        initCursorGlow();
        initTypingEffect();
        initScrollAnimations();
        initSkillBars();
        initTiltCards();
        initActiveNav();
        initSmoothScroll();
        initMobileMenu();
        initNavbarScroll();
        initContactForm();
        initProjectExpand();
        initCertIcons();
        initVisitorWS();
    });
})();
