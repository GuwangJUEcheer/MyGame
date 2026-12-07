package com.mxw.uifl.controls.activitytmp
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MCountDownTimeLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.CountDownTimeEvent;
   import flash.events.TextEvent;
   import flash.text.TextField;
   
   public class GuoQingLiBaoWindow extends MWindow
   {
      
      private var _timeList:Array;
      
      private var saveUi:Array;
      
      private var tf:TextField;
      
      public function GuoQingLiBaoWindow()
      {
         super();
         this.init();
         this._timeList = [];
         this.saveUi = [];
         isDrag = isRespondESCKey = false;
      }
      
      private function isComPlete(param1:CountDownTimeEvent) : void
      {
         this.removeId(param1.target as MCountDownTimeLabel);
         this.tf.htmlText = LangUtil.get("GUOQIANG_LIBAO_WINDOW_TIP");
         this.tf.addEventListener(TextEvent.LINK,this.onClickTf,false,0,true);
      }
      
      public function removeTfBtn() : void
      {
         this.tf.removeEventListener(TextEvent.LINK,this.onClickTf);
         removeChild(this.tf);
         API.ui.content.removeGuoQingLiBaoWindow();
      }
      
      public function setData(param1:Array) : void
      {
         this._timeList = param1;
         this.createUi();
      }
      
      private function init() : void
      {
         this.tf = new TextField();
         this.tf.height = 20;
         this.tf.width = 200;
         this.tf.x = 0;
         this.tf.y = 0;
         this.tf.filters = BaseUtil.getGlowFilter();
         this.tf.selectable = false;
         addChild(this.tf);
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
      
      private function createUi() : void
      {
         var _loc3_:MCountDownTimeLabel = null;
         var _loc1_:int = int(this._timeList.length);
         this.saveUi = [];
         var _loc2_:int = 0;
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
      
      private function onClickTf(param1:TextEvent) : void
      {
         API.client.requestGetZhongQiuLiBao();
      }
      
      private function removeId(param1:MCountDownTimeLabel) : void
      {
         removeChild(param1);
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

