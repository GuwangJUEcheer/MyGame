package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.events.MouseEvent;
   
   public class KuaFuServerListWindow extends UIWindow
   {
      
      private var _enterBtn:MButton3;
      
      private var _descField:TextArea2;
      
      public function KuaFuServerListWindow()
      {
         super(250,394,true);
      }
      
      private function enterBattleHandler(param1:MouseEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.KUAFU_CHANNEL_WINDOW);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this._descField = new TextArea2();
         this._descField.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._descField.y = _contentBg.y + UIConfig.BORDER_GAP;
         this._descField.setSize(_contentBg.width - UIConfig.BORDER_GAP * 2,_contentBg.height - UIConfig.BORDER_GAP * 2);
         addChild(this._descField);
         this._descField.hasGlow = true;
         this._descField.leading = 4;
         this._descField.htmlText = LangUtil.get("KUAFU_CHANNEL_DESC");
         this._enterBtn = BaseUtil.getButton(LangUtil.get("KUAFU_CHANNEL_TITLE"));
         this._enterBtn.x = (_width - this._enterBtn.width) / 2;
         this._enterBtn.y = _height - this._enterBtn.height - UIConfig.BORDER_GAP;
         addChild(this._enterBtn);
         this._enterBtn.addEventListener(MouseEvent.CLICK,this.enterBattleHandler);
      }
   }
}

