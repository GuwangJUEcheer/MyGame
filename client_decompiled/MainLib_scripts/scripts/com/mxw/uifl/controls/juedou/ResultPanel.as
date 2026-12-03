package com.mxw.uifl.controls.juedou
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.ProgramButton;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   
   public class ResultPanel extends Sprite
   {
      
      private var _closeBtn:ProgramButton;
      
      private var _bg:MovieClip;
      
      private var _exp:int;
      
      private var _jifenLabel:MGlowLabel;
      
      private var _jifen:int;
      
      private var _expLabel:MGlowLabel;
      
      private var _iswin:Boolean;
      
      private var _ok:MovieClip;
      
      private var win:Sprite;
      
      private var fail:Sprite;
      
      public function ResultPanel()
      {
         super();
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_JueDou_resultBg") as Class;
         this._bg = new _loc1_() as MovieClip;
         this._bg.width = 750;
         addChild(this._bg);
         var _loc2_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_JueDou_ShiBai") as Class;
         this.fail = new _loc2_() as Sprite;
         this.fail.x = (this.width - this.fail.width) / 2;
         this.fail.y = 4 * UIConfig.BORDER_GAP - 25;
         addChild(this.fail);
         var _loc3_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_JueDou_ShengLi") as Class;
         this.win = new _loc3_() as Sprite;
         this.win.x = (this.width - this.win.width) / 2;
         this.win.y = 4 * UIConfig.BORDER_GAP - 25;
         addChild(this.win);
         this._closeBtn = new ProgramButton();
         this._closeBtn.style = {"upSkin":"UISwf_JueDou_btnBg"};
         addChild(this._closeBtn);
         this._closeBtn.x = (this.width - this._closeBtn.width) / 2;
         this._closeBtn.y = this.height - this._closeBtn.height - 20;
         this._closeBtn.addEventListener(MouseEvent.CLICK,this.onCloseHandler,false,0,true);
         var _loc4_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_JueDou_ok") as Class;
         this._ok = new _loc4_() as MovieClip;
         this._ok.x = (this._closeBtn.width - this._ok.width) / 2;
         this._ok.y = (this._closeBtn.height - this._ok.height) / 2;
         this._closeBtn.addChild(this._ok);
         this._expLabel = new MGlowLabel();
         this._expLabel.adjustContent = false;
         this._expLabel.setSize(100,20);
         this._expLabel.setPosition((this.width - this.fail.width) / 2 - 10,this._closeBtn.y - 70);
         addChild(this._expLabel);
         this._jifenLabel = new MGlowLabel();
         this._jifenLabel.adjustContent = false;
         this._jifenLabel.setSize(100,20);
         this._jifenLabel.setPosition(this._expLabel.x + this._expLabel.width + 50,this._expLabel.y);
         addChild(this._jifenLabel);
         this.updateView(this._iswin,this._exp,this._jifen);
      }
      
      private function onCloseHandler(param1:MouseEvent) : void
      {
         if(this.parent)
         {
            this.destroy();
            this.parent.removeChild(this);
         }
      }
      
      public function destroy() : void
      {
         this._closeBtn.removeEventListener(MouseEvent.CLICK,this.onCloseHandler);
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      public function updateView(param1:Boolean, param2:int, param3:int) : void
      {
         this._iswin = param1;
         this._exp = param2;
         this._jifen = param3;
         if(!this.fail)
         {
            return;
         }
         this.fail.visible = this.win.visible = false;
         if(param1)
         {
            this.win.visible = true;
         }
         else
         {
            this.fail.visible = true;
         }
         this._expLabel.htmlText = CN.replaceString(LangUtil.get("JUEDOU_RESULT_EXP"),param2);
         this._jifenLabel.htmlText = CN.replaceString(LangUtil.get("JUEDOU_RESULT_JIFEN"),param3);
      }
   }
}

