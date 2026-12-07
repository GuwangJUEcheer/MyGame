package com.mxw.uifl.controls.troop
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.utils.ChatUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   
   public class LeaveWordWindow extends MWindow
   {
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var cancelBtn:MButton3;
      
      private var tishiTf:MLabel;
      
      private var leaveWordTf:TextField;
      
      private var addBtn:MButton3;
      
      public function LeaveWordWindow()
      {
         super();
         this.createUi();
         this.newBtn();
         this.dolayout();
      }
      
      private function onClickCancelBtn(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.leaveWordTf.text = "";
         PopUpMananger.removeWindow(this);
      }
      
      private function newBackground() : void
      {
         background = new MWindow_background();
         background.width = 300;
         background.height = 164;
         addChild(background);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 40;
         this.background2.width = background.width - 12;
         this.background2.height = 92;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = this.background2.x + 5;
         this.background3.width = this.background2.width - 10;
         this.background3.height = 63;
         addChild(this.background3);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         title = LangUtil.get("CONSOR_CELL_PANE_XINZENG_GAOBAI");
      }
      
      private function createUi() : void
      {
         this.newBackground();
         this.tishiTf = BaseUtil.getLabel(LangUtil.get("LEAVE_WORD_WINDOW_DUITA_SHUO"),16777215,true);
         this.tishiTf.height = 20;
         this.tishiTf.width = this.background2.width;
         this.tishiTf.adjustContent = false;
         addChild(this.tishiTf);
         this.leaveWordTf = new TextField();
         this.leaveWordTf.type = TextFieldType.INPUT;
         this.leaveWordTf.filters = BaseUtil.getGlowFilter();
         this.leaveWordTf.wordWrap = this.leaveWordTf.multiline = true;
         this.leaveWordTf.textColor = 16777215;
         this.leaveWordTf.maxChars = ChatUtil.INPUT_MAX_CHARS;
         addChild(this.leaveWordTf);
      }
      
      private function dolayout() : void
      {
         this.tishiTf.x = this.background2.x + 4;
         this.tishiTf.y = this.background2.y + 2;
         this.background3.y = this.tishiTf.y + this.tishiTf.height;
         this.leaveWordTf.x = this.background3.x + 2;
         this.leaveWordTf.y = this.background3.y + 2;
         this.leaveWordTf.width = this.background3.width - 2;
         this.leaveWordTf.height = this.background3.height - 2;
         this.addBtn.x = this.background2.x + (this.background2.width - this.addBtn.width - this.cancelBtn.width) / 3;
         this.addBtn.y = this.background2.y + this.background2.height + 5;
         this.cancelBtn.x = this.addBtn.x + this.addBtn.width + (this.background2.width - this.addBtn.width - this.cancelBtn.width) / 3;
         this.cancelBtn.y = this.addBtn.y;
      }
      
      private function sendMsg() : void
      {
         var _loc1_:String = this.leaveWordTf.text;
         if(_loc1_.length == 0)
         {
            return;
         }
         if(ConsorPaneController.getInstance().chatMsgListData.length >= ConsorPaneController.DEFAULT_SHOW_CHAT_COUNT)
         {
            API.ui.addNotice(LangUtil.get("ZHENQING_GAOBAI_DAYU_ZUIDAZHI"));
            return;
         }
         _loc1_ = ChatUtil.filterStr(_loc1_);
         API.client.Friend_requestSendMsg(_loc1_,null);
         this.leaveWordTf.text = "";
      }
      
      private function newBtn() : void
      {
         this.addBtn = new MButtonF();
         this.addBtn.width = UIConfig.btn_width_two;
         this.addBtn.text = LangUtil.get("LEAVE_WORD_WINDOW_XINZENG");
         this.addBtn.addEventListener(MouseEvent.CLICK,this.onClickAddBtn,false,0,true);
         addChild(this.addBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.text = LangUtil.get("COMMON_CANCEL");
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancelBtn,false,0,true);
         addChild(this.cancelBtn);
      }
      
      private function onClickAddBtn(param1:MouseEvent) : void
      {
         this.sendMsg();
      }
   }
}

