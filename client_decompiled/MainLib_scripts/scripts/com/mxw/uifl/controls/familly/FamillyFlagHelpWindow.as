package com.mxw.uifl.controls.familly
{
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MWindow;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class FamillyFlagHelpWindow extends MWindow
   {
      
      private var _checkBox:MCheckBox;
      
      private var _enterBtn:MButton3;
      
      private var _helpImage:DisplayObject;
      
      public function FamillyFlagHelpWindow()
      {
         super();
         isDrag = false;
         this.loadHelpImage();
      }
      
      private function clickBtnHandler(param1:MouseEvent) : void
      {
         FamillyManager.getInstance().showWindow(UIConfig.FAMILLY_FLAG_WINDOW,false);
         onCloseBtnClick(null);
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
         this._checkBox = new MCheckBoxF();
         this._checkBox.isScale9Grid = false;
         this._checkBox.width = 200;
         this._checkBox.selected = CharacterConfig.getInstance().banghuiAutoEnterFlagWindow;
         addChild(this._checkBox);
         this._checkBox.x = 12;
         this._checkBox.text = CN.FAMILLY_FLAGHELP_WINDOW_CHECKBOX;
         this._checkBox.y = height - this._checkBox.height - UIConfig.BORDER_GAP;
         this._enterBtn = new MButtonF();
         this._enterBtn.width = 108;
         this._enterBtn.text = CN.FAMILLY_FLAGHELP_WINDOW_ENTER;
         addChild(this._enterBtn);
         this._enterBtn.x = (width - this._enterBtn.width) / 2;
         this._enterBtn.y = this._checkBox.y;
         this._checkBox.addEventListener(MouseEvent.CLICK,this.clickCheckBoxHandler);
         this._enterBtn.addEventListener(MouseEvent.CLICK,this.clickBtnHandler);
      }
      
      private function loadHelpImage() : void
      {
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_FlagHelp_Background",true);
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
            graphics.drawRect(0,0,642,426);
            graphics.endFill();
            this._helpImage.addEventListener(Event.COMPLETE,this.createChildren);
            ProgressView.showProgress(this);
         }
      }
      
      private function clickCheckBoxHandler(param1:MouseEvent) : void
      {
         CharacterConfig.getInstance().banghuiAutoEnterFlagWindow = this._checkBox.selected;
         CharacterConfig.getInstance().synch();
      }
   }
}

