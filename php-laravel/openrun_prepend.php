<?php
// Loaded before every PHP script (auto_prepend_file). OpenRun terminates TLS
// and proxies to the container over http, with the app path stripped. Make
// PHP see the original scheme and path, so that the urls Laravel generates
// are right without configuring trusted proxies in the app.
if (($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '') === 'https') {
    $_SERVER['HTTPS'] = 'on';
    $_SERVER['REQUEST_SCHEME'] = 'https';
    $_SERVER['SERVER_PORT'] = parse_url('https://' . ($_SERVER['HTTP_HOST'] ?? ''), PHP_URL_PORT) ?: '443';
}

// For an app installed on a path, add the app path back, the way a web
// server alias presents it. Laravel then detects the app path as its base url.
$openrunAppPath = rtrim(getenv('CL_APP_PATH') ?: '', '/');
if ($openrunAppPath !== '' && PHP_SAPI !== 'cli') {
    foreach (['REQUEST_URI', 'SCRIPT_NAME', 'PHP_SELF'] as $openrunKey) {
        if (isset($_SERVER[$openrunKey]) && strpos($_SERVER[$openrunKey], $openrunAppPath . '/') !== 0) {
            $_SERVER[$openrunKey] = $openrunAppPath . $_SERVER[$openrunKey];
        }
    }
}
unset($openrunAppPath, $openrunKey);
