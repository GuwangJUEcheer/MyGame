package com.mxw.uifl.controls.equip
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class EquipKeYinHelpWindow extends MWindow
   {
      
      private var _helpPanel:DisplayObject;
      
      private var _closeBtn:MButton3;
      
      public function EquipKeYinHelpWindow()
      {
         super();
         this.createChildren();
      }
      
      private function loadCompeleteHandler(param1:Event) : void
      {
         if(param1)
         {
            this._closeBtn.visible = true;
            ProgressView.hideProgress(this);
            this._helpPanel.removeEventListener(Event.COMPLETE,this.loadCompeleteHandler);
         }
         graphics.clear();
         graphics.beginFill(0,0);
         graphics.drawRect(0,0,this._helpPanel.width,this._helpPanel.height);
         graphics.endFill();
         this._closeBtn.x = width - this._closeBtn.width - 4;
      }
      
      private function createChildren() : void
      {
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_KeYinHelp_Background",true);
         this._helpPanel = _loc1_.mcIgnoreLoading;
         addChild(this._helpPanel);
         this._closeBtn = new MWindowCloseBtnF();
         addChild(this._closeBtn);
         this._closeBtn.x = width - this._closeBtn.width - 4;
         this._closeBtn.y = 4;
         this._closeBtn.addEventListener(MouseEvent.CLICK,this.clickCloseBtnHandler);
         if(_loc1_.content)
         {
            this.loadCompeleteHandler(null);
         }
         else
         {
            graphics.clear();
            graphics.beginFill(0,0);
            graphics.drawRect(0,0,308,406);
            graphics.endFill();
            this._closeBtn.visible = false;
            this._helpPanel.addEventListener(Event.COMPLETE,this.loadCompeleteHandler);
            ProgressView.showProgress(this,0);
         }
      }
      
      private function clickCloseBtnHandler(param1:MouseEvent) : void
      {
         if(parent)
         {
            parent.removeChild(this);
         }
      }
   }
}

