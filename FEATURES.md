# Features

Numbered register of every feature; a number is never reused. Every feature is covered by tests listed in [TESTS.md](TESTS.md); the guard `tests/docs-contract.sh` fails when a feature has no test.

- **F1 — WordPress files without PHP content.** The image serves the static files of the latest WordPress release from `/app`, such as stylesheets, scripts and images. Every PHP file of WordPress is present and empty, so nginx knows which PHP files exist and forwards them, and never holds their content. Found in the existing image.
- **F2 — PHP forwarded to the WordPress backend.** Requests for PHP files go to the PHP-FPM service `wordpress-php-fpm` on port `9000`, the service name of the examples; `PHP_FPM_HOST` and `PHP_FPM_PORT` name another service at container start. Found in the existing image.
- **F3 — Headless image.** The image has no shell, no busybox and no perl; only nginx runs, as an unprivileged user. Found in the existing image.
- **F4 — Published for amd64 and arm64.** Every push builds the image natively for both architectures and publishes it under one tag on Docker Hub, with the reusable workflow of `mwaeckerlin/scratch`. Found in the existing image.
- **F5 — Long response headers from PHP.** A response header block of up to 16kB from the WordPress backend reaches the browser, so the logout redirect to the end-session address of an OpenID Connect identity provider, which carries an ID token, does not end in a gateway error.
