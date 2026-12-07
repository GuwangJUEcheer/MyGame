package com.mxw.uifl.controls.jieYin
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.controls.BuffPane;
   import com.mxw.uifl.controls.rouQuan.RouQuanPropInfo;
   import flash.display.MovieClip;
   import flash.utils.Dictionary;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class JieYinManager
   {
      
      public static var LIMIT_LEVEL:int = 70;
      
      public var canTiSheng:Boolean;
      
      private var _nextDuration:int;
      
      private var _nextStage:int;
      
      public var jieYinProps:Dictionary;
      
      public var jieYinStage:int;
      
      private var _timeId:int;
      
      private var _currentStage:int = -1;
      
      private var _duration:int;
      
      public var currentJieYinStage:int;
      
      private var _owned:int;
      
      public var jieYinCount:int;
      
      private var _nextOwned:int;
      
      private var _stage:int = -1;
      
      public function JieYinManager()
      {
         super();
      }
      
      public static function getInstance() : JieYinManager
      {
         return InstanceManager.createSingletonInstance(JieYinManager);
      }
      
      public function get tiShengWindow() : JieYinTiShengWindow
      {
         if(this.jieYinPanel)
         {
            return this.jieYinPanel.tiShengView;
         }
         return null;
      }
      
      private function updateJieYinProps() : void
      {
         this.jieYinProps = this.getJieYinProps(this.jieYinStage,this.jieYinCount,true);
      }
      
      private function showNextBuffOver() : void
      {
         clearTimeout(this._timeId);
         this.showJieYinBuff(this._nextStage,this._nextDuration);
      }
      
      private function showJieYinBuff(param1:int, param2:int) : void
      {
         var _loc3_:BuffPane = API.ui.content.buffPanel;
         if(this._currentStage != -1)
         {
            _loc3_.removeBuff(this._currentStage);
         }
         this._currentStage = param1;
         var _loc4_:Object = ImgUtil.getImg(ImgType.Buff,"JieYin");
         _loc4_ = ObjectAccessor.getFromObject(_loc4_,["" + param1]);
         var _loc5_:String = _loc4_.buffName;
         var _loc6_:String = _loc4_.buffDesc;
         var _loc7_:MovieClip = PicTool.getJieYinIcon(param1);
         var _loc8_:Object = {
            "skillId":param1,
            "name":_loc5_,
            "type":BuffPane.TYPE_SKILL,
            "remainTime":param2,
            "totalTime":2 * 60 * 60,
            "desc":_loc6_,
            "icon":_loc7_,
            "pos":1
         };
         _loc3_.autoRemove = true;
         _loc3_.addBuff(_loc8_);
      }
      
      public function onJieYin_updateZhiZhen(param1:int) : void
      {
         this.currentJieYinStage = param1;
         if(this.jieYinPanel)
         {
            this.jieYinPanel.updateZhiZhen(param1);
         }
      }
      
      public function getJieYinProps(param1:int, param2:int, param3:Boolean = false) : Dictionary
      {
         var _loc9_:String = null;
         var _loc10_:RouQuanPropInfo = null;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc4_:Dictionary = new Dictionary(true);
         if(param1 < 1 || param1 > 12)
         {
            if(param3)
            {
               this.canTiSheng = false;
            }
            return _loc4_;
         }
         var _loc5_:Object = ImgUtil.getImg(ImgType.Etc,"JieYin");
         var _loc6_:Object = ObjectAccessor.getFromObject(_loc5_,["stages","stage" + (param1 - 1),"attrs"]);
         _loc5_ = ObjectAccessor.getFromObject(_loc5_,["stages","stage" + param1]);
         var _loc7_:int = ObjectAccessor.getFromObject(_loc5_,["stageUp","needPointCnt"]);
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
            this.canTiSheng = true;
            if(this.canTiSheng && param1 == 12 && param2 == _loc7_)
            {
               this.canTiSheng = false;
            }
         }
         return _loc4_;
      }
      
      public function onJieYin_updateStatus(param1:int, param2:int) : void
      {
         this.jieYinStage = param1;
         this.jieYinCount = param2;
         this.updateJieYinProps();
         if(this.jieYinPanel)
         {
            this.jieYinPanel.onJieYin_updateStatus(param1,param2);
         }
         if(this.tiShengWindow)
         {
            this.tiShengWindow.updateShuLianValue(param2);
         }
      }
      
      public function onJieYin_showBuffEffect(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int) : void
      {
         this.onJieYin_updateZhiZhen(param1);
         this._stage = param1;
         this._duration = param2;
         this._owned = param3;
         this._nextStage = param4;
         this._nextDuration = param5;
         this._nextOwned = param6;
         if(this._owned == 1)
         {
            this.showJieYinBuff(this._stage,this._duration);
         }
         if(this._nextOwned == 1)
         {
            this._timeId = setTimeout(this.showNextBuffOver,this._duration * 1000);
         }
      }
      
      public function get jieYinPanel() : JieYinPanel
      {
         if(API.ui.content.charWindow)
         {
            return API.ui.content.charWindow.jieYinPanel;
         }
         return null;
      }
   }
}

