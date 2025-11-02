// ignore: file_names
class Api {
  static const String baseURL = "https://api.huishangmai.cn/";

  ///get 获取登录信息
  static const String authUserInfo = "auth/user/info";

  /// put 更改手机号
  static const String authUserPhone = "auth/user/phone";

  /// post 注销
  static const String authUserLogout = "auth/user/logout";

  ///post 腾讯IM获取UserSig
  static const String timUserSig = "api/tim/userSig";

  ///post 发送短信验证码 '{"tel":"18379836417","channel": "login"}'
  ///##发送短信(login登录验证码|notice通知)
  static const String smsSend = "api/sms/send";

  ///post 短信验证码登录 '{"tel":"18379836417","code": "311898"}'
  static const String smsLogin = "api/sms/login";

  ///get 微信登录通过code获取openid ?code=
  static const String wechatLogin = "api/wechat/login";

  ///post 手机号绑定微信登录(email非必传) {"phone":"18379836417","openid": "openid","nickName":"微信昵称","avatar":"https://img.huishangmai.cn/image/rc-upload-1679309813625-2","email":"2210639072@qq.com"}'
  static const String wechatBind = "api/wechat/bind";

  ///get 七牛获取上传图片的token(前端用token直传,cacheTTL = 10 * 60 * 60 * 1000;10个小时过期,前端缓存下)
  static const String qiniuToken = "api/upload/token/qiniu";

  ///get 首页轮播
  static const String bannerLunbo = "api/banner/lunbo";

  ///get 名片背景模板
  static const String bannerMuban = "api/business/card/muban";

  ///get 所有行业
  static const String businessList = "api/business/list";

  ///post 创建名片(省市区非必传，其他必传) '{"muban":"image/rc-upload-1679481956361-15","color": "#FF0000","avatar":"image/rc-upload-1679309813625-2","username":"李利明","zhiwei":"职位","companyName":"公司名","hangyeCode":"01","hangye":"水产行业","province":"江西省","city":"上饶市","area":"婺源县","address":"详细地址"}'
  static const String businessCardCreate = "api/business/card/create";

  ///get 我的名片详情
  static const String businessCardDetail = "api/business/card/detail";

  ///get ##名片详情(平台默认)
  static const String businessCardPlatform = "api/business/card/platform";

  ///get 他人名片
  ///GET '?cardId=1416301f-2e64-4259-8585-a8ec8d778f60'
  static const String viewCard = "api/view/card";

  ///put 名片修改(省市区非必传，其他必传)  '{"muban":"image/rc-upload-1679481956361-15","color": "#FF0000","avatar":"image/rc-upload-1679309813625-2","username":"李利明","zhiwei":"职位1","companyName":"公司名","hangyeCode":"01","hangye":"水产行业","province":"江西省","city":"上饶市","area":"婺源县","address":"详细地址"}'
  static const String businessCardUpdate = "api/business/card/update";

  ///post ##点赞名片
  ///{"cardId":"1416301f-2e64-4259-8585-a8ec8d778f60"}'
  static const String cardLike = "api/card/like";

  ///post 取消点赞名片
  ///{"cardId":"1416301f-2e64-4259-8585-a8ec8d778f60"}'
  static const String cardUnlike = "api/card/unlike";

  ///post 收藏用户名片
  ///{"cardId":"1416301f-2e64-4259-8585-a8ec8d778f60"}'
  static const String userCollect = "api/user/collect";

  ///post 取消收藏用户名片
  ///{"cardId":"1416301f-2e64-4259-8585-a8ec8d778f60"}'
  static const String userUncollect = "api/user/uncollect";

  ///post 名片商品创建(originalPrice:整数分|retailPrice:整数分)
  ///{"category":"全品类", "name": "商品名称","image":"image/rc-upload-1679481956361-15","style":"规格1","originalPrice":2000,"retailPrice":1000}'
  static const String cardProductCreate = "api/card/product/create";

  ///put 名片商品更新originalPrice:整数分|retailPrice:整数分)
  ///{"category":"全品类", "name": "商品名称","image":"image/rc-upload-1679481956361-15","style":"规格1","originalPrice":2000,"retailPrice":1000}'
  static const String cardProductUpdate = "api/card/product/update";

