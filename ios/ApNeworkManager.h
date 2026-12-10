//
//  ApAnalyticsManager.h
//  adapundi
//
//  Created by liang zeng on 2022/3/10.
//

#import <Foundation/Foundation.h>
#import "ApAnalytics.h"
#import "ApAnalyticsUtil.h"

NS_ASSUME_NONNULL_BEGIN

@interface ApNeworkManager : NSObject

@property (atomic, copy, nullable) ApAnalyticsWAFSigner wafSigner;
@property (atomic, copy, nullable) ApAnalyticsWAFHeadersSigner wafHeadersSigner;

+ (instancetype)sharedInstance;

//未配置上传地址 则不记录日志
- (BOOL)checkUploadEnable;

//配置服务器地址和Apikey
- (void)configServer:(NSString *)server apiKey:(NSString *)key;

//配置网关签名（YS-HMAC-SHA256-V1）；secret 为空则不签名
- (void)configGatewaySignSecret:(nullable NSString *)secret productCode:(nullable NSString *)productCode;

//上传日志
- (void)sendLog:(NSDictionary *)dicData completionHandler:(void (^)(BOOL success))block;

// 关键节点单独上报（不压缩、不批量）
- (void)sendEventTrigger:(NSDictionary *)dicData completionHandler:(nullable void (^)(BOOL success))block;

@end

NS_ASSUME_NONNULL_END
