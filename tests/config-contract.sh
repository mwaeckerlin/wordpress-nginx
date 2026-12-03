#!/usr/bin/env bash
# Config contract: the image forwards PHP to the php-fpm service of its
# examples, and holds every PHP file of WordPress empty: nginx needs to know
# that a PHP file exists, never its content.
#
# The image has no shell, so its files are read from outside: `docker export`
# of a created container lists every file with its size.
#
# Usage: tests/config-contract.sh IMAGE

set -uo pipefail

IMAGE="${1:?usage: tests/config-contract.sh IMAGE}"

PASS=0
FAIL=0
declare -a FAILED_NAMES

_pass() { PASS=$((PASS + 1)); echo "  PASS  $1"; }
_fail() { FAIL=$((FAIL + 1)); FAILED_NAMES+=("$1"); echo "  FAIL  $1: $2"; }

echo "==> Config contract: ${IMAGE}"

if ! docker image inspect "${IMAGE}" > /dev/null 2>&1; then
    _fail "${IMAGE}_image_exists" "image not built — run 'npm run build' first"
else
    if docker image inspect --format '{{json .Config.Env}}' "${IMAGE}" | grep -q '"PHP_FPM_HOST=wordpress-php-fpm"'; then
        _pass "php_fpm_host_default"
    else
        _fail "php_fpm_host_default" "$(docker image inspect --format '{{json .Config.Env}}' "${IMAGE}")"
    fi

    # the labels of the container this contract creates: the run of the machine queue and the checkout
    OWNER="${E2E_OWNER:-$(printf '%s' "$(dirname "$(dirname "$(realpath "$0")")")" | sha256sum | cut -c1-8)}"
    EXPORT=""
    LISTING=""
    CONTAINER=$(docker create --pull=never --label "claude.machine-run=${PACTA_LOCK_HOLDER_MACHINE:-}" --label "wordpress-nginx.e2e-owner=${OWNER}" "${IMAGE}" | tail -n 1)
    if [[ ! "${CONTAINER}" =~ ^[0-9a-f]{64}$ ]]; then
        _fail "${IMAGE}_container_created" "docker create gave no container id"
    else
        # the container this contract created is removed by its id on every way out
        remove_container() {
            [[ -n "${CONTAINER:-}" ]] || return 0
            docker rm "${CONTAINER}" > /dev/null || return 1
            CONTAINER=""
        }
        trap 'remove_container' EXIT
        trap 'exit 130' INT
        trap 'exit 143' TERM
        EXPORT=$(docker export "${CONTAINER}" | tar -tf - etc/nginx.template/conf.d)
        LISTING=$(docker export "${CONTAINER}" | tar -tvf - app)
        if ! remove_container; then
            _fail "${IMAGE}_container_removed" "container ${CONTAINER} could not be removed"
        fi
    fi
    # the redirect to the end-session endpoint of an identity provider carries an ID token in its Location header
    if grep -qx 'etc/nginx.template/conf.d/fastcgi-buffers.conf' <<< "${EXPORT}"; then
        _pass "fastcgi_buffers_present"
    else
        _fail "fastcgi_buffers_present" "etc/nginx.template/conf.d/fastcgi-buffers.conf is missing"
    fi
    # tar -tv: permissions, owner, size, date, time, path
    PHP_FILES=$(awk '$6 ~ /\.php$/ { print $6 }' <<< "${LISTING}")
    if grep -qx 'app/wp-login.php' <<< "${PHP_FILES}" && grep -qx 'app/wp-content/index.php' <<< "${PHP_FILES}"; then
        _pass "php_files_present"
    else
        _fail "php_files_present" "app/wp-login.php or app/wp-content/index.php missing"
    fi
    FILLED=$(awk '$6 ~ /\.php$/ && $3 != 0 { print $6 }' <<< "${LISTING}")
    if [[ -z "${LISTING}" ]]; then
        _fail "php_files_empty" "the listing of app/ is empty, so no PHP file was measured"
    elif [[ -z "${FILLED}" ]]; then
        _pass "php_files_empty"
    else
        _fail "php_files_empty" "PHP files with content: $(echo ${FILLED} | head -c 500)"
    fi
fi

echo ""
echo "==> Config contract results: ${PASS} passed, ${FAIL} failed"
if [[ ${FAIL} -gt 0 ]]; then
    echo "==> Failed contracts: ${FAILED_NAMES[*]}"
    exit 1
fi
