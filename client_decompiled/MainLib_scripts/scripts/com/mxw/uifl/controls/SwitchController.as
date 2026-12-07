package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.yiZhi.YiZhiManager;
   import flash.utils.clearInterval;
   import flash.utils.clearTimeout;
   import flash.utils.setInterval;
   import flash.utils.setTimeout;
   
   public class SwitchController
   {
      
      public static var WEDDING_OFF:Boolean = false;
      
      public static var XIELUNYAN_OFF:Boolean = false;
      
      public static var SHOULIJIAN_OFF:Boolean = false;
      
      public static var TIANSHENG_OFF:Boolean = false;
      
      public static var KEYIN_OFF:Boolean = false;
      
      public static var FAMILYSKILL_OFF:Boolean = false;
      
      public static var YIZHI_OFF:Boolean = false;
      
      public static var YUELI_OFF:Boolean = false;
      
      public static var GOUYU_OFF:Boolean = false;
      
      public static var YULIANJINJIE_OFF:Boolean = false;
      
      public static var KUAFU_OFF:Boolean = false;
      
      private static var _AUTO_SWITCH_SKILL:Boolean = false;
      
      private static var _AUTO_SWITCH_SKILL_TIME:int = 1000;
      
      private static var _IS_ON_HOOK:Boolean = false;
      
      private static var _AUTOGET_XIUXING:Boolean = false;
      
      public static var CHONGWURONGHUN_OFF:Boolean = false;
      
      public static var HUOYUEDU_OFF:Boolean = false;
      
      public static var FAMILLYSHOP_OFF:Boolean = false;
      
      public static var MYSTERYSHOP_OFF:Boolean = false;
      
      public static var JUEDOU_OFF:Boolean = false;
      
      private static var autoGetXiuxingTime:int = -1;
      
      private static var _curSwitchSkillTime:int = -1;
      
      public function SwitchController()
      {
         super();
      }
      
      public static function get ON_HOOK() : Boolean
      {
         return _IS_ON_HOOK;
      }
      
      public static function get AUTO_SWITCH_SKILL() : Boolean
      {
         return _AUTO_SWITCH_SKILL;
      }
      
      public static function set ON_HOOK(param1:Boolean) : void
      {
         _IS_ON_HOOK = param1;
         outoSwitchSkill();
      }
      
      public static function onAndOffKuaFuActivityWindow() : Boolean
      {
         if(KUAFU_OFF)
         {
            API.ui.addNotice(LangUtil.get("COMMON_UNOPEN"));
            return KUAFU_OFF;
         }
         KuaFuManager.getInstance().showKuaFuActivityWindow();
         return KUAFU_OFF;
      }
      
      public static function initGameSwitch(param1:String) : void
      {
         var _loc5_:Array = null;
         if(!param1)
         {
            return;
         }
         var _loc2_:Array = param1.split("_");
         var _loc3_:int = _loc2_ ? int(_loc2_.length) : 0;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = _loc2_[_loc4_].split(":");
            if(_loc5_[0] == "wedding")
            {
               WEDDING_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "xinlunyan")
            {
               XIELUNYAN_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "shoulijian")
            {
               SHOULIJIAN_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "tiansheng")
            {
               TIANSHENG_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "keyin")
            {
               KEYIN_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "fskill")
            {
               FAMILYSKILL_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "yizhi")
            {
               YIZHI_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "yueli")
            {
               YUELI_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "gouyu")
            {
               GOUYU_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "yulian")
            {
               YULIANJINJIE_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "kuafu")
            {
               KUAFU_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "chongwuroughun")
            {
               CHONGWURONGHUN_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "huoyuedu")
            {
               HUOYUEDU_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "famillyshop")
            {
               FAMILLYSHOP_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "mysteryshop")
            {
               MYSTERYSHOP_OFF = _loc5_[1] == 1;
            }
            else if(_loc5_[0] == "juedou")
            {
               JUEDOU_OFF = _loc5_[1] == 1;
            }
            _loc4_++;
         }
      }
      
      public static function showYueliShenfuWindow() : Boolean
      {
         if(YUELI_OFF)
         {
            API.ui.addNotice(LangUtil.get("COMMON_UNOPEN"));
            return YUELI_OFF;
         }
         API.ui.content.showYueliShenfuWindow(UIConfig.yuelishenfu_status,true);
         return YUELI_OFF;
      }
      
      public static function onAndOffYulianjinjieWindow() : Boolean
      {
         if(YULIANJINJIE_OFF)
         {
            API.ui.addNotice(LangUtil.get("COMMON_UNOPEN"));
            return YULIANJINJIE_OFF;
         }
         return YULIANJINJIE_OFF;
      }
      
      public static function set AUTOGET_XIUXING(param1:Boolean) : void
      {
         _AUTOGET_XIUXING = param1;
         autoGetXiuxingshouyi();
      }
      
      public static function requestWedding(param1:int) : Boolean
      {
         if(WEDDING_OFF)
         {
            API.ui.addNotice(LangUtil.get("COMMON_UNOPEN"));
            return WEDDING_OFF;
         }
         API.client.Friend_requestTaStart(param1);
         return WEDDING_OFF;
      }
      
      public static function get AUTOGET_XIUXING() : Boolean
      {
         return _AUTOGET_XIUXING;
      }
      
      public static function showYiZhiPackWindow() : Boolean
      {
         if(YIZHI_OFF)
         {
            API.ui.addNotice(LangUtil.get("COMMON_UNOPEN"));
            return YIZHI_OFF;
         }
         YiZhiManager.getInstance().showYiZhiPackWindow();
         return YIZHI_OFF;
      }
      
      public static function outoSwitchSkill() : Boolean
      {
         var switchSkill:Function = null;
         switchSkill = function():void
         {
            API.ui.content.menuPane.shortcutColumnPane.outoSwitchSkill();
         };
         if(_curSwitchSkillTime != -1)
         {
            clearInterval(_curSwitchSkillTime);
            _curSwitchSkillTime = -1;
         }
         if(AUTO_SWITCH_SKILL && ON_HOOK)
         {
            _curSwitchSkillTime = setInterval(switchSkill,AUTO_SWITCH_SKILL_TIME);
         }
         return AUTO_SWITCH_SKILL;
      }
      
      public static function onAndOffGouyucarryWindow() : Boolean
      {
         if(GOUYU_OFF)
         {
            API.ui.addNotice(LangUtil.get("COMMON_UNOPEN"));
            return GOUYU_OFF;
         }
         return GOUYU_OFF;
      }
      
      public static function set AUTO_SWITCH_SKILL_TIME(param1:int) : void
      {
         _AUTO_SWITCH_SKILL_TIME = param1;
         outoSwitchSkill();
      }
      
      public static function autoGetXiuxingshouyi() : Boolean
      {
         if(autoGetXiuxingTime != -1)
         {
            clearTimeout(autoGetXiuxingTime);
            autoGetXiuxingTime = -1;
         }
         if(AUTOGET_XIUXING && API.ui.content.xiuxingViewBar && API.ui.content.xiuxingViewBar.leaveTimer == 0)
         {
            setTimeout(requestXiuxing,200);
         }
         return AUTOGET_XIUXING;
      }
      
      public static function set AUTO_SWITCH_SKILL(param1:Boolean) : void
      {
         _AUTO_SWITCH_SKILL = param1;
         outoSwitchSkill();
      }
      
      public static function get AUTO_SWITCH_SKILL_TIME() : int
      {
         return _AUTO_SWITCH_SKILL_TIME;
      }
      
      private static function requestXiuxing() : void
      {
         var _loc1_:int = Math.round(Math.random());
         API.client.requestXiuXing_answerQuestion(_loc1_);
      }
      
      public function get shortcutColumnPane() : *
      {
         return API.ui.content.menuPane.shortcutColumnPane;
      }
   }
}

