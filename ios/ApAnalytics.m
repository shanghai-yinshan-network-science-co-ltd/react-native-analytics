//
//  ApAnalytics.m
//  adapundi
//
//  Created by liang zeng on 2022/3/22.
//

#import "ApAnalytics.h"
#import "ApNeworkManager.h"
#import "ApLogManager.h"

@implementation ApAnalytics

+ (void)configServer:(NSString *)serverUrl apiKey:(NSString *)apiKey{
  [[ApNeworkManager sharedInstance] configServer:serverUrl apiKey:apiKey];
  [ApLogManager sharedInstance];
}

+ (void)configGatewaySignSecret:(NSString *)secret productCode:(NSString *)productCode{
  [[ApNeworkManager sharedInstance] configGatewaySignSecret:secret productCode:productCode];
}

+ (void)configWAFSigner:(ApAnalyticsWAFSigner)signer{
  [ApNeworkManager sharedInstance].wafHeadersSigner = nil;
  [ApNeworkManager sharedInstance].wafSigner = signer;
}

+ (void)configWAFHeadersSigner:(ApAnalyticsWAFHeadersSigner)signer{
  [ApNeworkManager sharedInstance].wafSigner = nil;
  [ApNeworkManager sharedInstance].wafHeadersSigner = signer;
}

@end
