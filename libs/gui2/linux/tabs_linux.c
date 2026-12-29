// Open Browser Tabs are a macOS-only seam: a Linux desktop has no scriptable, cross-browser tab
// tree, so every op honestly reports that nothing is available and the app shows its unsupported
// state instead of inventing rows.
#include <stdint.h>
#include "gui2_linux.h"

uint64_t switchblade_mac_tabs_request(uint64_t host) {
    (void)host;
    return 0;
}

uint64_t switchblade_mac_tabs_read(uint64_t host, uint8_t *buf, uint64_t cap) {
    (void)host;
    (void)buf;
    (void)cap;
    return 0;
}

uint64_t switchblade_mac_tab_focus(uint64_t host, const uint8_t *bundle, uint64_t bundle_len,
                             uint64_t win_idx, uint64_t tab_idx) {
    (void)host;
    (void)bundle;
    (void)bundle_len;
    (void)win_idx;
    (void)tab_idx;
    return 0;
}

uint64_t switchblade_mac_tab_close(uint64_t host, const uint8_t *bundle, uint64_t bundle_len,
                             uint64_t win_idx, uint64_t tab_idx) {
    (void)host;
    (void)bundle;
    (void)bundle_len;
    (void)win_idx;
    (void)tab_idx;
    return 0;
}

// No secret store yet: callers keep the private file.
int64_t switchblade_mac_secret_read(const uint8_t *key, uint64_t key_len, uint8_t *buf, uint64_t cap) {
    (void)key; (void)key_len; (void)buf; (void)cap; return -3;
}
int64_t switchblade_mac_secret_write(const uint8_t *key, uint64_t key_len, const uint8_t *data, uint64_t data_len) {
    (void)key; (void)key_len; (void)data; (void)data_len; return -3;
}
int64_t switchblade_mac_secret_delete(const uint8_t *key, uint64_t key_len) { (void)key; (void)key_len; return -3; }
