//
//  ApAnalytics.h
//  adapundi
//
//  Created by liang zeng on 2022/3/22.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface ApAnalytics : NSObject

//埋点配置初始化
+ (void)configServer:(NSString *)serverUrl apiKey:(NSString *)apiKey;

//网关签名配置：上报经过 API 网关时调用；secret 为空则不签名
+ (void)configGatewaySignSecret:(nullable NSString *)secret productCode:(nullable NSString *)productCode;

@end

NS_ASSUME_NONNULL_END
