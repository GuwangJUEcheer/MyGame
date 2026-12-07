package com.mxw.uifl.controls.spousal
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class ProposalWindow extends MWindow
   {
      
      private var proposaBtn:MButton3;
      
      private var proposaBottom:ProposaBottomWindow;
      
      private var cancelBtn:MButton3;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var infoBtn:MButton3;
      
      private var charInfo:CharInfoPane;
      
      private var tishiTf:MLabel;
      
      private var _isProposa:Boolean = false;
      
      public function ProposalWindow()
      {
         super();
         this.newBackground();
         this.newCharInfo();
         this.newBottom();
         this.newBtn();
         this.dolayout();
      }
      
      public function setHunjieAbility(param1:Array) : void
      {
         this.proposaBottom.setHunjieAbility(param1);
      }
      
      private function init() : void
      {
         this.charInfo.isProposa(this._isProposa);
         this.proposaBottom.isProposa(this._isProposa);
         if(this._isProposa)
         {
            title = LangUtil.get("PROPOSA_WINDOW_TITLE_OK");
            this.infoBtn.text = LangUtil.get("POPUP_QUERY");
            this.proposaBtn.text = LangUtil.get("PROPOSA_WINDOW_TONGYI_QIUHUN");
            this.cancelBtn.text = LangUtil.get("REMITCOPY_DECLINE");
            this.tishiTf.htmlText = LangUtil.get("PROPOSA_WINDOW_TA_WEINI_FENGXIAN_JIEZHI");
         }
         else
         {
            title = LangUtil.get("PROPOSA_WINDOW_TITLE");
            this.infoBtn.text = LangUtil.get("POPUP_QUERY");
            this.proposaBtn.text = LangUtil.get("PROPOSA_WINDOW_QIUHUN");
            this.cancelBtn.text = LangUtil.get("DIALOG_BTN_STOP_DIALOG");
            this.tishiTf.htmlText = LangUtil.get("PROPOSA_WINDOW_NI_XUEYAO_CHENGYI");
         }
      }
      
      private function onClickProposaBtn(param1:MouseEvent) : void
      {
         if(this._isProposa)
         {
            API.client.Friend_requestAcceptTa(ProposalWindowController2.getInstance().data.charId,ProposalWindowController2.getInstance().data.item);
         }
         else
         {
            if(ProposalWindowController.getInstance().duijieItem == null)
            {
               API.ui.content.noticePnl.addNotice(LangUtil.get("QINGFANGRU_DINGQINGDUIJIE"));
               return;
            }
            if(WeddingWindowController.getInstance().isWedding)
            {
               API.ui.content.noticePnl.addNotice(LangUtil.get("BUYAO_ZHAOSANBUSILE_NIYIJIEHUN"));
               return;
            }
            API.client.Friend_requestAddTa(ProposalWindowController.getInstance().data.charId,ProposalWindowController.getInstance().duijieItem.id);
            API.ui.content.noticePnl.addNotice(LangUtil.get("QIUHUN_QINGJIU_YIFANGCONG"));
            ProposalWindowController.getInstance().duijieItem = null;
         }
         this.onClickCancelBtn(null);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.hideInputCursor();
         super.onCloseBtnClick(null);
      }
      
      public function setHunjieEffect(param1:Array) : void
      {
         this.proposaBottom.setHunjieEffect(param1);
      }
      
      private function onClickCancelBtn(param1:MouseEvent) : void
      {
         if(this._isProposa)
         {
            API.client.Friend_requestRefuseTa(ProposalWindowController2.getInstance().data.charId);
         }
         this.onCloseBtnClick(null);
      }
      
      private function newBtn() : void
      {
         this.infoBtn = new MButtonF();
         this.infoBtn.width = UIConfig.btn_width_four;
         this.infoBtn.addEventListener(MouseEvent.CLICK,this.onClickInfoBtn,false,0,true);
         this.infoBtn.text = LangUtil.get("POPUP_QUERY");
         addChild(this.infoBtn);
         this.proposaBtn = new MButtonF();
         this.proposaBtn.width = UIConfig.btn_width_four;
         this.proposaBtn.addEventListener(MouseEvent.CLICK,this.onClickProposaBtn,false,0,true);
         addChild(this.proposaBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancelBtn,false,0,true);
         addChild(this.cancelBtn);
         this.infoBtn.isScale9Grid = this.proposaBtn.isScale9Grid = this.cancelBtn.isScale9Grid = false;
      }
      
      public function hideInputCursor() : void
      {
         this.proposaBottom.hideInputCursor();
      }
      
      public function set isProposa(param1:Boolean) : void
      {
         this._isProposa = param1;
         this.init();
      }
      
      private function onClickInfoBtn(param1:MouseEvent) : void
      {
         if(this._isProposa)
         {
            API.ui.clickCharacter(ProposalWindowController2.getInstance().data.charId);
         }
         else
         {
            API.ui.clickCharacter(ProposalWindowController.getInstance().data.charId);
         }
      }
      
      private function newCharInfo() : void
      {
         this.charInfo = new CharInfoPane();
         addChild(this.charInfo);
      }
      
      public function setData(param1:Object) : void
      {
         this.charInfo.setData(param1);
      }
      
      private function newBackground() : void
      {
         background = new MWindow_background();
         background.width = 388;
         addChild(background);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 40;
         this.background2.width = background.width - 12;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = this.background2.x + 5;
         this.background3.width = this.background2.width - 10;
         this.background3.height = 320;
         addChild(this.background3);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         title = LangUtil.get("PROPOSA_WINDOW_TITLE");
      }
      
      public function get isProposa() : Boolean
      {
         return this._isProposa;
      }
      
      private function newBottom() : void
      {
         this.tishiTf = BaseUtil.getLabel("",16777215,true);
         this.tishiTf.adjustContent = false;
         this.tishiTf.width = 380;
         this.tishiTf.height = 20;
         addChild(this.tishiTf);
         this.proposaBottom = new ProposaBottomWindow();
         addChild(this.proposaBottom);
      }
      
      private function dolayout() : void
      {
         this.charInfo.x = 30;
         this.charInfo.y = this.background2.y + 15;
         this.background3.y = this.charInfo.y + this.charInfo.height;
         this.background2.height = this.background3.height + 82;
         background.height = this.background2.height + 73;
         this.tishiTf.x = this.background3.x + 4;
         this.tishiTf.y = this.background3.y + 2;
         this.proposaBottom.x = this.tishiTf.x;
         this.proposaBottom.y = this.tishiTf.y + this.tishiTf.height + 4;
         this.proposaBtn.x = this.background2.x + (this.background2.width - this.proposaBtn.width) / 2;
         this.infoBtn.x = this.background2.x + (this.proposaBtn.x - this.background2.x - this.infoBtn.width) / 2;
         this.cancelBtn.x = this.proposaBtn.x + this.proposaBtn.width + (this.background2.x + this.background2.width - (this.proposaBtn.x + this.proposaBtn.width) - this.cancelBtn.width) / 2;
         this.infoBtn.y = this.proposaBtn.y = this.cancelBtn.y = this.background2.y + this.background2.height + 5;
      }
      
      public function setYupeiItemData(param1:Object) : void
      {
         this.proposaBottom.setYupeiItemData(param1);
      }
   }
}

