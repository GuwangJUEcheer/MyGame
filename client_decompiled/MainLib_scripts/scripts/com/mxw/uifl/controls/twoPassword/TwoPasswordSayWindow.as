package com.mxw.uifl.controls.twoPassword
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.UIWindow;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class TwoPasswordSayWindow extends UIWindow
   {
      
      private var updatePassword:MButton3;
      
      private var background3:Sprite;
      
      private var unchainLook:MButton3;
      
      private var tf:TextField;
      
      private var background2:Sprite;
      
      private var setPassword:MButton3;
      
      public function TwoPasswordSayWindow()
      {
         super(384,382);
      }
      
      override public function initWindow() : void
      {
         this.updateView();
      }
      
      public function updateView() : void
      {
         this.unchainLook.enabled = TwoPasswordManager.isSetPasswordType == TwoPasswordManager.setPasswordType_2 && !TwoPasswordManager.isunchainLook;
         this.updatePassword.enabled = TwoPasswordManager.isSetPasswordType == TwoPasswordManager.setPasswordType_2;
         this.setPassword.text = TwoPasswordManager.isSetPasswordType == TwoPasswordManager.setPasswordType_2 ? LangUtil.get("DELETE_PASSWORD") : LangUtil.get("SETPASSWORD_BTN_TEXT");
      }
      
      private function onClickUpdatePassword(param1:MouseEvent) : void
      {
         API.client.requestSecondLevelPassword_requestModifyPassword();
         this.onCloseBtnClick(null);
      }
      
      private function onClickSetPassword(param1:MouseEvent) : void
      {
         if(TwoPasswordManager.isSetPasswordType == TwoPasswordManager.setPasswordType_2)
         {
            API.client.requestSecondLevelPassword_requestDeletePassword();
         }
         else
         {
            API.ui.content.reverseDisplay(UIConfig.SETPASSWORD_PANE1);
         }
         this.onCloseBtnClick(null);
      }
      
      private function doLayout() : void
      {
         var _loc1_:int = 0;
         this.background2.x = 6;
         this.background2.y = 40;
         this.background3.x = this.background2.x + 5;
         this.background3.y = this.background2.y + 5;
         this.tf.x = this.background3.x + 5;
         this.tf.y = this.background3.y + 5;
         this.background3.height = this.tf.height + 10;
         this.background2.height = this.background3.height + 10;
         _loc1_ = (background.width - this.setPassword.width * 3) / 4;
         this.setPassword.x = _loc1_;
         this.setPassword.y = this.background2.y + this.background2.height + 5;
         this.unchainLook.x = this.setPassword.x + this.setPassword.width + _loc1_;
         this.unchainLook.y = this.setPassword.y;
         this.updatePassword.x = this.unchainLook.x + this.setPassword.width + _loc1_;
         this.updatePassword.y = this.setPassword.y;
         background.height = this.setPassword.y + this.setPassword.height + 5;
         setSize(background.width,background.height);
         title = LangUtil.get("TWOPASSWORD_SAY_WINDOW_TITLE");
      }
      
      override protected function createChildren() : void
      {
         this.background2 = new MYellow_background();
         this.background2.width = background.width - 12;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.width = this.background2.width - 10;
         addChild(this.background3);
         this.tf = new TextField();
         this.tf.mouseEnabled = this.tf.selectable = false;
         this.tf.wordWrap = this.tf.multiline = true;
         this.tf.width = this.background2.width - 8;
         this.tf.htmlText = LangUtil.get("TWOPASSWORDSAY_WINDOW_TF_TEXT");
         this.tf.height = this.tf.textHeight + 6;
         addChild(this.tf);
         this.setPassword = new MButtonF();
         this.setPassword.isScale9Grid = false;
         this.setPassword.width = UIConfig.btn_width_four;
         this.setPassword.text = LangUtil.get("SETPASSWORD_BTN_TEXT");
         this.setPassword.addEventListener(MouseEvent.CLICK,this.onClickSetPassword,false,0,true);
         addChild(this.setPassword);
         this.unchainLook = new MButtonF();
         this.unchainLook.isScale9Grid = false;
         this.unchainLook.width = UIConfig.btn_width_four;
         this.unchainLook.text = LangUtil.get("UNCHAINLOOK_BTN_TEXT");
         this.unchainLook.addEventListener(MouseEvent.CLICK,this.onClickUnchainLook,false,0,true);
         addChild(this.unchainLook);
         this.updatePassword = new MButtonF();
         this.updatePassword.isScale9Grid = false;
         this.updatePassword.width = UIConfig.btn_width_four;
         this.updatePassword.text = LangUtil.get("UPDATEPASSWORD_BTN_TEXT");
         this.updatePassword.addEventListener(MouseEvent.CLICK,this.onClickUpdatePassword,false,0,true);
         addChild(this.updatePassword);
         this.doLayout();
      }
      
      private function onClickUnchainLook(param1:MouseEvent) : void
      {
         API.ui.content.showUnchainLookWindow();
         this.onCloseBtnClick(null);
      }
   }
}

