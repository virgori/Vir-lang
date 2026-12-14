# Configuring Viron web services

The CLI implements OAuth device authorization and external-browser authorization
with a loopback callback and PKCE S256. The service URLs and public client ID
are supplied at deployment time. No registry account, production URL, or client
secret is built into the executable.

## Quick start

```sh
export VIR_HOME="$HOME/.vir"
./bin/viron config init
# Edit "$VIR_HOME/web.conf", then:
./bin/viron config check
./bin/viron login --device
# Alternatively:
./bin/viron login --browser
./bin/viron auth status
./bin/viron search json
./bin/viron registry info vir.json
./bin/viron publish --archive ./release/package.tar.zst --dry-run
./bin/viron publish --archive ./release/package.tar.zst
./bin/viron logout
```

`config init` creates a blank template and never overwrites an existing file.
`config check` validates settings locally. It does not establish that a server
is reachable or that its OAuth client registration is correct.

The web commands use `VIR_HOME`, defaulting to `$HOME/.vir`. Legacy local Viron
commands still have their existing home-selection behavior; set `VIR_HOME`
explicitly to keep both using the same directory. The home and `auth/`
directories must be owned by the current user, mode 0700, and not symlinks.

## Configuration file

`$VIR_HOME/web.conf` contains unquoted `key=value` lines. Leading/trailing spaces
are trimmed. Blank lines and lines starting with `#` are ignored. No shell
expansion, inline comments, TOML sections, or quoted-string escapes occur.
Unknown keys and invalid positive integers fail closed. Repeated keys use the
last value. A complete deployment sets:

```text
registryUrl=https://registry.example.org
searchUrl=https://registry.example.org/api/search
publishUrl=https://registry.example.org/api/publish
clientId=viron-public-client
deviceUrl=https://identity.example.org/oauth/device_authorization
authorizeUrl=https://identity.example.org/oauth/authorize
tokenUrl=https://identity.example.org/oauth/token
scope=packages:read packages:write
allowLoopbackHttp=false
requestTimeoutSeconds=30
loginTimeoutSeconds=300
maxResponseBytes=1048576
maxCallbackBytes=16384
```

These example hostnames and routes are placeholders. Supply the actual URLs
from your registry and identity provider. Either login flow can be configured
alone. Both share the token endpoint and public client ID.

Each setting has an environment override, respectively:

```text
VIRON_REGISTRY_URL
VIRON_SEARCH_URL
VIRON_PUBLISH_URL
VIRON_CLIENT_ID
VIRON_DEVICE_URL
VIRON_AUTHORIZE_URL
VIRON_TOKEN_URL
VIRON_SCOPE
VIRON_ALLOW_LOOPBACK_HTTP
VIRON_REQUEST_TIMEOUT_SECONDS
VIRON_LOGIN_TIMEOUT_SECONDS
VIRON_MAX_RESPONSE_BYTES
VIRON_MAX_CALLBACK_BYTES
```

HTTPS certificate verification is provided by curl's normal trust store and
environment, including its proxy/CA settings. User curl configuration files
are disabled. Redirects are not followed. URLs containing userinfo, fragments,
controls, spaces, or ambiguous backslashes are rejected. HTTP is accepted only
when `allowLoopbackHttp=true` and the URL uses literal `127.0.0.1` or `[::1]`;
this switch is for development servers. The browser's localhost callback is a
separate local listener and does not require that switch.

## Identity-provider registration

Register a **public native client**, with no embedded client secret. Enable:

- Device Authorization Grant: RFC 8628. The device endpoint accepts form fields
  `client_id`, `scope`; the token endpoint accepts the standard device grant.
  `authorization_pending`, `slow_down` (+5 seconds), denial, expiry and the
  provider's polling interval are handled. The CLI prints the verification URL
  and user code and waits within the configured login deadline.
