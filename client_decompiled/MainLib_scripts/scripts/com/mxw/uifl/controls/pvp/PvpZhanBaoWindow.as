package com.mxw.uifl.controls.pvp
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.data.pk.BattleReportItem;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.TextArea2;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.geom.Point;
   import flash.text.TextField;
   
   public class PvpZhanBaoWindow extends MWindow
   {
      
      private var _okBtn:MButton3;
      
      private var _zhanBao:BattleReportItem;
      
      private var _textArea:TextArea2;
      
      public function PvpZhanBaoWindow()
      {
         super();
         this.createChildren();
         isDrag = true;
      }
      
      public function setZhanBao(param1:BattleReportItem) : void
      {
         this._zhanBao = param1;
         this._textArea.htmlText = PvpManager.getInstance().getZhanBao(param1);
      }
      
      private function clickLinkHandler(param1:TextEvent) : void
      {
         PvpManager.getInstance().showMenu(this.localToGlobal(new Point(this.mouseX,this.mouseY)),this._zhanBao);
      }
      
      private function createChildren() : void
      {
         background = new FamillyPopupWindowSkin();
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         title = LangUtil.get("PVP_ZHANBAO_TITLE");
         this._textArea = new TextArea2();
         this._textArea.setPosition(10,25);
         this._textArea.setSize(204,70);
         this._textArea.hasGlow = true;
         addChild(this._textArea);
         this._textArea.addEventListener(TextEvent.LINK,this.clickLinkHandler);
         this._okBtn = new MButtonF();
         this._okBtn.text = LangUtil.get("COMMON_OK");
         this._okBtn.x = (background.width - this._okBtn.width) / 2;
         this._okBtn.y = background.height - this._okBtn.height - 12;
         addChild(this._okBtn);
         this._okBtn.addEventListener(MouseEvent.CLICK,onCloseBtnClick);
      }
   }
}