  ///get 名片商品详情
  ///rd/product/info/6ff5c20c-0283-4713-b3e1-a5bbed05fc95'
  static const String cardProductInfo = "api/card/product/info";

  ///get 名片商品列表
  ///cardId=e8ca5108-6887-40fb-8522-50dd9cf30cb4&current=1&pageSize=20&search=搜索'
  static const String cardProductList = "api/card/product/list";

  ///delete 名片商品删除
  /// DELETE 'https://api.huishangmai.cn/api/card/product/delete/6ff5c20c-0283-4713-b3e1-a5bbed05fc95'
  static const String cardProductDelete = "api/card/product/delete";

  ///get 社群背景模板
  static const String businessOrgMuban = "api/business/org/muban";

  ///get 社群群体列表
  static const String businessOrgType = "api/business/org/type";

  ///get 社群浏览记录
  ///myview?current=1&pageSize=20&userId=d06d9120-0b9e-40f7-9923-922927bfb8e7'
  static const String businessOrgMyview = "api/business/org/myview";

  ///post 创建社群(省市区非必传，其他必传,orgType:0商会,1协会,feeType:0免费,1入会费,orgKind:0民办,1官方)
  ///'{"muban":"image/rc-upload-1679481956361-15","color": "#FF0000","orgType": 1,"province":"江西省", "city":"上饶市", "area":"婺源县", "address":"详细地址", "logo":"image/rc-upload-1679309813625-2","orgName":"中国水产流通与加工协会","keyword":"口号", "tel":"18379836417","wechat":"微信号","feeType": 1, "orgKind":1, "companyLicense":"image/rc-upload-1679309813625-2","companySignature":"image/rc-upload-1679309813625-2"}'
  static const String businessOrgCreate = "api/business/org/create";

  ///put 更新社群信息(传入社群id)
  ///'{"id":"7e461334-41b0-4996-b654-5b4f4c2a8676", "muban":"image/rc-upload-1679481956361-15","color": "#FF0000","orgType": 1,"province":"江西省", "city":"上饶市", "area":"婺源县", "address":"详细地址", "logo":"image/rc-upload-1679309813625-2","orgName":"中国水产流通与加工协会","keyword":"口号1", "tel":"18379836417","wechat":"微信号","feeType": 1, "orgKind":1, "companyLicense":"image/rc-upload-1679309813625-2","companySignature":"image/rc-upload-1679309813625-2"}'
  static const String businessOrgUpdate = "api/business/org/update";

  ///get 社群详情
  static const String businessOrgDatail = "api/business/org/detail/";

  ///get ##社群介绍详情(传orgId)
  static const String orgSummaryDetail = "api/org/summary/detail";

  ///put ##社群介绍修改
  ///    -d '{"orgId":"5ec77887-5377-4ed1-bc4c-7e0e7d013a93", "video":"video/aaa.mp4","content": "社群介绍富文本内容更新"}'
  static const String orgSummaryUpdate = "api/org/summary/update";

  ///get #社群访客列表(orgId必传)
  ///current=1&pageSize=20&orgId=08af09c9-990e-451e-9798-354c470a009c&search=李利明'
  static const String businessOrgVisitor = "api/business/org/visitor";

  ///get 社群列表  ?current=1&pageSize=20&orgName=社群名称&tel=18379836417'
  static const String businessOrgList = "api/business/org/list";

  ///get 我的资源(我加入的;userId不传则取当前用户id)
  static const String businessOrgMyresource = "api/business/org/myresource";

  ///get 社群列表(我创建的;userId不传则取当前用户id)
  ///current=1&pageSize=20&userId=d06d9120-0b9e-40f7-9923-922927bfb8e7'
  static const String businessOrgMycreate = "api/business/org/mycreate";

  ///get 社群列表(我加入的;userId不传则取当前用户id)
  ///current=1&pageSize=20&userId=d06d9120-0b9e-40f7-9923-922927bfb8e7'
  static const String businessOrgMyjoin = "api/business/org/myjoin";

  ///get 我的资源社群列表(我加入的;userId不传则取当前用户id)
  ///current=1&pageSize=20&userId=d06d9120-0b9e-40f7-9923-922927bfb8e7'
  static const String businessOrgMyresource = "api/business/org/myresource";

