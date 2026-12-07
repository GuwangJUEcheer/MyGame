package com.mxw.uifl.controls.rouQuan
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import flash.utils.Dictionary;
   
   public class RouQuanManager
   {
      
      public var canTiSheng:Boolean;
      
      public var rouQuanCount:int;
      
      public var rouQuanProps:Dictionary;
      
      public var rouQuanStage:int;
      
      public var zhuFu:int;
      
      public function RouQuanManager()
      {
         super();
      }
      
      public static function getInstance() : RouQuanManager
      {
         return InstanceManager.createSingletonInstance(RouQuanManager);
      }
      
      public function onRouQuan_stageupResult(param1:int, param2:Boolean) : void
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
            this.tiShengWindow.onRouQuan_stageupResult(param1,param2);
         }
      }
      
      public function get tiShengWindow() : RouQuanTiShengWindow
      {
         if(this.rouQuanPanle)
         {
            return this.rouQuanPanle.tiShengView;
         }
         return null;
      }
      
      public function get rouQuanPanle() : RouQuanPanel
      {
         if(API.ui.content.charWindow)
         {
            return API.ui.content.charWindow.rouQuanPanel;
         }
         return null;
      }
      
      public function onRouQuan_updateStatus(param1:int, param2:int) : void
      {
         this.rouQuanStage = param1;
         this.rouQuanCount = param2;
         this.updateRouQuanProps();
         if(this.rouQuanPanle)
         {
            this.rouQuanPanle.onRouQuan_updateStatus(param1,param2);
         }
      }
      
      public function onRouQuan_foreignStatus(param1:int, param2:int) : void
      {
      }
      
      private function updateRouQuanProps() : void
      {
         this.rouQuanProps = this.getRouQuanProps(this.rouQuanStage,this.rouQuanCount,true);
      }
      
      public function onRouQuan_updateZhuFu(param1:int) : void
      {
         this.zhuFu = param1;
         if(this.tiShengWindow)
         {
            this.tiShengWindow.updateZhuFuValue(param1);
         }
      }
      
      public function onRouQuan_updateZhuFuStatus(param1:int, param2:int, param3:int, param4:int) : void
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
      
      public function getRouQuanProps(param1:int, param2:int, param3:Boolean = false) : Dictionary
      {
         var _loc9_:String = null;
         var _loc10_:RouQuanPropInfo = null;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc4_:Dictionary = new Dictionary(true);
         if(param1 < 1 || param1 > 8)
         {
            if(param3)
            {
               this.canTiSheng = false;
            }
            return _loc4_;
         }
         var _loc5_:Object = ImgUtil.getImg(ImgType.Etc,"RouQuan");
         var _loc6_:Object = ObjectAccessor.getFromObject(_loc5_,["stage" + (param1 - 1),"attrs"]);
         _loc5_ = ObjectAccessor.getFromObject(_loc5_,["stage" + param1]);
         var _loc7_:int = ObjectAccessor.getFromObject(_loc5_,["levelUp","maxItemCnt"]);
         var _loc8_:Object = ObjectAccessor.getFromObject(_loc5_,["attrs"]);
         if(_loc8_)
         {
            for(_loc9_ in _loc8_)
            {
               _loc10_ = new RouQuanPropInfo();
               _loc11_ = 0;
               _loc12_ = int(_loc8_[_loc9_]["value"]);
               if(Boolean(_loc6_) && Boolean(_loc6_[_loc9_]))
               {
                  _loc11_ = int(_loc6_[_loc9_]["value"]);
               }
               _loc10_.type = _loc8_[_loc9_]["type"];
               _loc10_.value = _loc11_ + (_loc12_ - _loc11_) * param2 / _loc7_;
               _loc4_[_loc10_.type] = _loc10_;
            }
         }
         if(param3)
         {
            this.canTiSheng = param2 >= _loc7_;
            if(this.canTiSheng && param1 == 8)
            {
               this.canTiSheng = false;
            }
         }
         return _loc4_;
      }
   }
}

