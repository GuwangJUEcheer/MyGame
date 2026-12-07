package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.TimerManager;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.DepthManager;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.events.MouseEvent;
   import flash.utils.getTimer;
   
   public class ZhongRenDescriptionWindow extends MWindow
   {
      
      private var _expandBtn:MButton3;
      
      private var _textField:TextArea2;
      
      private var _startTime:Number;
      
      private var _leftTime:Number;
      
      private var _openBtn:MButton3;
      
      public function ZhongRenDescriptionWindow()
      {
         super();
         isRespondESCKey = false;
         this.createChildren();
      }
      
      private function openPacakgeHandler(param1:MouseEvent) : void
      {
         KuaFuManager.getInstance().showKuaFuPackageWindow();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         TimerManager.getInstance().remove(this.timerHandler);
         super.onCloseBtnClick(param1);
      }
      
      private function timerHandler() : void
      {
         var _loc1_:Number = getTimer();
         var _loc2_:int = this._leftTime - (_loc1_ - this._startTime) / 1000;
         if(_loc2_ <= 0)
         {
            TimerManager.getInstance().remove(this.timerHandler);
            _loc2_ = 0;
         }
         var _loc3_:int = _loc2_ / 60;
         var _loc4_:int = _loc2_ % 60;
         this._textField.htmlText = CN.replaceString(LangUtil.get("ZHONGREN_JINGJI_DESC"),_loc3_,_loc4_,0,0);
      }
      
      public function onWarWorldCup_getInvicible(param1:int) : void
      {
         this._leftTime = param1;
         this._startTime = getTimer();
         TimerManager.getInstance().add(this.timerHandler);
         this.timerHandler();
      }
      
      override public function resize() : void
      {
         x = 2;
         y = 90;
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
         background.height = 110;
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
   }
}