  ///get 申请加入社群 '{"orgId":"7e461334-41b0-4996-b654-5b4f4c2a8676"}'
  static const String businessOrgApprove = "api/business/org/approve";

  ///get 社群列表(我关注的;userId不传则取当前用户id)
  static const String businessOrgMyfollow = "api/business/org/myfollow";

  ///post 关注社群
  ///'{"orgId":"168bafdd-a8ec-4215-a146-1a575db1c79c"}'
  static const String businessOrgFollow = "api/business/org/follow";

  ///post 取消关注
  static const String businessOrgUnfollow = "api/business/org/unfollow";

  ///post 点赞社群
  /// '{"orgId":"168bafdd-a8ec-4215-a146-1a575db1c79c"}'
  static const String businessOrgLike = "api/business/org/like";

  ///post 取消点赞社群
  /// '{"orgId":"168bafdd-a8ec-4215-a146-1a575db1c79c"}'
  static const String businessOrgLUnlike = "api/business/org/unlike";

  ///get 加入社群待审核列表
  ///current=1&pageSize=20&userId=d06d9120-0b9e-40f7-9923-922927bfb8e7'
  static const String businessOrgWait = "api/business/org/wait";

  ///post 申请社群审核(status:audit审核通过,reject审核不通过，不通过时remark传入备注)
  ///{"orgId":"7e461334-41b0-4996-b654-5b4f4c2a8676","userId":"d06d9120-0b9e-40f7-9923-922927bfb8e7","status":"reject","remark":"备注"}'
  static const String businessOrgAudit = "api/business/org/audit";

  ///get 社群成员分页获取 ?orgId=7e461334-41b0-4996-b654-5b4f4c2a8676&current=1&pageSize=20'
  static const String businessOrgMember = "api/business/org/member";

  ///put 社群设置管理员(isManager:false取消管理员,level:9群主,8管理员)
  ///{"orgId":"7e461334-41b0-4996-b654-5b4f4c2a8676","userId":"d06d9120-0b9e-40f7-9923-922927bfb8e7","isManager":true}
  static const String businessOrgManager = "api/business/org/manager";

  ///put 社群剔除成员
  ///{"orgId":"7e461334-41b0-4996-b654-5b4f4c2a8676","userId":"d06d9120-0b9e-40f7-9923-922927bfb8e7"}
  static const String businessOrgDelmember = "api/business/org/delmember";

  ///post 退出社群
  ///{"orgId":"7e461334-41b0-4996-b654-5b4f4c2a8676"}
  static const String businessOrgExit = "api/business/org/exit";

  ///post ##社群成员设置职务
  ///X PUT 'https://api.huishangmai.cn/api/business/org/zhiwu' \
  ///    -d '{"orgId":"08af09c9-990e-451e-9798-354c470a009c","userId":"40e951e5-1da2-4154-a49b-55574816b939","zhiwu":"秘书长"}'
  static const String businessOrgZhiwu = "api/business/org/zhiwu";

  ///post ##社群邀请用户加入
  ///d '{"orgId":"5ec77887-5377-4ed1-bc4c-7e0e7d013a93","inviteId":"9e0b532c-112c-4300-a213-d4078d5c6ea6"}'
  static const String orgInviteCreate = "api/org/invite/create";

  ///post 解散社群
  ///{"orgId":"7e461334-41b0-4996-b654-5b4f4c2a8676"}
  static const String businessOrgDrop = "api/business/org/drop";

  ///post 申请结盟
  ///{"orglId":"7e461334-41b0-4996-b654-5b4f4c2a8676","orgrId":"08af09c9-990e-451e-9798-354c470a009c"}
  static const String orgAllianceApprove = "api/org/alliance/approve";

  ///get 结盟待审核列表
  static const String orgAllianceWait = "api/org/alliance/wait";

  ///post 结盟审核(status:audit审核通过,reject审核不通过，不通过时remark传入备注)
  ///{"orglId":"7e461334-41b0-4996-b654-5b4f4c2a8676","orgrId":"08af09c9-990e-451e-9798-354c470a009c","status":"audit","remark":"备注"}
  static const String orgAllianceAudit = "api/org/alliance/audit";

