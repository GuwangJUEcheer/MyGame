package com.mxw.common.gameCommon.config
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.controls.vip.FaceBookChargeWindow;
   import flash.external.ExternalInterface;
   import flash.geom.Rectangle;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.system.fscommand;
   
   public class Config
   {
      
      public static var DEBUG_SERVERID:String;
      
      public static var ybRatioStr:String;
      
      public static var Page_time:String;
      
      public static var PORT:int;
      
      public static var RUN_MODE:int;
      
      public static var CZObj:Object;
      
      public static var DEBUG_PASSWORD:String;
      
      public static var IP:String;
      
      public static var Page_params:Object;
      
      public static var LOCAL:String;
      
      public static var Page_sign:String;
      
      public static var Page_serverId:int;
      
      public static var Page_baseUrl:String;
      
      public static var DEBUG_USERNAME:String;
      
      public static var data:Object;
      
      public static var gameSwitch:String;
      
      public static var Page_userId:int;
      
      public static var Page_launcherBaseUrl:String = "";
      
      public static var LAUNCHER_TCP_TLS:Boolean = false;
      
      public static var LAUNCHER_GAME_HOST:String = "";
      
      public static var LAUNCHER_GAME_PORT:int = 0;
      
      public static const RUN_MODE_DEBUG:int = 0;
      
      public static const RUN_MODE_RELEASE:int = 1;
      
      public static var IS_BEGINNER:Boolean = false;
      
      public static var ENABLE_CZ:String = "1";
      
      public static var ENABLE_PVP:String = "1";
      
      public static var Hide_FavMenu:String = "0";
      
      public static var Hide_XianFa:Boolean = false;
      
      public static var FORBID_XIAOFEI:Boolean = false;
      
      public static var FIGHT_NOTICE:int = 1;
      
      public static var SHITU_OFF:Boolean = false;
      
      public static var openPetAttack:Boolean = false;
      
      public static var openOldPlayerReturn:Boolean = true;
      
      public static var openDoubleClickSave:Boolean = true;
      
      public static var openJuBanHunYan:Boolean = true;
      
      public static var openZengHua:Boolean = true;
      
      public static var openDebugTrace:Boolean = false;
      
      public static var openKuaFuCharge:Boolean = true;
      
      public static var GuiBingNum:int = 5000;
      
      public static var ErrorUrl:String = "http://www.huoying.com";
      
      public static var ChargeUrl:String = "http://pay.linekong.com/charging.do?method=chargingTotal&gameid=${gameid}&uid=${uid}&gatewayid=${gatewayid}&uname=${uname}&ext=${ext}";
      
      public static var FcmUrl:String = "http://passport.linekong.com/securityInfo.do?method=inputSecurityInfo";
      
      public static var XiuXingUrl:String = "http://www.baidu.com/s?wd=火影世界+修行事件";
      
      public static var HomePageUrl:String = "http://www.huoying.com";
      
      public static var BBSUrl:String = "http://bbs.huoying.com";
      
      public static var MakerUrl:String = "http://t.qq.com/as4game";
      
      public static var FavTitle:String = "火影世界网页游戏_动漫网页游戏巅峰巨作";
      
      public static var FavUrl:String = "http://www.huoying.com";
      
      public static var KeFuUrl:String = "http://www.huoying.com/gb_kefu.php?serverid=${loginserverid}";
      
      public static var GaoShouUrl:String = "http://www.huoying.com/activity/hyrzczzl/index.html";
      
      public static var BLRZUrl:String = "http://www.baidu.com/s?wd=火影世界+百炼忍传";
      
      public static var Activateurl:String = "http://www.huoying.com/activity/activate/do_jihuo.php?passportName=${uname}&keyCode=${keycode}";
      
      public static var DownloadUrl:String = "http://login.huoying.com/fav.php";
      
      public static var WaSaiUrl:String = "http://www.51wasai.com/hy/";
      
      public static var WaSaiBrowseUrl:String = "http://www.51wasai.com/hy/";
      
      public static var waiSaiJingHua:Boolean = false;
      
      public static var linkButtonsArr:Array = [];
      
      public static const LINKBUT_TYPE_URL:String = "url";
      
      public static const LINKBUT_TYPE_SHOUCANG:String = "shoucang";
      
      public static const LINKBUT_TYPE_SCRIPT:String = "script";
      
      public static const LINKBUT_TYPE_CHONGZHI:String = "chongzhi";
      
      public static const PARTNER_KOREA:String = "korea";
      
      public static const PARTNER_TAIWAN:String = "taiwan";
      
      public static const PARTNER_TAIGUO:String = "taiguo";
      
      public static var partner:String = null;
      
      public static var patnerUrl:String = null;
      
      public static var useParnterLogo:int = 0;
      
      public static var isTuiJianWaSai:Boolean = false;
      
      public static var enableDownload:Boolean = true;
      
      public static var forbiddenStr:Boolean = false;
      
      public static var waisaiCfg:String = "offlineChat:0_openWaisai:1";
      
      public static var isFacebookUser:Boolean = false;
      
      public static var BASE_URL:String = "";
      
      public static var PROXY_RES_URL:String = "";
      
      public static var RESOURCE_ENCRYPTION_ENABLED:Boolean = true;
      
      public static var DAT_PATH_HEAD:String = BASE_URL + "dat/";
      
      public static var SWF_PATH_HEAD:String = BASE_URL + "swf/";
      
      public static var ASSET_PATH_HEAD:String = BASE_URL + "asset/";
      
      public static var ASSET_PATH_MP3:String = BASE_URL + "mp3/";
      
      public static var STAGE_WIDTH:int = 960;
      
      public static var STAGE_HEIGHT:int = 560;
      
      public static var STAGE_MAX_WIDTH:int = 2000;
      
      public static var STAGE_MAX_HEIGHT:int = 1200;
      
      public static var STAGE_MIN_WIDTH:int = 600;
      
      public static var STAGE_MIN_HEIGHT:int = 400;
      
      public static var SCREEN_WIDTH:int = 1024;
      
      public static var SCREEN_HEIGHT:int = 768;
      
      public static var LAUNCHER_SCALE:Number = 1;
      
      public static var CAMERA_WIDTH:int = 960;
      
      public static var CAMERA_HEIGHT:int = 560;
      
      public static var CAMERA_RECT:Rectangle = new Rectangle(0,0,CAMERA_WIDTH,CAMERA_HEIGHT);
      
      public static var DEBUG:Boolean = false;
      
      public static var DEBUG_MONSTER:Boolean = false;
      
      public static var DEBUG_AI:Boolean = false;
      
      public static var DEBUG_SKILL:Boolean = false;
      
      public static var DEBUG_MOB_SKILL:Boolean = false;
      
      public static var DEBUG_MONSTER_PATH:Boolean = false;
      
      public static var DEBUG_MONSTER_BIRTH:Boolean = false;
      
      public static var DEBUG_GUAJI:Boolean = false;
      
      public static var TO_LOGIN_FROM_PAGE:Boolean = false;
      
      public static var Page_userName:String = "";
      
      public static var prizeBtnType:int = 0;
      
      public static var WaitToGotoCZ:Boolean = false;
      
      private static var _refreshTime:int = 0;
      
      public function Config()
      {
         super();
      }
      
      public static function refreshPage() : void
      {
         var codeExe:String;
         if(!ExternalInterface.available)
         {
            fscommand("nyaReconnect","");
            return;
         }
         codeExe = "try{window.onbeforeunload=function(){};window.onunload=function(){};}catch(e){}";
         codeExe += "if(document && document.referrer)" + "{document.location = document.referrer;}" + "else{" + "if(location){" + "\tlocation.reload(true);" + "}" + "}";
         try
         {
            ExternalInterface.call("eval",codeExe);
         }
         catch(error:Error)
         {
            fscommand("nyaReconnect","");
         }
      }
      
      public static function gotoBLRZSearch() : void
      {
         WentToParamUrl("http://www.baidu.com/s?wd=火影世界+百炼忍传&rsv_bp=0&rsv_spt=3&inputT=" + MathAD.rnd(1500,5000),"_blank");
      }
      
      public static function getCZEnabled() : Boolean
      {
         return !FORBID_XIAOFEI;
      }
      
      public static function sendPlayerCreated() : void
      {
         if(Config.partner != "360")
         {
            return;
         }
         var _loc1_:URLLoader = new URLLoader();
         var _loc2_:String = "http://s.1360.cn/game_event?game=#{game}&server=S#{server}&qid=#{qid}&event=#{event}&time=#{time}";
         var _loc3_:Object = {
            "game":"hysj",
            "server":Config.Page_serverId,
            "qid":Config.Page_userId,
            "event":"playercreated",
            "time":int(new Date().time / 1000)
         };
         var _loc4_:String = Util.format(_loc2_,_loc3_);
         var _loc5_:URLRequest = new URLRequest(_loc4_);
         _loc5_.method = URLRequestMethod.GET;
         _loc1_.load(_loc5_);
      }
      
      public static function sendEnterGame() : void
      {
         if(Config.partner != "360")
         {
            return;
         }
         if(!Config.IS_BEGINNER)
         {
            return;
         }
         var _loc1_:URLLoader = new URLLoader();
         var _loc2_:String = "http://s.1360.cn/game_event?game=#{game}&server=S#{server}&qid=#{qid}&event=#{event}&time=#{time}";
         var _loc3_:Object = {
            "game":"hysj",
            "server":Config.Page_serverId,
            "qid":Config.Page_userId,
            "event":"entergame",
            "time":int(new Date().time / 1000)
         };
         var _loc4_:String = Util.format(_loc2_,_loc3_);
         var _loc5_:URLRequest = new URLRequest(_loc4_);
         _loc5_.method = URLRequestMethod.GET;
         _loc1_.load(_loc5_);
      }
      
      public static function initializeStageSize(param1:int, param2:int) : void
      {
         STAGE_WIDTH = Math.round(param1 / LAUNCHER_SCALE);
         STAGE_HEIGHT = Math.round(param2 / LAUNCHER_SCALE);
         CAMERA_WIDTH = STAGE_WIDTH;
         CAMERA_HEIGHT = STAGE_HEIGHT;
         CAMERA_RECT = new Rectangle(0,0,CAMERA_WIDTH,CAMERA_HEIGHT);
      }
      
      public static function initializeLauncherScale(param1:Object) : void
      {
         var _loc2_:Number = 1;
         if(param1 != null && param1.hasOwnProperty("launcherScale"))
         {
            _loc2_ = Number(param1["launcherScale"]);
         }
         if(isNaN(_loc2_) || _loc2_ < 1)
         {
            _loc2_ = 1;
         }
         if(_loc2_ > 2)
         {
            _loc2_ = 2;
         }
         LAUNCHER_SCALE = _loc2_;
         if(param1 != null)
         {
            LAUNCHER_TCP_TLS = param1.hasOwnProperty("launcherTcpTls") && String(param1["launcherTcpTls"]) == "1";
            LAUNCHER_GAME_HOST = param1.hasOwnProperty("launcherGameHost") ? String(param1["launcherGameHost"]) : "";
            LAUNCHER_GAME_PORT = param1.hasOwnProperty("launcherGamePort") ? int(param1["launcherGamePort"]) : 0;
         }
      }
      
      public static function resolveGameHost(param1:String) : String
      {
         return LAUNCHER_TCP_TLS && LAUNCHER_GAME_HOST.length > 0 ? LAUNCHER_GAME_HOST : param1;
      }
      
      public static function resolveGamePort(param1:int) : int
      {
         return LAUNCHER_TCP_TLS && LAUNCHER_GAME_PORT > 0 ? LAUNCHER_GAME_PORT : param1;
      }
      
      public static function gotoHomePage() : void
      {
         Util.goURL(Config.HomePageUrl,"_blank");
      }
      
      public static function outputWeb(param1:String) : void
      {
         var str:String = param1;
         if(ExternalInterface.available)
         {
            try
            {
               ExternalInterface.call("console.log",str);
            }
            catch(error:Error)
            {
            }
         }
      }
      
      public static function gotoGaoShou() : void
      {
         WentToParamUrl(GaoShouUrl,"_blank");
      }
      
      public static function getPVPEnabled() : Boolean
      {
         return ENABLE_PVP == "1";
      }
      
      public static function addFav() : void
      {
         if(!ExternalInterface.available)
         {
            return;
         }
         if(Config.hideFavMenu())
         {
            return;
         }
         try
         {
            ExternalInterface.call("eval",getFavJsStr());
         }
         catch(error:Error)
         {
         }
      }
      
      public static function replaceCZObj(param1:String) : String
      {
         var _loc2_:String = null;
         if(CZObj != null)
         {
            for(_loc2_ in CZObj)
            {
               param1 = param1.replace("${" + _loc2_ + "}",CZObj[_loc2_]);
            }
         }
         return param1;
      }
      
      public static function WentToParamUrl2(param1:String, param2:String, param3:String = "") : void
      {
         var _loc5_:String = null;
         var _loc4_:String = param1;
         if(CZObj != null)
         {
            for(_loc5_ in CZObj)
            {
               _loc4_ = _loc4_.replace("${" + _loc5_ + "}",CZObj[_loc5_]);
            }
         }
         Util.goURL(_loc4_,param2,param3);
      }
      
      public static function gotoXiuXingSearch() : void
      {
         WentToParamUrl("http://www.baidu.com/s?wd=火影世界+修行事件&rsv_bp=0&rsv_spt=3&inputT=" + MathAD.rnd(1500,5000),"_blank");
      }
      
      public static function gotoErrorUrl() : void
      {
         var codeExe:String;
         if(ErrorUrl == null)
         {
            return;
         }
         codeExe = "try{window.onbeforeunload=function(){};window.onunload=function(){};}catch(e){}";
         try
         {
            ExternalInterface.call("eval",codeExe);
         }
         catch(error:Error)
         {
         }
         WentToParamUrl(ErrorUrl,"_parent");
      }
      
      public static function gotoAs2CZ() : void
      {
         if(ENABLE_CZ == "1")
         {
            API.client.requestPlayerParams();
         }
      }
      
      public static function gotoMakerUrl() : void
      {
         Util.goURL(Config.MakerUrl,"_blank");
      }
      
      public static function gotoCZ() : void
      {
         if(getCZEnabled())
         {
            WentToParamUrl(ChargeUrl,"_blank");
         }
         API.client.requestPlayerParams();
      }
      
      public static function nowInAct2() : Boolean
      {
         return Config.BASE_URL == "http://10.10.35.115/act2/";
      }
      
      public static function getFavJsStr() : String
      {
         var _loc1_:Array = [];
         _loc1_.push("var title = \"" + Config.FavTitle + "\";");
         _loc1_.push("var url = \"" + Config.FavUrl + "\";");
         _loc1_.push("if(document.all){");
         _loc1_.push("window.external.addFavorite(url, title);");
         _loc1_.push("}else if(window.sidebar){");
         _loc1_.push("window.sidebar.addPanel(title, url, \"\");");
         _loc1_.push("}");
         return "setTimeout(function(){" + _loc1_.join("") + "},10)";
      }
      
      public static function dowloadGame() : void
      {
         var _loc1_:* = Config.DownloadUrl + "?url=" + Config.FavUrl + "&name=火影世界";
         Util.goURL(_loc1_);
      }
      
      public static function gotoCZNow() : void
      {
         if(WaitToGotoCZ && getCZEnabled())
         {
            WaitToGotoCZ = false;
            WentToParamUrl(ChargeUrl,"_blank");
         }
      }
      
      public static function gotoChenMi() : void
      {
         WentToParamUrl(FcmUrl,"_blank");
      }
      
      public static function goUrl(param1:int) : void
      {
         var _loc2_:String = linkButtonsArr[param1][1];
         var _loc3_:String = "";
         switch(_loc2_)
         {
            case LINKBUT_TYPE_URL:
               _loc3_ = linkButtonsArr[param1][2];
               WentToParamUrl2(_loc3_,"_blank");
               break;
            case LINKBUT_TYPE_CHONGZHI:
               WentToParamUrl(ChargeUrl,"_blank");
               break;
            case LINKBUT_TYPE_SHOUCANG:
               ExternalInterface.call("eval",getFavJsStr());
            case LINKBUT_TYPE_SCRIPT:
               ExternalInterface.call("eval",linkButtonsArr[param1][2]);
         }
      }
      
      public static function sendFlashLoaded() : void
      {
         if(Config.partner != "360")
         {
            return;
         }
         var _loc1_:URLLoader = new URLLoader();
         var _loc2_:String = "http://s.1360.cn/game_event?game=#{game}&server=S#{server}&qid=#{qid}&event=#{event}&time=#{time}";
         var _loc3_:Object = {
            "game":"hysj",
            "server":Config.Page_serverId,
            "qid":Config.Page_userId,
            "event":"flashloaded",
            "time":int(new Date().time / 1000)
         };
         var _loc4_:String = Util.format(_loc2_,_loc3_);
         var _loc5_:URLRequest = new URLRequest(_loc4_);
         _loc5_.method = URLRequestMethod.GET;
         _loc1_.load(_loc5_);
      }
      
      public static function hideFavMenu() : Boolean
      {
         return Hide_FavMenu == "1";
      }
      
      public static function WentToParamUrl(param1:String, param2:String, param3:String = "") : void
      {
         var _loc4_:FaceBookChargeWindow = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         if(isFacebookUser)
         {
            _loc4_ = API.ui.content.windowMap[UIConfig.FAMILLY_SHOP_WINDOW];
            if(_loc4_)
            {
               API.ui.content.setDOShow(UIConfig.FACEBOOK_CHARGE_WINDOW,false);
            }
            else
            {
               API.ui.content.setDOShow(UIConfig.FACEBOOK_CHARGE_WINDOW,true);
            }
         }
         else
         {
            _loc5_ = param1;
            if(CZObj != null)
            {
               for(_loc6_ in CZObj)
               {
                  _loc5_ = _loc5_.replace("${" + _loc6_ + "}",CZObj[_loc6_]);
               }
            }
            Util.goURL(_loc5_,param2,param3);
         }
      }
      
      public static function initialize(param1:Object) : void
      {
         data = param1;
         RUN_MODE = param1.hasOwnProperty("RUN_MODE") ? int(param1.RUN_MODE) : RUN_MODE_RELEASE;
         if(!Config.TO_LOGIN_FROM_PAGE)
         {
            IP = Boolean(param1.IP) && param1.IP.length > 0 ? param1.IP : IP;
            PORT = param1.PORT ? int(param1.PORT) : PORT;
         }
         DEBUG_USERNAME = Boolean(param1.DEBUG_USERNAME) && param1.DEBUG_USERNAME.length > 0 ? param1.DEBUG_USERNAME : null;
         DEBUG_PASSWORD = Boolean(param1.DEBUG_PASSWORD) && param1.DEBUG_PASSWORD.length > 0 ? param1.DEBUG_PASSWORD : null;
         DEBUG_SERVERID = Boolean(param1.DEBUG_SERVERID) && param1.DEBUG_SERVERID.length > 0 ? param1.DEBUG_SERVERID : "1";
         if(!Config.TO_LOGIN_FROM_PAGE)
         {
            BASE_URL = param1.BASE_URL || "";
         }
         if(param1.hasOwnProperty("PROXY_RES_URL"))
         {
            PROXY_RES_URL = param1.PROXY_RES_URL;
         }
         DAT_PATH_HEAD = param1.DAT_PATH_HEAD.length > 0 ? param1.DAT_PATH_HEAD : BASE_URL + "dat/";
         SWF_PATH_HEAD = param1.SWF_PATH_HEAD.length > 0 ? param1.SWF_PATH_HEAD : BASE_URL + "swf/";
         ASSET_PATH_HEAD = param1.ASSET_PATH_HEAD.length > 0 ? param1.ASSET_PATH_HEAD : BASE_URL + "asset/";
         ASSET_PATH_MP3 = param1.ASSET_PATH_HEAD.length > 0 ? param1.ASSET_PATH_HEAD : BASE_URL + "mp3/";
      }
      
      public static function hasLauncherResourceProxy() : Boolean
      {
         return Page_launcherBaseUrl != null && Page_launcherBaseUrl.length > 0;
      }
      
      public static function getCzUrl() : String
      {
         var _loc1_:String = null;
         var _loc2_:String = null;
         if(getCZEnabled())
         {
            _loc1_ = ChargeUrl;
            if(CZObj != null)
            {
               for(_loc2_ in CZObj)
               {
                  _loc1_ = _loc1_.replace("${" + _loc2_ + "}",CZObj[_loc2_]);
               }
            }
            return _loc1_;
         }
         return "";
      }
      
      public static function gotoKeFu() : void
      {
         WentToParamUrl(KeFuUrl,"_blank");
      }
      
      public static function nowInLineKong() : Boolean
      {
         return partner == "linekong";
      }
      
      public static function nowInTiYan() : Boolean
      {
         return partner == "linekong_ty";
      }
      
      public static function gotoBBs() : void
      {
         Util.goURL(Config.BBSUrl,"_blank");
      }
      
      public static function get Refresh_Time() : int
      {
         if(_refreshTime == 0)
         {
            _refreshTime = MathAD.rnd(5 * 60,7 * 60);
         }
         return _refreshTime;
      }
   }
}

