package com.mxw.uifl.controls.muyedazhan
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class MGlowBtn extends Sprite
   {
      
      public static const SELECTED_BUTTON:String = "selectedButton";
      
      private var _btnLabel:MGlowLabel;
      
      private var _btnSkin:Sprite;
      
      public function MGlowBtn()
      {
         super();
         this._btnLabel = new MGlowLabel();
         this._btnLabel.setSize(UIConfig.btn_width_four,25);
         this._btnLabel.setPosition(5,1);
         this._btnLabel.color = UIConfig.UI_WHITE;
         addChild(this._btnLabel);
         this._btnSkin = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdtab",true).mcIgnoreLoading;
         addChild(this._btnSkin);
         this._btnSkin.visible = false;
         addEventListener(MouseEvent.CLICK,this.onClickHandler,false,0,true);
      }
      
      private function onClickHandler(param1:MouseEvent) : void
      {
         this._btnLabel.color = UIConfig.UI_YELLOW;
         this._btnSkin.visible = true;
         dispatchEvent(new Event(SELECTED_BUTTON));
      }
      
      public function resetStat() : void
      {
         this._btnLabel.color = UIConfig.UI_WHITE;
         this._btnSkin.visible = false;
      }
      
      public function set defaultSelect(param1:Boolean) : void
      {
         if(param1)
         {
            this.onClickHandler(null);
         }
         else
         {
            this.resetStat();
         }
      }
      
      public function set setLabel(param1:String) : void
      {
         this._btnLabel.text = param1;
      }
   }
}