  ///post 退出结盟(传入结盟id)
  ///{"id":"611743fb-49ab-4422-b952-b6f7a5052d04"}
  static const String orgAlliancExit = "api/org/alliance/exit";

  ///get 已结盟列表
  ///list?orgId=08af09c9-990e-451e-9798-354c470a009c
  static const String orgAllianceList = "api/org/alliance/list";

  ///get 社群列表(我结盟的;userId不传则取当前用户id)
  static const String businessOrgMyalliance = "api/business/org/myalliance";

  ///get 社群邀请待审核列表
  static const String orgInviteWait = "api/org/invite/wait";

  ///post 社群邀请审核
  static const String orgInviteAudit = "api/org/invite/audit";

  ///delete 社群邀请删除
  static const String orgInviteDelete = "api/org/invite/delete";

  ///post 认证会员
  ///{"realName":"李利明","certificateType":"identity_card","certificateNo":"362334198602267512","certificateFront":"image/rc-upload-1679309813625-2","certificateBack":"image/rc-upload-1679309813625-2","companyLicense":"image/rc-upload-1679309813625-2","companySignature":"image/rc-upload-1679309813625-2","payment":"wechat"}
  static const String memberVerify = "api/member/verify";

  ///post 认证会员续费
  ///{"payment":"wechat"}
  static const String memberRenew = "api/member/renew";

  ///get 会员认证详情
  static const String memberDetail = "api/member/detail";

  ///post 区域代理申请
  ///{"realName":"李利明","wechat":"微信号","region":"江西上饶"}
  static const String regionAgentApprove = "api/region/agent/approve";

  ///post 申请加好友
  ///'{"friendId":"1ac86050-5e3e-4a0d-bc99-4091fff8903d"}
  static const String friendApprove = "api/friend/approve";

  ///post 好友通过(status:audit审核通过,reject审核不通过，不通过时remark传入备注)
  ///{"userId":"1ac86050-5e3e-4a0d-bc99-4091fff8903d","status":"audit"}
  static const String friendAudit = "api/friend/audit";

  ///get 好友待审核列表
  static const String friendWait = "api/friend/wait";

  ///get 好友列表
  ///?current=1&pageSize=20'
  static const String friendList = "api/friend/list";

  ///get 我收藏的用户
  ///current=1&pageSize=20&search=李利明'
  static const String userMycollect = "api/user/mycollect";

  ///get 我的访客
  ///current=1&pageSize=20&userId=&search=李利明'
  static const String userMyvisito = "api/user/myvisitor";

  ///get 名片浏览记录
  ///current=1&pageSize=20&search=李利明'
  static const String userMycardview = "api/user/mycardview";

  ///put 好友拉黑
  ///'{"friendId":"badcc5fa-af5c-4031-be17-ba5a07fd6803","isBlack":true}'
  static const String friendBlack = "api/friend/black";

  ///get #黑名单列表
  ///current=1&pageSize=20&search=李利明'
  static const String friendBlacklist = "api/friend/blacklist";

  ///post 好友屏蔽
  ///'{"friendId":"badcc5fa-af5c-4031-be17-ba5a07fd6803","isShield":true}'
  static const String friendShield = "api/friend/shield";

  ///delete 删除好友
  ///i/friend/delete/badcc5fa-af5c-4031-be17-ba5a07fd6803'
  static const String friendDelete = "api/friend/delete";

  ///post 发布动态(所有涉及金额的都存成整数分)
  ///{"content":"动态内容","photos":"image/rc-upload-1679309813625-2,image/rc-upload-1679309813625-3","pubQuantity":100,"pubMoney":1000,"viewIncome":10,"payment":"wechat"}
  static const String publishDynamicCreate = "api/publish/dynamic/create";

  ///get 发布动态列表(我的)(payStatus=pay_wait待支付|pay_paid已支付)
  static const String publishDynamicList = "api/publish/dynamic/list";

  ///DELETE 删除发布动态
  static const String publishDynamicDelete = "api/publish/dynamic/delete";

  ///post 点赞动态
  ///    -d '{"mediaId":"a04bca4f-e268-4f1d-b6ef-f4cfb7dd33e0"}'
  static const String mediaLikeDynamic = "api/media/like/dynamic";

