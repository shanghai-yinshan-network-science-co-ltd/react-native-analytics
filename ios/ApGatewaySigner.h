//
//  ApGatewaySigner.h
//
//  API gateway request signature (YS-HMAC-SHA256-V1), the same scheme the
//  apps' JS clients and the Android analytics SDK use.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface ApGatewaySigner : NSObject

/// Headers to add to a signed request: os, timestamp, nonce, x-auth-token,
/// device-id, app-version, content-type, content-encoding, x-product-code, sign.
+ (NSDictionary<NSString *, NSString *> *)signedHeadersForMethod:(NSString *)method
                                                              url:(NSURL *)url
                                                             body:(nullable NSData *)body
                                                      contentType:(NSString *)contentType
                                                           secret:(NSString *)secret
                                                      productCode:(NSString *)productCode
                                                         deviceId:(NSString *)deviceId
                                                       appVersion:(NSString *)appVersion;

/// The string that gets signed. Exposed for tests.
+ (NSString *)canonicalWithMethod:(NSString *)method
                             path:(NSString *)path
                            query:(NSString *)query
                               os:(NSString *)os
                        timestamp:(NSString *)timestamp
                            nonce:(NSString *)nonce
                        authToken:(NSString *)authToken
                    authorization:(NSString *)authorization
                         deviceId:(NSString *)deviceId
                       appVersion:(NSString *)appVersion
                      contentType:(NSString *)contentType
                  contentEncoding:(NSString *)contentEncoding
                             body:(nullable NSData *)body;

/// Lowercase hex HMAC-SHA256 of value, keyed by the UTF-8 bytes of secret.
+ (NSString *)hmacSha256Hex:(NSString *)value secret:(NSString *)secret;

@end

NS_ASSUME_NONNULL_END
