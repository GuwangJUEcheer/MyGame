package com.mxw.uifl.controls.vip
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.UIWindow;
   import flash.display.MovieClip;
   
   public class FaceBookChargeWindow extends UIWindow
   {
      
      private var _bgBackground:MYellow_background;
      
      private var _bg:MovieClip;
      
      public function FaceBookChargeWindow()
      {
         super(368,236,false);
         title = LangUtil.get("VIPWINDOW_TITLE");
         this.initUI();
      }
      
      private function initUI() : void
      {
         this._bgBackground = new MYellow_background();
         this._bgBackground.y = 38;
         this._bgBackground.x = UIConfig.CONTENT_GAP;
         this._bgBackground.width = _width - UIConfig.CONTENT_GAP * 2;
         this._bgBackground.height = _height - this._bgBackground.y - UIConfig.CONTENT_GAP;
         addChild(this._bgBackground);
         this._bg = new UISwfMovieClipAgent("UISwf_QuYouFaceBook_FaceBookIcon",true).mcIgnoreLoading;
         this._bg.x = this._bgBackground.x;
         this._bg.y = this._bgBackground.y;
         addChild(this._bg);
      }
   }
}