  ///post 取消点赞
  ///    -d '{"mediaId":"a04bca4f-e268-4f1d-b6ef-f4cfb7dd33e0"}'
  static const String mediaUnlikeDynamic = "api/media/unlike/dynamic";

  ///post 发布广告(存草稿)(duration时长单位: 秒)
  ///{"province":"江西省","city":"上饶市","area":"婺源县","orgIds":"08af09c9-990e-451e-9798-354c470a009c,7e461334-41b0-4996-b654-5b4f4c2a8676","hangyeCode":"01","title":"广告标题","duration":10,"video":"video/aaa.mp4","content":"动态内容","photos":"image/rc-upload-1679309813625-2,image/rc-upload-1679309813625-3","pubQuantity":100,"pubMoney":1000,"viewIncome":10,"payment":"wechat"}
  static const String publishAdvertiseDraftCreate =
      "api/publish/advertise/draft/create";

  ///post 更新广告草稿(传入广告id)
  ///{"id":"1ca979f4-a39b-4c04-b9de-ee8859cae3d4","province":"江西省","city":"上饶市","area":"婺源县","orgIds":"08af09c9-990e-451e-9798-354c470a009c,7e461334-41b0-4996-b654-5b4f4c2a8676","hangyeCode":"01","title":"广告标题","duration":20,"video":"video/aaa.mp4","content":"动态内容","photos":"image/rc-upload-1679309813625-2,image/rc-upload-1679309813625-3","pubQuantity":100,"pubMoney":1000,"viewIncome":10,"payment":"wechat"}
  static const String publishAdvertiseDraftUpdate =
      "api/publish/advertise/draft/update";

  ///DELETE 删除广告草稿(传入广告id)
  static const String publishAdvertiseDraftDelete =
      "api/publish/advertise/draft/delete";

  ///post 发布广告(待审核)(duration时长单位: 秒)
  ///{"province":"江西省","city":"上饶市","area":"婺源县","orgIds":"08af09c9-990e-451e-9798-354c470a009c,7e461334-41b0-4996-b654-5b4f4c2a8676","hangyeCode":"01","title":"广告标题","duration":10,"video":"video/aaa.mp4","content":"动态内容","photos":"image/rc-upload-1679309813625-2,image/rc-upload-1679309813625-3","pubQuantity":100,"pubMoney":1000,"viewIncome":10,"payment":"wechat"}
  static const String publishAdvertiseWait = "api/publish/advertise/wait";

  ///get 发布广告列表(我的)(payStatus=pay_wait待支付|pay_paid已支付,status=draft草稿|wait待审核|audit已审核)
  ///list?payStatus=pay_paid&status=draft'
  static const String publishAdvertiseList = "api/publish/advertise/list";

  ///post 发布资讯
  ///{"orgIds":"08af09c9-990e-451e-9798-354c470a009c,7e461334-41b0-4996-b654-5b4f4c2a8676","title":"广告标题","video":"video/aaa.mp4","content":"动态内容","photos":"image/rc-upload-1679309813625-2,image/rc-upload-1679309813625-3"}
  static const String publishNewsCreate = "api/publish/news/create";

  ///get 发布资讯列表(我的)
  static const String publishNewsList = "api/publish/news/list";

  ///post 资讯收藏
  static const String mediaCollectNews = "api/media/collect/news";

  ///post 资讯取消收藏
  static const String mediaUncollectNews = "api/media/uncollect/news";

  ///DELETE 删除发布资讯
  static const String publishNewsDelete = "api/publish/news/delete";

  ///post 发布通知
  ///{"orgIds":"08af09c9-990e-451e-9798-354c470a009c,7e461334-41b0-4996-b654-5b4f4c2a8676","content":"通知内容"}
  static const String publishNoticeCreate = "api/publish/notice/create";

  ///get 通知列表(我的)
  ///list?current=1&pageSize=20
  static const String publishNoticeList = "api/publish/notice/list";

  ///delete 通知删除
  static const String publishNoticeDelete = "api/publish/notice/delete";

  ///get 动态列表(公共)
  ///list?current=1&pageSize=20
  static const String mediaDynamicList = "api/media/dynamic/list";

  ///get 广告列表(公共)
  ///list?current=1&pageSize=20
  static const String mediaAdvertiseList = "api/media/advertise/list";

