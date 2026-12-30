//
//  ApAnalytics.h
//  adapundi
//
//  Created by liang zeng on 2022/3/22.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^ApAnalyticsWAFSigningCompletion)(NSString * _Nullable token, NSError * _Nullable error);
typedef void (^ApAnalyticsWAFSigner)(NSData *body, ApAnalyticsWAFSigningCompletion completion);

typedef void (^ApAnalyticsWAFHeadersSigningCompletion)(
    NSDictionary<NSString *, NSString *> * _Nullable headers, NSError * _Nullable error);
typedef void (^ApAnalyticsWAFHeadersSigner)(NSData *body, ApAnalyticsWAFHeadersSigningCompletion completion);

@interface ApAnalytics : NSObject

//埋点配置初始化
+ (void)configServer:(NSString *)serverUrl apiKey:(NSString *)apiKey;

// Register before configServer:. The signer must complete each request exactly once.
+ (void)configWAFSigner:(nullable ApAnalyticsWAFSigner)signer;

// Custom signing returns wtoken and ali_sign_whash for the exact request body.
// Register before configServer:. Setting either signer replaces the other.
+ (void)configWAFHeadersSigner:(nullable ApAnalyticsWAFHeadersSigner)signer;

@end

NS_ASSUME_NONNULL_END
