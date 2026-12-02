<?php
// Loaded before every PHP script (auto_prepend_file). OpenRun terminates TLS
// and proxies to the container over http; make PHP see the original scheme
// so that generated urls and secure cookies are right.
if (($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '') === 'https') {
    $_SERVER['HTTPS'] = 'on';
    $_SERVER['REQUEST_SCHEME'] = 'https';
    $_SERVER['SERVER_PORT'] = parse_url('https://' . ($_SERVER['HTTP_HOST'] ?? ''), PHP_URL_PORT) ?: '443';
}