  ///get 广告详情
  ///detail/1cea8702-3480-40f4-a5f3-261b3d431573'
  static const String mediaAdvertiseDetail = "api/media/advertise/detail";

  ///post 广告收藏
  static const String mediaCollectAdvertise = "api/media/collect/advertise";

  ///post 广告取消收藏
  static const String mediaUncollectAdvertise = "api/media/uncollect/advertise";

  ///get ##发布广告详情(统计数据)
  /// -X GET 'https://api.huishangmai.cn/api/publish/advertise/detail/691a8cc8-0e5a-4cb5-9082-7ce1463665af'
  static const String publishAdvertiseDetail = "api/publish/advertise/detail";

  ///get 资讯列表(公共)
  ///list?current=1&pageSize=20
  static const String mediaNewsList = "api/media/news/list";

  ///post 点赞资讯
  /// '{"mediaId":"0310563b-b005-48a2-a3f8-b88041f40ed1"}'
  static const String mediaLikeNews = "api/media/like/news";

  ///post 取消点赞资讯
  /// '{"mediaId":"0310563b-b005-48a2-a3f8-b88041f40ed1"}'
  static const String mediaUnlikeNews = "api/media/unlike/news";

  ///post ##投诉资讯
  ///  -d '{"mediaId":"16ef8dd0-1607-4d9d-b902-ff50218aed4d","content":"投诉内容"}'
  static const String complaintNews = "api/complaint/news";

  ///get #资讯详情
  ///detail/8eb818e5-9d1e-4701-aaaf-2f605be72c6c'
  static const String mediaNewsDetail = "api/media/news/detail";

  ///post ##投诉动态
  ///  -d '{"mediaId":"16ef8dd0-1607-4d9d-b902-ff50218aed4d","content":"投诉内容"}'
  static const String complaintDynamic = "api/complaint/dynamic";

  ///post 查看动态
  ///{"mediaId":"08af09c9-990e-451e-9798-354c470a009c"}
  static const String viewMediaDynamic = "api/view/media/dynamic";

  ///post 收藏动态
  ///'{"mediaId":"a04bca4f-e268-4f1d-b6ef-f4cfb7dd33e0"}'
  static const String mediaCollectDynamic = "api/media/collect/dynamic";

  ///post 查看广告
  ///{"mediaId":"37311d3d-5d52-4ce4-a6c5-1507cdf9e3c2"}
  static const String viewMediaAdvertise = "api/view/media/advertise";

  /// 评论
  static const String commentCreate = "api/comment/create";
  static const String commentList = "api/comment/list";
  static const String commentDelete = "api/comment/delete";
  static const String commentReply = "api/comment/reply";

  ///get 浏览记录列表
  static const String viewMediaList = "api/view/media/list";

  ///get 浏览记录收藏
  static const String viewMediaCollect = "api/view/media/collect";

  ///get 商机收藏列表
  static const String mediaCollectList = "api/media/collect/list";

  ///post 商机收藏取消
  static const String mediaCollectCancel = "api/media/collect/cancel";

  ///post app支付 '{"no":"16ef8dd016074d9db902ff50218aed4d"}'##app支付(微信)
  static const String tradePayApp = "api/trade/pay/app";

  ///post##支付宝支付
  static const String tradeAlipayApp = "api/trade/alipay/app";

  ///get 下载资料分类
  static const String downloadCategory = "/api/download/category";

  ///get 下载资料列表
  static const String downloadList = "/api/download/list";

  ///用户隐私设置
  static const String userSettingPrivacy = "/api/user/setting/privacy";

  ///post 开通直播间
  static const String rtcChannelCreate = "/api/rtc/channel/create";

  ///put 更新直播间
  static const String rtcChannelUpdate = "/api/rtc/channel/update";

  ///delete 删除直播间
  static const String rtcChannelDelete = "/api/rtc/channel/delete";

  ///post 关注与取关直播间
  static const String rtcChannelFollow = "/api/rtc/channel/follow";

  ///get 直播间列表
  static const String rtcChannelList = "/api/rtc/channel/list";

  ///get 直播间信息
  static const String rtcChannelInfo = "/api/rtc/channel/info";

  ///post 声网获取token
  static const String rtcToken = "/api/rtc/token";

  ///get 直播间礼物列表
  static const String rtcGiftList = "/api/rtc/gift/list";

