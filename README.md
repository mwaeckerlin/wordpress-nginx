# Minimalistic Secure NGINX Webserver Docker Image for WordPress

This image is about 66MB in size and has no shell, so it is small, fast and secure.

Implements an NGINX WordPress server based on [mwaeckerlin/nginx].

Only used as one part in [mwaeckerlin/wordpress], see there for more information.

This is the most lean and secure image for an NGINX WordPress server:
 - extremely small size, minimalistic dependencies
 - no shell, only the server command
 - small attack surface
 - starts as non root user
 - all PHP files are empty, since they are not needed in NGINX


## Port

Exposes nginx on port `8080`.


## Configuration

- `PHP_FPM_HOST`: the host of [mwaeckerlin/wordpress-php-fpm], default: `wordpress-php-fpm`, the service name in the examples. A stack that names the service `php-fpm`, the default up to 1.0.1, sets `PHP_FPM_HOST: php-fpm`.
- `PHP_FPM_PORT`: the port of [mwaeckerlin/wordpress-php-fpm], default `9000`.

The example `docker-compose.yml` publishes port `8123` on every address of the host, IPv4 and IPv6, as long as `BIND_ADDRESS` is unset or empty. `BIND_ADDRESS` limits it to one address of the host: `127.0.0.1` serves the local machine alone, an IPv6 address stands in brackets, such as `[::1]`. `0.0.0.0` publishes on every IPv4 address and on no IPv6 address.

All features are listed in [FEATURES.md](FEATURES.md), all tests in [TESTS.md](TESTS.md); `npm test` runs them. The combination with [mwaeckerlin/wordpress-php-fpm] and a database is tested end to end in [mwaeckerlin/wordpress].


## Persistence and Volume

- Serves `/app`; for WordPress, plugins/themes/uploads live in `/app/wp-content`.
- Shared volume `wp-content` must be mounted in [mwaeckerlin/wordpress-nginx] and [mwaeckerlin/wordpress-php-fpm] so both see the same files.


[mwaeckerlin/nginx]: https://github.com/mwaeckerlin/nginx "NGINX base image"
[mwaeckerlin/wordpress-php-fpm]: https://github.com/mwaeckerlin/wordpress-php-fpm "WordPress PHP-FPM backend"
[mwaeckerlin/wordpress]: https://github.com/mwaeckerlin/wordpress "WordPress monorepo"
