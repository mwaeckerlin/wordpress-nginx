# Changelog

- 2026-12-03 **1.0.3**
    - A push cancels the running pipeline of an earlier commit of the same branch; a pipeline started by hand is never cancelled
    - The image tests build the image under a tag of their own for the checkout, under its lock, and remove it afterwards; their containers carry the owner of the checkout and an absent interpreter counts only with status 127
    - A response header block of up to 16kB from PHP passes, so the logout redirect to the end-session address of an OpenID Connect identity provider no longer ends in a gateway error
    - `BIND_ADDRESS` limits the port that the example publishes to one address of the host, `127.0.0.1` for the local machine alone; without it the port stays on every address, IPv4 and IPv6, as before
    - The test suite proves that every PHP file of WordPress is in the image and empty; the features and tests are listed in FEATURES.md and TESTS.md

- 2026-10-22 **1.0.2**
    - `PHP_FPM_HOST` defaults to `wordpress-php-fpm`, the service name of the examples, instead of `php-fpm`; a stack whose PHP service is named `php-fpm` sets `PHP_FPM_HOST: php-fpm`

- 2026-09-26 **1.0.1**
    - The image is published for amd64 and arm64 under one tag, built, tested and published automatically on every change and every week
