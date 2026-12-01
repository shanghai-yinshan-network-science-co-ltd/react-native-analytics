//
//  ApGatewaySigner.m
//

#import "ApGatewaySigner.h"
#import <CommonCrypto/CommonDigest.h>
#import <CommonCrypto/CommonHMAC.h>
#import <Security/Security.h>

static NSString *const kCanonicalVersion = @"YS-HMAC-SHA256-V1";
static NSString *const kSignedOS = @"ios";
static NSString *const kEmptyBodySha256 =
    @"e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855";

@implementation ApGatewaySigner

+ (NSDictionary<NSString *, NSString *> *)signedHeadersForMethod:(NSString *)method
                                                              url:(NSURL *)url
                                                             body:(NSData *)body
                                                      contentType:(NSString *)contentType
                                                           secret:(NSString *)secret
                                                      productCode:(NSString *)productCode
                                                         deviceId:(NSString *)deviceId
                                                       appVersion:(NSString *)appVersion {
  NSURLComponents *components = [NSURLComponents componentsWithURL:url resolvingAgainstBaseURL:NO];
  NSString *timestamp =
      [NSString stringWithFormat:@"%lld", (long long)([[NSDate date] timeIntervalSince1970] * 1000)];
  NSString *nonce = [self randomNonce];
  NSString *safeContentType = contentType ?: @"";
  NSString *safeDeviceId = deviceId ?: @"";
  NSString *safeAppVersion = appVersion ?: @"";

  NSString *canonical = [self canonicalWithMethod:method.uppercaseString
                                             path:components.percentEncodedPath ?: @""
                                            query:components.percentEncodedQuery ?: @""
                                               os:kSignedOS
                                        timestamp:timestamp
                                            nonce:nonce
                                        authToken:@""
                                    authorization:@""
                                         deviceId:safeDeviceId
                                       appVersion:safeAppVersion
                                      contentType:safeContentType
                                  contentEncoding:@""
                                             body:body];

  return @{
    @"os" : kSignedOS,
    @"timestamp" : timestamp,
    @"nonce" : nonce,
    @"x-auth-token" : @"",
    @"device-id" : safeDeviceId,
    @"app-version" : safeAppVersion,
    @"content-type" : safeContentType,
    @"content-encoding" : @"",
    @"x-product-code" : productCode ?: @"",
    @"sign" : [self hmacSha256Hex:canonical secret:secret],
  };
}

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
                             body:(NSData *)body {
  NSArray<NSString *> *lines = @[
    kCanonicalVersion,
    [self base64Url:method],
    [self base64Url:path],
    [self base64Url:query],
    [self base64Url:os],
    [self base64Url:timestamp],
    [self base64Url:nonce],
    [self base64Url:authToken],
    [self base64Url:authorization],
    [self base64Url:deviceId],
    [self base64Url:appVersion],
    [self base64Url:contentType],
    [self base64Url:contentEncoding],
    [self sha256Hex:body],
  ];
  return [lines componentsJoinedByString:@"\n"];
}

+ (NSString *)hmacSha256Hex:(NSString *)value secret:(NSString *)secret {
  NSData *key = [secret dataUsingEncoding:NSUTF8StringEncoding];
  NSData *data = [value dataUsingEncoding:NSUTF8StringEncoding];
  unsigned char digest[CC_SHA256_DIGEST_LENGTH];
  CCHmac(kCCHmacAlgSHA256, key.bytes, key.length, data.bytes, data.length, digest);
  return [self hexFromBytes:digest length:CC_SHA256_DIGEST_LENGTH];
}

#pragma mark - helpers

+ (NSString *)base64Url:(NSString *)value {
  NSData *data = [(value ?: @"") dataUsingEncoding:NSUTF8StringEncoding];
  NSString *base64 = [data base64EncodedStringWithOptions:0];
  base64 = [base64 stringByReplacingOccurrencesOfString:@"+" withString:@"-"];
  base64 = [base64 stringByReplacingOccurrencesOfString:@"/" withString:@"_"];
  return [base64 stringByReplacingOccurrencesOfString:@"=" withString:@""];
}

+ (NSString *)sha256Hex:(NSData *)body {
  if (body.length == 0) {
    return kEmptyBodySha256;
  }
  unsigned char digest[CC_SHA256_DIGEST_LENGTH];
  CC_SHA256(body.bytes, (CC_LONG)body.length, digest);
  return [self hexFromBytes:digest length:CC_SHA256_DIGEST_LENGTH];
}

+ (NSString *)randomNonce {
  uint8_t bytes[16];
  if (SecRandomCopyBytes(kSecRandomDefault, sizeof(bytes), bytes) != errSecSuccess) {
    arc4random_buf(bytes, sizeof(bytes));
  }
  return [self hexFromBytes:bytes length:sizeof(bytes)];
}

+ (NSString *)hexFromBytes:(const unsigned char *)bytes length:(NSUInteger)length {
  NSMutableString *hex = [NSMutableString stringWithCapacity:length * 2];
  for (NSUInteger i = 0; i < length; i++) {
    [hex appendFormat:@"%02x", bytes[i]];
  }
  return hex;
}

@end