  ///post 直播间送礼物
  static const String rtcGiftSend = "/api/rtc/gift/send";

  ///post 直播间商品创建
  static const String rtcProductCreate = "/api/rtc/product/create";

  ///put 直播间商品更新
  static const String rtcProductUpdate = "/api/rtc/product/update";

  ///delete 直播间商品删除
  static const String rtcProductDelete = "/api/rtc/product/delete";

  ///get 直播间商品列表
  static const String rtcProductList = "/api/rtc/product/list";

  ///get 消息列表
  ///messageType=01'##消息列表(01:系统消息|02:群组通知|03:好物推荐)
  static const String messageList = "api/message/list";

  ///get 获取平台微信
  static const String businessWxcodePlatform = "api/business/wxcode/platform";

  ///get 获取账户信息
  static const String balanceInfo = "api/balance/info";

  ///post 充值金币
  static const String rechargeGold = "api/recharge/gold";

  ///get ##连续签到列表(total返回总的签到次数)
  static const String checkinList = "api/checkin/list";

  ///post 签到获取金币
  static const String checkinConfirm = "api/checkin/confirm";

  ///post余额提现到支付宝账号(分)
  ///    -d '{"account":"18379836417","amt": 100}'
  static const String tradeWithdrawAlipayBalance =
      "api/trade/withdraw/alipay/balance";

  ///post##余额提现到支付宝账号(金币:个)
  /// -d '{"account":"18379836417","gold": 10}'
  static const String tradeWithdrawAlipayGold =
      "api/trade/withdraw/alipay/gold";

  ///get 待处理事件
  static const String initApproveWait = "api/init/approve/wait";

  ///get 区域代理统计
  static const String regionAgentStat = "api/region/agent/stat";

  ///get ##全局搜索用户
  static const String userSearchGlobal = "api/user/search/global";

  ///post ##手机号搜索用户
  ///'{"phones":["18379836416","18379836417","18379836418"]}'
  static const String userSearchPhone = "api/user/search/phone";

  ///商务咨询列表
  ///##工具-商务咨询详情
  ///get pageSize=20&current=1&hangyeCode=01&userId=d06d9120-0b9e-40f7-9923-922927bfb8e7'
  static const String toolConsultList = "api/tool/consult/list";

  ///post ##工具-商务咨询点赞
  ///'{"consultId":"876179a8-2836-4d53-bf39-c3093b98af66"}'
  static const String toolConsultLike = "api/tool/consult/like";

  ///post 取消点赞
  static const String toolConsultUnlike = "api/tool/consult/unlike";

  ///post 商务咨询创建(fee单位:分,为0时免费)
  /// '{"speciality1":"特长一","speciality2":"特长二","fee": 1000}'
  static const String toolConsultCreate = "api/tool/consult/create";

  ///put ##工具-商务咨询更新(fee单位:分,为0时免费)
  ///    -d '{"consultId":"e67d87dc-3c4e-4e0a-a813-ed75c084d9e9","speciality1":"特长一","speciality2":"特长二","fee": 100}'
  static const String toolConsultUpdate = "api/tool/consult/update";

  ///delete  商务咨询删除
  static const String toolConsultDelete = "api/tool/consult/delete";

  ///get 商务咨询详情
  static const String toolConsultDetail = "api/tool/consult/detail";

  ///get ##工具-全部场地性质列表
  static const String toolPlaceType = "api/tool/place/type";

  ///get##工具-全部场地面积列表
  ///    -d '{"section":"ask","placeType":"01","acreage":"01","province":"江西省","city":"上饶市","area":"婺源县","title":"场地标题","content":"场地内容"}'
  static const String toolPlaceAcreage = "api/tool/place/acreage";

  ///post #工具-场地信息创建(section:ask求租|rent出租)
  static const String toolPlaceCreate = "api/tool/place/create";

  ///delete  场地信息删除
  static const String toolPlaceDelete = "api/tool/place/delete/";

  ///post ##工具-场地信息更新(section:ask求租|rent出租)
  /// -d '{"placeId":"163d2ba6-b2a9-45a8-9586-8cb360384bff", "section":"ask","placeType":"02","acreage":"02","province":"江西省","city":"上饶市","area":"婺源县","title":"场地标题","content":"场地内容"}'
  static const String toolPlaceUpdate = "api/tool/place/update";

