package com.mxw.uifl.controls.effort
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.events.EfforDesignationWindowEvent;
   import flash.events.MouseEvent;
   
   public class DachengEfforWindow extends UIWindow
   {
      
      private var _tabid:int;
      
      private var _index:int;
      
      private var useBtn:MButton3;
      
      private var effortWindowCell:EffortWindowCell;
      
      public function DachengEfforWindow()
      {
         super(432,137);
         this.init();
      }
      
      private function init() : void
      {
         addChild(closeBtn);
         title = CN.DACHENG_EFFOR_WINDOW_TITLE;
         this.effortWindowCell = new EffortWindowCell();
         this.effortWindowCell.x = 6;
         this.effortWindowCell.y = 30;
         this.effortWindowCell.setTextFieldX(180,168);
         this.effortWindowCell.removeEvent();
         addChild(this.effortWindowCell);
         this.useBtn = new MButtonF();
         this.useBtn.x = 355;
         this.useBtn.y = 82;
         this.useBtn.width = UIConfig.btn_width_four;
         this.useBtn.text = CN.DACHENG_EFFOR_WINDOW_USE_BTN;
         this.useBtn.addEventListener(MouseEvent.CLICK,this.onClickUseBtn);
         addChild(this.useBtn);
      }
      
      public function setData(param1:int, param2:int, param3:int) : void
      {
         this.effortWindowCell.removeEvent();
         this._tabid = param1;
         this._index = param2;
         var _loc4_:Object = new Object();
         _loc4_.data = StringTool.getChengJiuObj(param1,param2);
         _loc4_.curJindu = param3;
         this.effortWindowCell.data = _loc4_;
         if(_loc4_.data.title == null || _loc4_.data.title == "")
         {
            this.useBtn.visible = false;
         }
         else
         {
            this.useBtn.visible = true;
         }
      }
      
      private function onClickUseBtn(param1:MouseEvent) : void
      {
         var _loc3_:EfforDesignationWindowEvent = null;
         var _loc2_:Object = StringTool.getChengJiuObj(this._tabid,this._index);
         if(EfforDesignationWindow.efforName != _loc2_.title && (_loc2_.title != null || _loc2_.title != ""))
         {
            _loc3_ = new EfforDesignationWindowEvent(EfforDesignationWindowEvent.USE_DESIGNATION);
            _loc3_.tabid = this._tabid;
            _loc3_.startIndex = this._index;
            EventManager.dispatchEvent(_loc3_);
            onCloseBtnClick(null);
         }
      }
   }
}

