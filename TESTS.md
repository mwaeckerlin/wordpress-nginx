# Tests

Register of all tests, grouped by kind and sorted by the [FEATURES.md](FEATURES.md) number each test covers. `npm test` runs everything; the guard `tests/docs-contract.sh` fails when a feature has no test entry here or when any test carries a skip marker.

## Image contract

- **F1** `tests/config-contract.sh` › php_files_present, php_files_empty — `docker export` of the image lists `app/wp-login.php` and `app/wp-content/index.php`, and no PHP file below `/app` has content.
- **F2** `tests/config-contract.sh` › php_fpm_host_default — the image sets `PHP_FPM_HOST=wordpress-php-fpm`.
- **F5** `tests/config-contract.sh` › fastcgi_buffers_present — the image carries the configuration with the larger FastCGI buffers.
- **F5** `tests/e2e-oidc/test_oidc.py` › test_second_login_reuses_the_user, test_logout_ends_the_session_at_authentik of `mwaeckerlin/wordpress` — the WordPress logout answers the redirect to Authentik's end-session address through this image.
- **F3** `tests/image-contract.sh` › no sh, no bash, no busybox, no perl — the shipped image is headless.

## End-to-end

- **F1, F2** `tests/e2e/test_wordpress.py` of `mwaeckerlin/wordpress` — this image in front of mwaeckerlin/wordpress-php-fpm and a database: the static stylesheet comes from nginx, the login form from php-fpm, WordPress installs and the administrator logs in.

## Tooling

`tests/image-check.sh` builds the image under a tag of its own for this checkout (`tests/docker-compose.yml`), runs the image contract and the config contract against it under the lock of the checkout and removes the tag; the containers of the contracts carry the owner label of the checkout, and an absent interpreter counts only with status 127. `tests/stack-ownership.sh` (`npm run test:ownership`) checks this against a fake `docker`, including the failed build, the failed removal of the tag and the held lock, and `tests/unprivileged-contract.sh` (`npm run test:unprivileged`) checks that every helper runs unprivileged.

## Workflow contract

- **F4** `tests/workflow-contract.sh` of `mwaeckerlin/scratch` — the reusable workflow selects exactly the images a repository publishes; this repository calls it from `.github/workflows/docker.yml`.
