package com.mxw.uifl.controls.lunhuiyan
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   
   public class LunHuiYanManager
   {
      
      public static const OPEN_LEVEL:int = 65;
      
      public var currZhuFu:int;
      
      public var currJieShu:int;
      
      public var allData:Object = {};
      
      public var currJingHunCount:int;
      
      public function LunHuiYanManager()
      {
         super();
      }
      
      public static function getInstance() : LunHuiYanManager
      {
         return InstanceManager.createSingletonInstance(LunHuiYanManager);
      }
      
      public function get tiShengWindow() : LunHuiYanTiShengWindow
      {
         if(this.lunHuiYanPanel)
         {
            return this.lunHuiYanPanel.tiShengLunHuiYanWin;
         }
         return null;
      }
      
      public function onLunHuiYan_foreignStatus(param1:int, param2:int) : void
      {
      }
      
      public function onLunHuiYan_stageupResult(param1:int, param2:Boolean) : void
      {
         if(param1 == 1)
         {
            API.ui.addNotice(param2 ? LangUtil.get("ROUQUAN_JIN_JIE_USE_FAKE_SUCCESS") : LangUtil.get("COMMON_JIN_JIE_SUCCESS_PRPMPT"));
         }
         else if(param1 == 0)
         {
            API.ui.addNotice(param2 ? LangUtil.get("ROUQUAN_JIN_JIE_USE_FAKE_FAIL") : LangUtil.get("COMMON_JIN_JIE_FAIL_PRPMPT"));
         }
         if(this.tiShengWindow)
         {
            this.tiShengWindow.onLunHuiYan_stageupResult(param1,param2);
         }
      }
      
      public function onLunHuiYan_updateStatus(param1:int, param2:int) : void
      {
         this.currJieShu = param1;
         this.currJingHunCount = param2;
         this.updateLunHuiYanProps();
      }
      
      private function updateLunHuiYanProps() : void
      {
         var _loc3_:* = undefined;
         var _loc4_:LunHuiYanPropInfo = null;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:Object = null;
         var _loc10_:String = null;
         var _loc11_:String = null;
         if(this.currJieShu < 1 || this.currJieShu > 9)
         {
            return;
         }
         var _loc1_:uint = 1;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"LunHuiYan");
         for(_loc3_ in _loc2_)
         {
            _loc4_ = new LunHuiYanPropInfo();
            _loc5_ = ObjectAccessor.getFromObject(_loc2_,["stage" + _loc1_,"attrs"]);
            if(_loc5_)
            {
               for(_loc10_ in _loc5_)
               {
                  switch(_loc5_[_loc10_]["type"])
                  {
                     case "maxhp":
                        _loc4_.shengMingZhi = _loc5_[_loc10_]["value"];
                        break;
                     case "bsk":
                        _loc4_.baoJi = _loc5_[_loc10_]["value"];
                        break;
                     case "def":
                        _loc4_.fangYu = _loc5_[_loc10_]["value"];
                        break;
                     case "atk":
                        _loc4_.gongJi = _loc5_[_loc10_]["value"];
                        break;
                     case "avd":
                        _loc4_.shanBi = _loc5_[_loc10_]["value"];
                        break;
                     case "world_skill_level":
                        _loc4_.shiJieRenShu = _loc5_[_loc10_]["value"];
                        break;
                     case "job_skill_level":
                        _loc4_.zhiYeRenShu = _loc5_[_loc10_]["value"];
                  }
               }
            }
            _loc6_ = ObjectAccessor.getFromObject(_loc2_,["stage" + _loc1_,"levelUp"]);
            if(_loc6_)
            {
               _loc4_.maxJingHun = _loc6_["maxJingHun"];
            }
            _loc7_ = ObjectAccessor.getFromObject(_loc2_,["stage" + _loc1_,"name"]);
            if(_loc7_)
            {
               _loc4_.mingZi = _loc7_ as String;
            }
            _loc8_ = ObjectAccessor.getFromObject(_loc2_,["stage" + _loc1_,"skills"]);
            if(_loc8_)
            {
               _loc4_.skills = String(_loc8_).split(",");
            }
            _loc9_ = ObjectAccessor.getFromObject(_loc2_,["stage" + _loc1_,"stageUp"]);
            if(_loc9_)
            {
               for(_loc11_ in _loc9_)
               {
                  _loc4_.fakeItemID = _loc9_["fakeItemId"];
                  _loc4_.needItemCnt = _loc9_["needItemCnt"];
                  _loc4_.needItemID = _loc9_["needItemId"];
                  _loc4_.prob = _loc9_["prob"];
                  _loc4_.zhuFuMax = _loc9_["zhufu_max"];
                  _loc4_.zhuFuMin = _loc9_["zhufu_min"];
                  _loc4_.zhuFuShow = _loc9_["zhufu_show"];
               }
            }
            this.allData["stage" + _loc1_] = _loc4_;
            _loc1_ += 1;
         }
         if(this.lunHuiYanPanel)
         {
            this.lunHuiYanPanel.onLunHuiYan_updateStatus(this.currJieShu,this.currJingHunCount);
         }
      }
      
      public function get lunHuiYanPanel() : LunHuiYanPanel
      {
         if(API.ui.content.charWindow)
         {
            return API.ui.content.charWindow.lunHuiYanPanel;
         }
         return null;
      }
      
      public function onLunHuiYan_updateZhuFuStatus(param1:int, param2:int, param3:int, param4:int) : void
      {
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         if(param2 == 0)
         {
            if(API.ui.content.buffPanel)
            {
               API.ui.content.buffPanel.removeBuff(param1);
            }
         }
         else
         {
            _loc5_ = StringTool.getItemStringObject(param1);
            _loc6_ = PicTool.getItemPic(param1);
            _loc7_ = {
               "skillId":param1,
               "name":StringTool.getItemString(param1),
               "remainTime":param3,
               "totalTime":param4,
               "desc":_loc5_.desc,
               "icon":_loc6_
            };
            API.ui.content.buffPanel.autoRemove = true;
            API.ui.content.buffPanel.addBuff(_loc7_);
         }
      }
      
      public function onLunHuiYan_updateZhuFu(param1:int) : void
      {
         this.currZhuFu = param1;
         if(this.tiShengWindow)
         {
            this.tiShengWindow.updateZhuFuValue(param1);
         }
      }
   }
}

