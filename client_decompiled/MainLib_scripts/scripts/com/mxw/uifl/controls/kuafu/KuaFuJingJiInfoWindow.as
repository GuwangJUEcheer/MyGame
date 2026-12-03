package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.DepthManager;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.data.war.PlayerStatics;
   import com.mxw.data.war.War3V3Statics;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   
   public class KuaFuJingJiInfoWindow extends MWindow
   {
      
      private var _data:War3V3Statics;
      
      private var _timer:Timer;
      
      private var _textField:TextArea2;
      
      private var _startTime:Number;
      
      private var _leftTime:Number;
      
      private var JINGJI_TIME:Number = 720;
      
      private var _myInfo:PlayerStatics;
      
      private var _descStr:String = "";
      
      private var _expandBtn:MButton3;
      
      private var _infoStr:String = "";
      
      private var _openBtn:MButton3;
      
      public function KuaFuJingJiInfoWindow()
      {
         super();
         isRespondESCKey = false;
         this.createChildren();
      }
      
      private function openPacakgeHandler(param1:MouseEvent) : void
      {
         KuaFuManager.getInstance().showKuaFuPackageWindow();
      }
      
      private function startTimer() : void
      {
         this._startTime = getTimer();
         this._leftTime = this.JINGJI_TIME;
         this._timer = new Timer(1000);
         this._timer.addEventListener(TimerEvent.TIMER,this.timerHandler);
         this._timer.start();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.stopTimer();
         super.onCloseBtnClick(param1);
      }
      
      private function timerHandler(param1:TimerEvent) : void
      {
         var _loc2_:Number = getTimer();
         this._leftTime = this.JINGJI_TIME - (_loc2_ - this._startTime) / 1000;
         if(this._leftTime <= 0)
         {
            this.stopTimer();
            this._leftTime = 0;
         }
         this._leftTime = this._leftTime < 0 ? 0 : this._leftTime;
         var _loc3_:int = this._leftTime / 60;
         var _loc4_:int = this._leftTime % 60;
         if(this._myInfo)
         {
            this._descStr = CN.replaceString(LangUtil.get("KUAFU_JINGJI_DAOJISHI"),_loc3_,_loc4_,this._myInfo.everyMinuteExp,this._myInfo.everyMinuteZq);
         }
         else
         {
            this._descStr = CN.replaceString(LangUtil.get("KUAFU_JINGJI_DAOJISHI"),_loc3_,_loc4_,0,0);
         }
         this.updateText();
      }
      
      private function updateText() : void
      {
         var _loc1_:Number = this._textField.verticalPosition;
         this._textField.htmlText = this._infoStr + "\r" + this._descStr;
         CallaterManager.callater(this.callaterUpdateScrollPosition,_loc1_);
      }
      
      private function expandHandler(param1:MouseEvent) : void
      {
         this._expandBtn.selected = !this._expandBtn.selected;
         background.visible = this._textField.visible = this._openBtn.visible = this._expandBtn.selected;
         if(!this._expandBtn.selected)
         {
            this._expandBtn.x = 0;
            this._expandBtn.y = 0;
         }
         else
         {
            this._expandBtn.x = width - this._expandBtn.width - 5;
            this._expandBtn.y = 5;
            DepthManager.bringToTop(this);
         }
      }
      
      private function createChildren() : void
      {
         background = new MessageTipPane2_background();
         background.width = 306;
         background.height = 310;
         addChild(background);
         this._expandBtn = new BranchButton();
         this._expandBtn.selected = true;
         this._expandBtn.x = width - this._expandBtn.width - 5;
         this._expandBtn.y = 5;
         this._textField = new TextArea2();
         this._textField.paddingH = 8;
         this._textField.leading = 4;
         this._textField.x = 2;
         this._textField.y = this._expandBtn.y + this._expandBtn.height;
         this._textField.setSize(background.width,height - 44);
         this._textField.hasGlow = true;
         addChild(this._textField);
         addChild(this._expandBtn);
         this._expandBtn.addEventListener(MouseEvent.CLICK,this.expandHandler);
         this._openBtn = BaseUtil.getButton(LangUtil.get("KUAFU_OPENPACKAGE_BUTTON_NAME"));
         this._openBtn.x = (background.width - this._openBtn.width) / 2;
         this._openBtn.y = background.height - this._openBtn.height - 5;
         addChild(this._openBtn);
         this._openBtn.addEventListener(MouseEvent.CLICK,this.openPacakgeHandler);
      }
      
      private function callaterUpdateScrollPosition(param1:Number) : void
      {
         this._textField.verticalPosition = param1;
      }
      
      public function init() : void
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.War3V3,"time");
         if(_loc1_)
         {
            this.JINGJI_TIME = _loc1_.matchTime;
         }
         this.resize();
         this.startTimer();
      }
      
      public function setData(param1:War3V3Statics) : void
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:PlayerStatics = null;
         if(param1)
         {
            this._data = param1;
            _loc2_ = "";
            _loc3_ = "";
            _loc4_ = this._data.arr ? int(this._data.arr.length) : 0;
            _loc5_ = 0;
            _loc6_ = 0;
            _loc7_ = 0;
            while(_loc7_ < _loc4_)
            {
               _loc8_ = this._data.arr[_loc7_];
               if(_loc8_.playerId == API.dataCenter.stats.id)
               {
                  this._myInfo = _loc8_;
               }
               if(_loc8_.team == KuaFuManager.YELLOW_TEAM)
               {
                  _loc6_ += _loc8_.fame;
                  _loc3_ += "\r  " + CN.replaceString(LangUtil.get("KUAFU_JINGJI_PLAYER_RESULT"),_loc8_.playName,_loc8_.killCount,_loc8_.beKilledCount,_loc8_.flagOccupated);
               }
               else
               {
                  _loc5_ += _loc8_.fame;
                  _loc2_ += "\r  " + CN.replaceString(LangUtil.get("KUAFU_JINGJI_PLAYER_RESULT"),_loc8_.playName,_loc8_.killCount,_loc8_.beKilledCount,_loc8_.flagOccupated);
               }
               _loc7_++;
            }
            _loc2_ = CN.replaceString(LangUtil.get("KUAFU_JINGJI_LANDUI_JIFEN"),_loc5_,this._data.blueFlagCnt) + _loc2_ + "\r";
            _loc3_ = CN.replaceString(LangUtil.get("KUAFU_JINGJI_HUANGDUI_JIFEN"),_loc6_,this._data.yellowFlagCnt) + _loc3_ + "\r";
            this._infoStr = "<font color=\'#fff000\'>" + _loc3_ + "</font><font color=\'#1e90ff\'>\r" + _loc2_ + "</font>";
            this.updateText();
         }
      }
      
      override public function resize() : void
      {
         x = 2;
         y = 90;
      }
      
      private function stopTimer() : void
      {
         if(this._timer)
         {
            this._timer.stop();
            this._timer.removeEventListener(TimerEvent.TIMER,this.timerHandler);
            this._timer = null;
         }
      }
   }
}