  ///get ##工具-场地信息列表(参数:section|placeType|acreage|province|city|area;查询我的:传入userId=d06d9120-0b9e-40f7-9923-922927bfb8e7)
  ///?pageSize=20&current=1&section=ask&userId=d06d9120-0b9e-40f7-9923-922927bfb8e7'
  static const String toolPlaceList = "api/tool/place/list";

  ///post场地信息点赞
  ///'{"placeId":"b56ce160-47cb-4ed8-b8df-c8389c1a530e"}'
  static const String toolPlaceLike = "api/tool/place/like";

  ///get ##工具-场地信息详情
  ///detail/b56ce160-47cb-4ed8-b8df-c8389c1a530e'
  static const String toolPlaceDetail = "api/tool/place/detail";

  ///get##工具-合伙信息性质列表
  static const String toolPartnershipType = "api/tool/partnership/type";

  ///get ##工具-合伙信息优势列表
  static const String toolPartnershipAdvantage =
      "api/tool/partnership/advantage";

  ///get 工具-合伙信息列表(参数:section|placeType|acreage|province|city|area;查询我的:传入userId=d06d9120-0b9e-40f7-9923-922927bfb8e7)
  ///pageSize=20&current=1&section=partner&userId=d06d9120-0b9e-40f7-9923-922927bfb8e7'
  static const String toolPartnershipList = "api/tool/partnership/list";

  ///post ##工具-合伙信息创建(section:partner找合伙|project找项目)
  ///'{"section":"partner","partnershipType":"01","hangyeCode":"01","hangye":"水产行业","advantage":"01", "province":"江西省","city":"上饶市","area":"婺源县","title":"找项目标题","content":"找项目内容"}'
  static const String toolPartnershipCreate = "api/tool/partnership/create";

  ///put ##工具-合伙信息更新(section:partner找合伙|project找项目)
  ///'{"partnershipId":"40d56529-bb4a-43c9-83d7-d3a1c42d6988", "section":"partner","partnershipType":"01","hangyeCode":"01","hangye":"水产行业","advantage":"01", "province":"江西省","city":"上饶市","area":"婺源县","title":"找项目标题","content":"找项目内容"}'
  static const String toolPartnershipUpdate = "api/tool/partnership/update";

  ///get ##工具-合伙信息删除
  ///-X DELETE 'https://api.huishangmai.cn/api/tool/partnership/delete/163d2ba6-b2a9-45a8-9586-8cb360384bff'
  static const String toolPartnershipDelete = "api/tool/partnership/delete/";

  ///get ##工具-合伙信息详情
  ///    -X GET 'https://api.huishangmai.cn/api/tool/partnership/detail/40d56529-bb4a-43c9-83d7-d3a1c42d6988'
  static const String toolPartnershipDetail = "api/tool/partnership/detail";

  ///post ##工具-合伙信息点赞
  /// '{"partnershipId":"b56ce160-47cb-4ed8-b8df-c8389c1a530e"}'
  static const String toolPartnershipLike = "api/tool/partnership/like";

  ///post AI api
  /// -d '{"prompt":"浙江大学现在有多少学生"}'
  static const String barPprompt = "https://ai.icebook.cc/api/bard/prompt";

  ///get 获取后台版本
  ///version?platform=ANDROID'
  static const String appVersion = "api/app/version";

  ///post ##二维码登录
  ///    -d '{"qrcode": "1691173215:d13fe6789e3e4fa2bf157fd791d84cce"}'
  static const String authQrcodeLogin = "auth/qrcode/login";

  ///PUT  ##结盟申请取消(传入结盟id)
  /// -d '{"id":"611743fb-49ab-4422-b952-b6f7a5052d04"}'
  static const String orgAllianceCancel = "api/org/alliance/cancel";

  ///DELETE ##删除社群申请(id传申请的id)
  ///org/delete/4c19321d-8466-46fb-b269-e82b6f9b38a8'
  static const String approveOrgDelete = "api/approve/org/delete/";

  ///put
  ///'{"id":"611743fb-49ab-4422-b952-b6f7a5052d04"}'
  static const String apifriendCancel = "/api/friend/cancel";
}
