package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.events.Event;
   
   public class KuaFuHelpWindow extends MWindow
   {
      
      private var _helpImage:DisplayObject;
      
      public function KuaFuHelpWindow()
      {
         super();
         isDrag = false;
         this.loadHelpImage();
      }
      
      private function loadHelpImage() : void
      {
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_KuaFu_Help",true);
         this._helpImage = _loc1_.mcIgnoreLoading;
         addChild(this._helpImage);
         if(_loc1_.content)
         {
            this.createChildren();
         }
         else
         {
            graphics.clear();
            graphics.beginFill(0,0);
            graphics.drawRect(0,0,668,522);
            graphics.endFill();
            this._helpImage.addEventListener(Event.COMPLETE,this.createChildren);
            ProgressView.showProgress(this);
         }
      }
      
      private function createChildren(param1:Event = null) : void
      {
         if(param1)
         {
            ProgressView.hideProgress(this);
            this._helpImage.removeEventListener(Event.COMPLETE,this.createChildren);
         }
         graphics.clear();
         graphics.beginFill(0,0);
         graphics.drawRect(0,0,this._helpImage.width,this._helpImage.height);
         graphics.endFill();
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         closeBtn.x = width - closeBtn.width - 4;
         closeBtn.y = 4;
         drawWindowLayout();
      }
   }
}

