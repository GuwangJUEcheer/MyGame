package com.mxw.uifl.controls
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MCountDownTimeLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.events.CountDownTimeEvent;
   
   public class WeishoulaixiWindow extends MWindow
   {
      
      private var saveUi:Array;
      
      private var _timeList:Array;
      
      public function WeishoulaixiWindow()
      {
         super();
         this._timeList = [];
         this.saveUi = [];
         isDrag = isRespondESCKey = false;
      }
      
      private function createUi() : void
      {
         var _loc2_:int = 0;
         var _loc3_:MCountDownTimeLabel = null;
         var _loc1_:int = int(this._timeList.length);
         this.saveUi = [];
         _loc2_ = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = new MCountDownTimeLabel();
            _loc3_.setTextFieldColor(UIConfig.UI_BLUE);
            _loc3_.y = -_loc2_ * _loc3_.height;
            _loc3_.addEventListener(CountDownTimeEvent.ISCOMPLETE,this.isComPlete);
            addChild(_loc3_);
            _loc3_.createCountDownBar(this._timeList[_loc2_].desc,this._timeList[_loc2_].time,1);
            this.saveUi.push(_loc3_);
            _loc2_++;
         }
      }
      
      private function doLayout() : void
      {
         var _loc1_:int = int(this.saveUi.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            this.saveUi[_loc2_].y = -_loc2_ * this.saveUi[_loc2_].height;
            _loc2_++;
         }
      }
      
      private function isComPlete(param1:CountDownTimeEvent) : void
      {
         this.removeId(param1.target as MCountDownTimeLabel);
      }
      
      public function setData(param1:Array) : void
      {
         this._timeList = param1;
         this.createUi();
      }
      
      private function removeId(param1:MCountDownTimeLabel) : void
      {
         if(Boolean(param1) && Boolean(param1.parent))
         {
            param1.parent.removeChild(param1);
         }
         var _loc2_:int = 0;
         while(_loc2_ < this.saveUi.length)
         {
            if(this.saveUi[_loc2_] == param1)
            {
               this.saveUi.splice(_loc2_,1);
            }
            _loc2_++;
         }
         param1 = null;
         this.doLayout();
         if(numChildren == 0)
         {
            this.onCloseBtnClick(null);
         }
      }
   }
}

