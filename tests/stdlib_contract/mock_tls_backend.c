#include <stdint.h>

typedef struct MockTlsCtx {
    int in_use;
    int min_version;
    int verify_peer;
} MockTlsCtx;

typedef struct MockTlsSsl {
    int in_use;
    int fd;
} MockTlsSsl;

static MockTlsCtx g_ctx_pool[16];
static MockTlsSsl g_ssl_pool[16];
static int g_verify_fail = 0;
static int g_verify_calls = 0;
static int g_min_ver_calls = 0;
static int g_last_min_ver = 0;
static int g_live_ctxs = 0;

void mock_tls_set_verify_fail(int64_t fail_flag) {
    g_verify_fail = (fail_flag != 0) ? 1 : 0;
}

int64_t mock_tls_get_verify_calls(void) { return g_verify_calls; }
int64_t mock_tls_get_min_ver_calls(void) { return g_min_ver_calls; }
int64_t mock_tls_get_last_min_ver(void) { return g_last_min_ver; }
int64_t mock_tls_get_live_ctxs(void) { return g_live_ctxs; }

void *native_tls_ctx_new(void) {
    for (int i = 0; i < 16; i++) {
        if (!g_ctx_pool[i].in_use) {
            g_ctx_pool[i].in_use = 1;
            g_ctx_pool[i].min_version = 0;
            g_ctx_pool[i].verify_peer = 0;
            g_live_ctxs++;
            return &g_ctx_pool[i];
        }
    }
    return (void *)0;
}

void native_tls_ctx_free(void *ctx_ptr) {
    MockTlsCtx *ctx = (MockTlsCtx *)ctx_ptr;
    if (ctx != (MockTlsCtx *)0 && ctx->in_use) {
        ctx->in_use = 0;
        g_live_ctxs--;
    }
}

int64_t native_tls_ctx_set_min_version(void *ctx_ptr, int64_t ver) {
    MockTlsCtx *ctx = (MockTlsCtx *)ctx_ptr;
    if (ctx == (MockTlsCtx *)0 || ver < 0x0303) {
        return -1;
    }
    g_min_ver_calls++;
    g_last_min_ver = (int)ver;
    ctx->min_version = (int)ver;
    return 0;
}

int64_t native_tls_ctx_set_verify(void *ctx_ptr, int64_t verify) {
    MockTlsCtx *ctx = (MockTlsCtx *)ctx_ptr;
    if (ctx == (MockTlsCtx *)0 || g_verify_fail) {
        return -1;
    }
    g_verify_calls++;
    ctx->verify_peer = (verify != 0) ? 1 : 0;
    return 0;
}

int64_t native_tls_ctx_load_ca(void *ctx_ptr, const void *path, int64_t path_len) {
    return (ctx_ptr != (void *)0 && path != (const void *)0 && path_len > 0) ? 0 : -1;
}

int64_t native_tls_ctx_load_cert(void *ctx_ptr, const void *path, int64_t path_len) {
    return (ctx_ptr != (void *)0 && path != (const void *)0 && path_len > 0) ? 0 : -1;
}

int64_t native_tls_ctx_load_key(void *ctx_ptr, const void *path, int64_t path_len) {
    return (ctx_ptr != (void *)0 && path != (const void *)0 && path_len > 0) ? 0 : -1;
}

static int host_eq(const char *host, int64_t len, const char *lit) {
    int64_t i = 0;
    while (lit[i] != '\0') {
        if (i >= len || host[i] != lit[i]) {
            return 0;
        }
        i++;
    }
    return i == len;
}

void *native_tls_connect(void *ctx_ptr, int64_t fd, const void *host_ptr, int64_t host_len) {
    MockTlsCtx *ctx = (MockTlsCtx *)ctx_ptr;
    const char *host = (const char *)host_ptr;
    if (ctx == (MockTlsCtx *)0 || !ctx->verify_peer || ctx->min_version < 0x0303 || host == (const char *)0 || host_len <= 0) {
        return (void *)0;
    }
    if (host_eq(host, host_len, "bad-chain.test")) {
        return (void *)0;
    }
    if (host_eq(host, host_len, "wrong-host.test")) {
        return (void *)0;
    }
    if (host_eq(host, host_len, "expired-cert.test")) {
        return (void *)0;
    }
    for (int i = 0; i < 16; i++) {
        if (!g_ssl_pool[i].in_use) {
            g_ssl_pool[i].in_use = 1;
            g_ssl_pool[i].fd = (int)fd;
            return &g_ssl_pool[i];
        }
    }
    return (void *)0;
}

void *native_tls_accept(void *ctx_ptr, int64_t fd) {
    if (ctx_ptr == (void *)0) return (void *)0;
    for (int i = 0; i < 16; i++) {
        if (!g_ssl_pool[i].in_use) {
            g_ssl_pool[i].in_use = 1;
            g_ssl_pool[i].fd = (int)fd;
            return &g_ssl_pool[i];
        }
    }
    return (void *)0;
}

int64_t native_tls_read(void *ssl_ptr, void *buf, int64_t len) {
    (void)buf; (void)len;
    return (ssl_ptr != (void *)0) ? 0 : -1;
}

int64_t native_tls_write(void *ssl_ptr, const void *buf, int64_t len) {
    (void)buf;
    return (ssl_ptr != (void *)0) ? len : -1;
}

int64_t native_tls_shutdown(void *ssl_ptr) {
    return (ssl_ptr != (void *)0) ? 0 : -1;
}

void native_tls_free(void *ssl_ptr) {
    MockTlsSsl *ssl = (MockTlsSsl *)ssl_ptr;
    if (ssl != (MockTlsSsl *)0) {
        ssl->in_use = 0;
    }
}

int64_t native_tls_peer_cert_subject(void *ssl_ptr, void *buf, int64_t len) {
    (void)ssl_ptr; (void)buf; (void)len;
    return 0;
}
