package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.war.WarWorldcupResultInfo;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.LeafBorder;
   import flash.events.MouseEvent;
   
   public class ZhongRenZhuWeiWindow extends MWindow
   {
      
      private var _checkBox:MCheckBox;
      
      private var _zhuWeiBtn:MButton3;
      
      private var _textArea:TextArea2;
      
      public var zhuWeiData:WarWorldcupResultInfo;
      
      private var _contentBg:LeafBorder;
      
      public function ZhongRenZhuWeiWindow()
      {
         super();
         this.createChildren();
      }
      
      private function clickCheckBoxHandler(param1:MouseEvent) : void
      {
         KuaFuManager.getInstance().isPopupZhuWeiView = !this._checkBox.selected;
      }
      
      private function zhuWeiHandler(param1:MouseEvent) : void
      {
         if(this.zhuWeiData)
         {
            API.client.requestWarWorldcup_zhuWei(this.zhuWeiData.charId);
         }
         onCloseBtnClick(null);
      }
      
      private function createChildren() : void
      {
         background = new MessageTipPane2_background();
         background.width = 270;
         background.height = 200;
         addChild(background);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this._contentBg = new LeafBorder(30);
         this._contentBg.setSize(background.width - UIConfig.CONTENT_GAP * 2,background.height - 62);
         this._contentBg.setPosition(UIConfig.CONTENT_GAP,32);
         this._contentBg.labelText = LangUtil.get("ZHONGREN_ZHUWEI_TITLE");
         addChild(this._contentBg);
         this._textArea = new TextArea2();
         this._textArea.hasGlow = true;
         this._textArea.setSize(this._contentBg.width,this._contentBg.height - 10);
         this._textArea.setPosition(this._contentBg.x,this._contentBg.y + 10);
         this._textArea.htmlText = LangUtil.get("ZHONGREN_ZHUWEI_DESC");
         addChild(this._textArea);
         this._checkBox = new MCheckBoxF();
         this._checkBox.x = this._contentBg.x;
         this._checkBox.y = this._contentBg.y + this._contentBg.height + 4;
         this._checkBox.text = LangUtil.get("ZHONGREN_ZHUWEI_CHECK_TEXT");
         this._checkBox.textColor = UIConfig.UI_GREEN;
         addChild(this._checkBox);
         this._checkBox.addEventListener(MouseEvent.CLICK,this.clickCheckBoxHandler);
         this._zhuWeiBtn = BaseUtil.getButton(LangUtil.get("ZHONGREN_ZHUWEI_QUEDING_BUTTON_NAME"));
         this._zhuWeiBtn.x = background.width - this._zhuWeiBtn.width - UIConfig.CONTENT_GAP;
         this._zhuWeiBtn.y = this._checkBox.y;
         addChild(this._zhuWeiBtn);
         this._zhuWeiBtn.addEventListener(MouseEvent.CLICK,this.zhuWeiHandler);
         drawWindowLayout();
      }
   }
}

