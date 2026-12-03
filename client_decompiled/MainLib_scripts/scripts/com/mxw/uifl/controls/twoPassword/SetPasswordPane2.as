package com.mxw.uifl.controls.twoPassword
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class SetPasswordPane2 extends UIWindow
   {
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var inputMailBg:Sprite;
      
      private var inputHandsetBg:Sprite;
      
      private var inputQQBg:Sprite;
      
      private var processLabel:MLabel;
      
      private var tishi:TextField;
      
      private var handsetLabel:MLabel;
      
      private var nextBtn:MButton3;
      
      private var inputQQ:TextField;
      
      private var inputMail:TextField;
      
      private var egisDatumLabel:MLabel;
      
      private var qqLabel:MLabel;
      
      private var inputHandset:TextField;
      
      private var contactLabel:MLabel;
      
      private var mailLabel:MLabel;
      
      public function SetPasswordPane2()
      {
         super(270,340);
      }
      
      private function createTextField(param1:int, param2:int = 20, param3:String = "input", param4:String = "center") : TextField
      {
         var _loc5_:TextFormat = new TextFormat();
         _loc5_.align = param4;
         _loc5_.color = 16777215;
         var _loc6_:TextField = new TextField();
         _loc6_.setTextFormat(_loc5_);
         _loc6_.defaultTextFormat = _loc5_;
         _loc6_.type = param3;
         _loc6_.width = param1;
         _loc6_.height = param2;
         addChild(_loc6_);
         return _loc6_;
      }
      
      private function doLayout() : void
      {
         this.background2.x = 6;
         this.background2.y = 40;
         this.background2.height = 260;
         this.background3.x = this.background2.x + 5;
         this.background3.y = this.background2.y + 5;
         this.background3.height = this.background2.height - 10;
         this.processLabel.x = this.background3.x + 5;
         this.processLabel.y = this.background3.y + 5;
         this.egisDatumLabel.x = this.processLabel.x;
         this.egisDatumLabel.y = this.processLabel.y + this.processLabel.height;
         this.contactLabel.x = this.processLabel.x;
         this.contactLabel.y = this.egisDatumLabel.y + this.egisDatumLabel.height;
         this.inputMailBg.x = this.background3.x + 75;
         this.inputMailBg.y = this.background3.y + 67;
         this.mailLabel.x = this.inputMailBg.x - this.mailLabel.width;
         this.mailLabel.y = this.inputMailBg.y + (this.inputMailBg.height - this.mailLabel.height) / 2;
         this.inputMail.x = this.inputMailBg.x;
         this.inputMail.y = this.mailLabel.y;
         this.inputHandsetBg.x = this.inputMailBg.x;
         this.inputHandsetBg.y = this.inputMailBg.y + this.inputMailBg.height + 10;
         this.handsetLabel.x = this.mailLabel.x;
         this.handsetLabel.y = this.inputHandsetBg.y + (this.inputHandsetBg.height - this.handsetLabel.height) / 2;
         this.inputHandset.x = this.inputHandsetBg.x;
         this.inputHandset.y = this.handsetLabel.y;
         this.inputQQBg.x = this.inputMailBg.x;
         this.inputQQBg.y = this.inputHandsetBg.y + this.inputHandsetBg.height + 10;
         this.qqLabel.x = this.mailLabel.x;
         this.qqLabel.y = this.inputQQBg.y + (this.inputQQBg.height - this.qqLabel.height) / 2;
         this.inputQQ.x = this.inputQQBg.x;
         this.inputQQ.y = this.qqLabel.y;
         this.tishi.x = this.background3.x;
         this.tishi.y = this.inputQQBg.y + this.inputQQBg.height + 15;
         this.nextBtn.x = (background.width - this.nextBtn.width) / 2;
         this.nextBtn.y = this.background2.y + this.background2.height + 5;
      }
      
      override protected function createChildren() : void
      {
         this.background2 = new MYellow_background();
         this.background2.width = background.width - 12;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.width = this.background2.width - 10;
         addChild(this.background3);
         this.inputMailBg = new MTextInput_background();
         this.inputMailBg.width = 123;
         this.inputMailBg.height = 23;
         addChild(this.inputMailBg);
         this.inputHandsetBg = new MTextInput_background();
         this.inputHandsetBg.width = 123;
         this.inputHandsetBg.height = 23;
         addChild(this.inputHandsetBg);
         this.inputQQBg = new MTextInput_background();
         this.inputQQBg.width = 123;
         this.inputQQBg.height = 23;
         addChild(this.inputQQBg);
         this.processLabel = this.createLabel(LangUtil.get("SEPPASSWORDPANE_2_TEXT_1"),this.background3.width);
         this.egisDatumLabel = this.createLabel(LangUtil.get("SEPPASSWORDPANE_2_TEXT_2"),this.background3.width);
         this.contactLabel = this.createLabel(LangUtil.get("SEPPASSWORDPANE_2_TEXT_3"),this.background3.width);
         this.mailLabel = this.createLabel(LangUtil.get("SEPPASSWORDPANE_2_TEXT_4"),65);
         this.handsetLabel = this.createLabel(LangUtil.get("SEPPASSWORDPANE_2_TEXT_5"),65);
         this.qqLabel = this.createLabel(LangUtil.get("SEPPASSWORDPANE_2_TEXT_6"),65);
         this.inputMail = this.createTextField(this.inputMailBg.width,20);
         this.inputHandset = this.createTextField(this.inputMailBg.width,20);
         this.inputHandset.restrict = "0123456789";
         this.inputQQ = this.createTextField(this.inputMailBg.width,20);
         this.inputQQ.restrict = "0123456789";
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.align = TextFormatAlign.CENTER;
         this.tishi = new TextField();
         this.tishi.mouseEnabled = this.tishi.selectable = false;
         this.tishi.wordWrap = this.tishi.multiline = true;
         this.tishi.width = this.background3.width;
         this.tishi.setTextFormat(_loc1_);
         this.tishi.defaultTextFormat = _loc1_;
         this.tishi.htmlText = LangUtil.get("SEPPASSWORDPANE_2_TEXT_7");
         this.tishi.height = this.tishi.textHeight + 6;
         this.tishi.filters = BaseUtil.getGlowFilter();
         addChild(this.tishi);
         this.nextBtn = new MButtonF();
         this.nextBtn.isScale9Grid = false;
         this.nextBtn.width = UIConfig.btn_width_three;
         this.nextBtn.text = LangUtil.get("NEXT_BTN_TEXT");
         this.nextBtn.addEventListener(MouseEvent.CLICK,this.onClickNext,false,0,true);
         addChild(this.nextBtn);
         this.doLayout();
         title = LangUtil.get("TWOPASSWORD_SAY_WINDOW_TITLE");
      }
      
      override public function initWindow() : void
      {
         this.inputMail.text = TwoPasswordManager.mail_Text;
         this.inputHandset.text = TwoPasswordManager.handset_Text;
         this.inputQQ.text = TwoPasswordManager.qq_Text;
      }
      
      private function createLabel(param1:String, param2:int, param3:String = "left") : MLabel
      {
         var _loc4_:MGlowLabel = new MGlowLabel();
         _loc4_.adjustContent = false;
         _loc4_.align = param3;
         _loc4_.htmlText = param1;
         _loc4_.width = param2;
         addChild(_loc4_);
         return _loc4_;
      }
      
      private function onClickNext(param1:MouseEvent) : void
      {
         if(TwoPasswordManager.mailRegExp.test(this.inputMail.text))
         {
            API.client.requestSecondLevelPassword_sendContactInfo(this.inputMail.text,this.inputHandset.text,this.inputQQ.text);
            TwoPasswordManager.mail_Text = this.inputMail.text;
            TwoPasswordManager.handset_Text = this.inputHandset.text;
            TwoPasswordManager.qq_Text = this.inputQQ.text;
            this.onCloseBtnClick(null);
         }
         else
         {
            API.ui.addNotice(LangUtil.get("SEPPASSWORDPANE_2_TEXT_8"));
         }
      }
   }
}