- Authorization Code Grant with PKCE S256: RFC 7636 / RFC 8252. Allow the
  loopback redirect `http://127.0.0.1:<ephemeral-port>/callback`, including the
  provider's native-client support for varying the port. The CLI binds its
  listener before opening the system browser. State and verifier use 256 bits
  of OS randomness. Callback state, path, duplicate parameters and denial are
  checked before exchanging the code. `--no-browser` prints the same URL and
  waits for the callback without launching a browser.
- Refresh Token Grant, if persistent login is desired. Expiring tokens are
  refreshed before authenticated publication; rotated refresh tokens replace
  the previous token atomically. A rejected refresh never proceeds to publish.

Token responses must be JSON objects with a nonempty `access_token` and Bearer
`token_type`. `expires_in`, when supplied, must be a positive JSON integer;
`refresh_token` is optional. Without an expiry, the CLI relies on server-side
validation. It does not retry a failed publication automatically.

## Registry adapter contract

The repository's registry protocol paper remains DRAFT. Its metadata route is
implemented as `GET <registryUrl>/v1/packages/<percent-encoded-package>`.
Search and publish routes were unspecified, so their complete URLs are
explicit configuration:

- Search: `GET <searchUrl>?q=<percent-encoded-query>` (or `&q=` if the configured
  URL already has a query). A 200 JSON object is printed as returned.
- Metadata: a 200 JSON object is printed as returned.
- Publish: `POST <publishUrl>`, `Authorization: Bearer <access-token>`,
  `Content-Type: application/octet-stream`, and the exact archive bytes in
  the request body. A 2xx response means the server accepted the upload.

The server must implement this adapter contract, perform authorization, inspect
the archive, compute/verify its digest, and enforce package/version policies.
This change does not implement a registry server, remote dependency resolution,
archive installation, or a download trust chain.

`publish` requires a prepared archive. The CLI checks that it exists and starts
with standard Zstandard frame magic. `--dry-run` performs those checks and URL
validation without network I/O; it explicitly does **not** validate archive
contents, manifest, checksum, or server permissions. The existing `package`
builder has separately tracked limitations (VIRON-ISS-0005). Do not treat its
historical success messages as a publish verification gate.

## Credentials and runtime

Saved credentials live in `$VIR_HOME/auth/credentials.json`, mode 0600. They are
bound to the registry and publish URLs, OAuth endpoints, client ID, and scope. Changing those
settings requires a new login. Credentials are stored in plaintext readable by
the owning user; this is a permission-protected file store, not an OS keychain.
Logout deletes the local file; use the identity provider's web UI to revoke
remote sessions. `auth status` is a local check and never asserts online validity.

For CI, set `VIRON_TOKEN` in the process environment. It overrides the saved
token and is never persisted. Do not place tokens in command arguments.
Requests pass secrets through private files in a mode-0700 workspace and remove
that workspace on normal success/error exits. Curl argv and diagnostics contain
no bearer, refresh token, device code, or PKCE verifier. Interrupted/killed
processes can leave permission-protected workspaces; their names start with
`auth/request-` and may be removed after the corresponding process stops.

Production requires a POSIX host, `curl` on PATH, and `openssl` on PATH for
browser PKCE S256. There is no Node or Python runtime dependency. Native runtime
verification currently covers macOS arm64; Linux execution, Windows and other
targets have not been certified by this work. JSON nesting has an explicit
safety policy of 128 levels; response/callback size and timeout policies are
configurable rather than silent truncation limits. JSON processing also uses
the configured request timeout; numeric policy values must fit a positive
signed 32-bit integer. The JSON size budget applies to saved credentials too.

Run the registered black-box tests with:

```sh
./run_tests.sh viron-web
```

They compile native Viron at `-O0` and `-O3` and exercise real HTTP, OAuth,
callback and upload behavior against local test servers. Node 18+ is test-only.
This suite is also registered under group 3. Production-provider behavior and
automatic system-browser launch require deployment-specific verification.
