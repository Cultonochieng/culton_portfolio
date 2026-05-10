// BEAM Process Viewer - WebSocket client
(function() {
    var ws;
    var reconnectDelay = 1000;
    var maxReconnectDelay = 30000;

    function connect() {
        var protocol = window.location.protocol === 'https:' ? 'wss:' : 'ws:';
        ws = new WebSocket(protocol + '//' + window.location.host + '/ws/beam');

        ws.onopen = function() {
            reconnectDelay = 1000;
            setStatus('connected');
        };

        ws.onclose = function() {
            setStatus('disconnected');
            setTimeout(function() {
                reconnectDelay = Math.min(reconnectDelay * 2, maxReconnectDelay);
                connect();
            }, reconnectDelay);
        };

        ws.onerror = function() {
            setStatus('error');
        };

        ws.onmessage = function(event) {
            var msg = JSON.parse(event.data);
            switch (msg.type) {
                case 'snapshot':
                    renderSnapshot(msg.data);
                    break;
                case 'visitors':
                    updateVisitors(msg.count);
                    break;
            }
        };
    }

    function setStatus(state) {
        var dot = document.getElementById('ws-dot');
        var label = document.getElementById('ws-label');
        if (!dot || !label) return;

        switch (state) {
            case 'connected':
                dot.className = 'w-2.5 h-2.5 rounded-full bg-emerald-500 animate-pulse';
                label.textContent = 'Connected';
                label.className = 'text-emerald-400';
                break;
            case 'disconnected':
                dot.className = 'w-2.5 h-2.5 rounded-full bg-amber-500';
                label.textContent = 'Reconnecting...';
                label.className = 'text-amber-400';
                break;
            case 'error':
                dot.className = 'w-2.5 h-2.5 rounded-full bg-red-500';
                label.textContent = 'Error';
                label.className = 'text-red-400';
                break;
        }
    }

    function renderSnapshot(data) {
        if (!data) return;

        // System info
        setText('otp-release', 'OTP ' + (data.system && data.system.otp_release || '--'));
        setText('uptime', formatUptime(data.system && data.system.uptime_seconds || 0));
        setText('process-count', data.process_count || '--');
        setText('visitor-count', data.visitors || '0');

        // Memory
        if (data.memory) {
            var total = data.memory.total || 1;
            setMemBar('total', data.memory.total, total);
            setMemBar('processes', data.memory.processes, total);
            setMemBar('binary', data.memory.binary, total);
            setMemBar('ets', data.memory.ets, total);
            setMemBar('atom', data.memory.atom, total);
        }

        // Supervision tree
        if (data.tree) {
            renderTree(data.tree);
        }

        // Schedulers
        if (data.schedulers && data.schedulers.length > 0) {
            renderSchedulers(data.schedulers);
        }
    }

    function renderTree(tree) {
        var container = document.getElementById('tree-container');
        if (!container) return;
        container.innerHTML = buildTreeHtml(tree, 0);
    }

    function buildTreeHtml(node, depth) {
        var indent = '';
        for (var i = 0; i < depth; i++) {
            indent += '<span class="text-gray-700 select-none">' + (i === depth - 1 ? '├── ' : '│   ') + '</span>';
        }

        var isSup = node.type === 'supervisor';
        var color = isSup ? 'text-cyan-400' : 'text-emerald-400';
        var badge = isSup ? 'bg-cyan-500/10 text-cyan-400' : 'bg-emerald-500/10 text-emerald-400';

        var html = '<div class="flex items-center gap-2 py-1 node-active">';
        html += indent;
        html += '<span class="' + color + ' font-medium">' + escapeHtml(node.name) + '</span>';
        html += '<span class="text-[10px] px-1.5 py-0.5 rounded ' + badge + '">' + node.type + '</span>';

        if (node.pid && node.pid !== 'undefined') {
            html += '<span class="text-gray-600 text-xs">' + escapeHtml(node.pid) + '</span>';
        }

        if (node.reductions !== undefined && node.reductions > 0) {
            html += '<span class="text-gray-600 text-[10px]">reds:' + formatNumber(node.reductions) + '</span>';
        }

        if (node.memory !== undefined && node.memory > 0) {
            html += '<span class="text-gray-600 text-[10px]">' + formatBytes(node.memory) + '</span>';
        }

        if (node.message_queue_len !== undefined && node.message_queue_len > 0) {
            html += '<span class="text-amber-400 text-[10px]">mq:' + node.message_queue_len + '</span>';
        }

        html += '</div>';

        if (node.children) {
            for (var i = 0; i < node.children.length; i++) {
                html += buildTreeHtml(node.children[i], depth + 1);
            }
        }

        return html;
    }

    function renderSchedulers(schedulers) {
        var container = document.getElementById('scheduler-bars');
        if (!container) return;

        var html = '';
        for (var i = 0; i < schedulers.length; i++) {
            var s = schedulers[i];
            var util = s.utilization || 0;
            var barColor = util > 80 ? 'bg-red-500' : util > 50 ? 'bg-amber-500' : 'bg-emerald-500';
            html += '<div>';
            html += '<div class="flex justify-between text-xs mb-1">';
            html += '<span class="text-gray-400">Scheduler ' + s.id + '</span>';
            html += '<span class="text-gray-500 font-mono">' + util.toFixed(1) + '%</span>';
            html += '</div>';
            html += '<div class="h-2 bg-gray-800 rounded-full overflow-hidden">';
            html += '<div class="h-full ' + barColor + ' rounded-full transition-all duration-500" style="width:' + util + '%"></div>';
            html += '</div>';
            html += '</div>';
        }
        container.innerHTML = html;
    }

    function updateVisitors(count) {
        setText('visitor-count', count);
    }

    function setMemBar(name, value, total) {
        var label = document.getElementById('mem-' + name);
        var bar = document.getElementById('mem-' + name + '-bar');
        if (label) label.textContent = formatBytes(value);
        if (bar) bar.style.width = Math.min((value / total) * 100, 100) + '%';
    }

    function setText(id, text) {
        var el = document.getElementById(id);
        if (!el) return;
        if (el.textContent !== String(text)) {
            el.textContent = text;
            el.classList.remove('node-active');
            void el.offsetWidth;
            el.classList.add('node-active');
        }
    }

    function formatBytes(bytes) {
        if (bytes === 0) return '0 B';
        var units = ['B', 'KB', 'MB', 'GB'];
        var i = Math.floor(Math.log(bytes) / Math.log(1024));
        return (bytes / Math.pow(1024, i)).toFixed(1) + ' ' + units[i];
    }

    function formatNumber(num) {
        if (num >= 1000000) return (num / 1000000).toFixed(1) + 'M';
        if (num >= 1000) return (num / 1000).toFixed(1) + 'K';
        return num.toString();
    }

    function formatUptime(seconds) {
        var h = Math.floor(seconds / 3600);
        var m = Math.floor((seconds % 3600) / 60);
        var s = seconds % 60;
        if (h > 0) return h + 'h ' + m + 'm';
        if (m > 0) return m + 'm ' + s + 's';
        return s + 's';
    }

    function escapeHtml(str) {
        var div = document.createElement('div');
        div.appendChild(document.createTextNode(str));
        return div.innerHTML;
    }

    // Start connection
    connect();
})();
