package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.controls.component.LeafBorder;
   
   public class ZhongRenRuleWindow extends MWindow
   {
      
      private var _textArea:TextArea2;
      
      private var _contentBg:LeafBorder;
      
      public function ZhongRenRuleWindow()
      {
         super();
         this.createChildren();
      }
      
      override public function get width() : Number
      {
         return background.width;
      }
      
      override public function get height() : Number
      {
         return background.height;
      }
      
      private function createChildren() : void
      {
         background = new MessageTipPane2_background();
         background.width = 657;
         background.height = 400;
         addChild(background);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this._contentBg = new LeafBorder(30);
         this._contentBg.setSize(background.width - UIConfig.CONTENT_GAP * 2,background.height - UIConfig.CONTENT_GAP - 32);
         this._contentBg.setPosition(UIConfig.CONTENT_GAP,32);
         this._contentBg.labelText = LangUtil.get("ZHONGREN_RULE_BUTTON_NAME");
         addChild(this._contentBg);
         this._textArea = new TextArea2();
         this._textArea.hasGlow = true;
         this._textArea.setSize(this._contentBg.width,this._contentBg.height - 10);
         this._textArea.setPosition(this._contentBg.x,this._contentBg.y + 10);
         addChild(this._textArea);
         var _loc1_:Object = ImgUtil.getImg(ImgType.WarWorldcup,"notice");
         if(_loc1_)
         {
            this._textArea.htmlText = _loc1_["0"];
         }
         drawWindowLayout();
      }
   }
}

