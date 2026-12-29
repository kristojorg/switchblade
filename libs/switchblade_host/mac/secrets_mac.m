// Plugin secrets in the login Keychain: one generic password per secret store.
// The item trusts the app that made it, by its signing identity, so updates read it without asking.
#if !__has_feature(objc_arc)
#error "libs/switchblade_host/mac requires -fobjc-arc"
#endif
#import <Foundation/Foundation.h>
#import <Security/Security.h>
#include <string.h>
#include "switchblade_internal.h"
#include "switchblade_mac_util.h"

static NSMutableDictionary *secret_query(const uint8_t *key, uint64_t key_len) {
    NSString *path = g2_ns_from_utf8(key, key_len);
    if (path.length == 0) return nil;
    // Absolute, so two homes given as the same relative path stay apart, as their files do
    NSString *account = [NSURL fileURLWithPath:path isDirectory:NO].path;
    return [@{
        (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService: @"Switchblade plugin secrets",
        (__bridge id)kSecAttrAccount: account,
    } mutableCopy];
}

int64_t switchblade_mac_secret_read(const uint8_t *key, uint64_t key_len, uint8_t *buf, uint64_t cap) {
    @autoreleasepool {
        NSMutableDictionary *query = secret_query(key, key_len);
        if (!query) return -SWITCHBLADE_SECRET_FAILED;
        query[(__bridge id)kSecReturnData] = @YES;
        CFTypeRef found = NULL;
        OSStatus status = SecItemCopyMatching((__bridge CFDictionaryRef)query, &found);
        if (status == errSecItemNotFound) return -SWITCHBLADE_SECRET_MISSING;
        if (status != errSecSuccess || !found) return -SWITCHBLADE_SECRET_FAILED;
        NSData *data = CFBridgingRelease(found);
        if (buf && data.length <= cap) memcpy(buf, data.bytes, data.length);
        return (int64_t)data.length;
    }
}

int64_t switchblade_mac_secret_write(const uint8_t *key, uint64_t key_len, const uint8_t *data, uint64_t data_len) {
    @autoreleasepool {
        NSMutableDictionary *query = secret_query(key, key_len);
        if (!query || (!data && data_len > 0)) return -SWITCHBLADE_SECRET_FAILED;
        NSDictionary *value = @{ (__bridge id)kSecValueData: [NSData dataWithBytes:data length:(NSUInteger)data_len] };
        OSStatus status = SecItemUpdate((__bridge CFDictionaryRef)query, (__bridge CFDictionaryRef)value);
        if (status == errSecItemNotFound) {
            [query addEntriesFromDictionary:value];
            status = SecItemAdd((__bridge CFDictionaryRef)query, NULL);
        }
        return status == errSecSuccess ? 0 : -SWITCHBLADE_SECRET_FAILED;
    }
}

int64_t switchblade_mac_secret_delete(const uint8_t *key, uint64_t key_len) {
    @autoreleasepool {
        NSMutableDictionary *query = secret_query(key, key_len);
        if (!query) return -SWITCHBLADE_SECRET_FAILED;
        OSStatus status = SecItemDelete((__bridge CFDictionaryRef)query);
        return status == errSecSuccess || status == errSecItemNotFound ? 0 : -SWITCHBLADE_SECRET_FAILED;
    }
}
