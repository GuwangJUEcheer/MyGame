package com.mxw.uifl.controls.twoPassword
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class SetPasswordPane1 extends UIWindow
   {
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var inputPas:TextField;
      
      private var processLabel:MLabel;
      
      private var inputPasLabel:MLabel;
      
      private var inputPasBg:Sprite;
      
      private var tishi:MLabel;
      
      private var inputPasLabelKo:MLabel;
      
      private var inputPasBgKo:Sprite;
      
      private var nextBtn:MButton3;
      
      private var inputPasKo:TextField;
      
      public function SetPasswordPane1()
      {
         super(270,340);
      }
      
      private function onClickNext(param1:MouseEvent) : void
      {
         if(this.inputPas.text != this.inputPasKo.text)
         {
            API.ui.addNotice(LangUtil.get("SEPPASSWORDPANE_1_TEXT_6"));
         }
         else
         {
            API.client.requestSecondLevelPassword_addPasswordFirstTime(this.inputPas.text,this.inputPasKo.text);
            TwoPasswordManager.twoPassword = this.inputPas.text;
            this.onCloseBtnClick(null);
         }
      }
      
      private function onInputpasOK(param1:Event) : void
      {
         if(this.inputPas.text.length < TwoPasswordManager.minChars || this.inputPasKo.text.length < TwoPasswordManager.minChars)
         {
            this.nextBtn.enabled = false;
         }
         else
         {
            this.nextBtn.enabled = true;
         }
      }
      
      public function updateView() : void
      {
         this.inputPas.text = "";
         this.inputPasKo.text = "";
         if(this.inputPas.text.length < TwoPasswordManager.minChars || this.inputPasKo.text.length < TwoPasswordManager.minChars)
         {
            this.nextBtn.enabled = false;
         }
         else
         {
            this.nextBtn.enabled = true;
         }
         if(TwoPasswordManager.isSetPasswordType == TwoPasswordManager.setPasswordType_1)
         {
            this.processLabel.htmlText = LangUtil.get("SEPPASSWORDPANE_1_TEXT_1");
            this.nextBtn.text = LangUtil.get("NEXT_BTN_TEXT");
         }
         if(TwoPasswordManager.isSetPasswordType == TwoPasswordManager.setPasswordType_3)
         {
            this.processLabel.htmlText = LangUtil.get("SEPPASSWORDPANE_1_TEXT_5");
            this.nextBtn.text = LangUtil.get("WANCHENG");
         }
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
         var _loc1_:int = (this.background3.height - this.inputPasBg.height * 2 - 78) / 2;
         this.inputPasBg.x = this.background3.x + (this.background3.width - this.inputPasBg.width) / 2;
         this.inputPasBg.y = this.background3.y + _loc1_;
         this.inputPas.x = this.inputPasBg.x;
         this.inputPas.y = this.inputPasBg.y + 1;
         this.inputPasLabel.x = this.background3.x;
         this.inputPasLabel.y = this.inputPasBg.y - this.inputPasBg.height - 15;
         this.inputPasBgKo.x = this.inputPasBg.x;
         this.inputPasBgKo.y = this.inputPasBg.y + this.inputPasBg.height + 78;
         this.inputPasKo.x = this.inputPasBgKo.x;
         this.inputPasKo.y = this.inputPasBgKo.y + 1;
         this.inputPasLabelKo.x = this.inputPasLabel.x;
         this.inputPasLabelKo.y = this.inputPasBgKo.y - this.inputPasLabelKo.height - 15;
         this.tishi.x = this.inputPasLabel.x;
         this.tishi.y = this.inputPasBgKo.y + this.inputPasBgKo.height + 35;
         this.nextBtn.x = (background.width - this.nextBtn.width) / 2;
         this.nextBtn.y = this.background2.y + this.background2.height + 5;
      }
      
      private function onInputpas(param1:Event) : void
      {
         if(this.inputPas.text.length < TwoPasswordManager.minChars || this.inputPasKo.text.length < TwoPasswordManager.minChars)
         {
            this.nextBtn.enabled = false;
         }
         else
         {
            this.nextBtn.enabled = true;
         }
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:TextFormat = null;
         this.background2 = new MYellow_background();
         this.background2.width = background.width - 12;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.width = this.background2.width - 10;
         addChild(this.background3);
         this.inputPasBg = new MTextInput_background();
         this.inputPasBg.width = 123;
         this.inputPasBg.height = 23;
         addChild(this.inputPasBg);
         this.inputPasBgKo = new MTextInput_background();
         this.inputPasBgKo.width = 123;
         this.inputPasBgKo.height = 23;
         addChild(this.inputPasBgKo);
         this.processLabel = new MGlowLabel();
         this.processLabel.htmlText = LangUtil.get("SEPPASSWORDPANE_1_TEXT_1");
         this.processLabel.width = this.background3.width;
         this.processLabel.adjustContent = false;
         addChild(this.processLabel);
         this.inputPasLabel = new MGlowLabel();
         this.inputPasLabel.adjustContent = false;
         this.inputPasLabel.width = this.background3.width;
         this.inputPasLabel.align = TextFormatAlign.CENTER;
         this.inputPasLabel.htmlText = LangUtil.get("SEPPASSWORDPANE_1_TEXT_2");
         addChild(this.inputPasLabel);
         this.inputPasLabelKo = new MGlowLabel();
         this.inputPasLabelKo.adjustContent = false;
         this.inputPasLabelKo.width = this.background3.width;
         this.inputPasLabelKo.align = TextFormatAlign.CENTER;
         this.inputPasLabelKo.htmlText = LangUtil.get("SEPPASSWORDPANE_1_TEXT_3");
         addChild(this.inputPasLabelKo);
         this.tishi = new MGlowLabel();
         this.tishi.adjustContent = false;
         this.tishi.width = this.background3.width;
         this.tishi.align = TextFormatAlign.CENTER;
         this.tishi.htmlText = LangUtil.get("SEPPASSWORDPANE_1_TEXT_4");
         addChild(this.tishi);
         _loc1_ = new TextFormat();
         _loc1_.align = TextFormatAlign.CENTER;
         _loc1_.color = 16777215;
         this.inputPas = new TextField();
         this.inputPas.width = this.inputPasBg.width;
         this.inputPas.setTextFormat(_loc1_);
         this.inputPas.defaultTextFormat = _loc1_;
         this.inputPas.displayAsPassword = true;
         this.inputPas.type = TextFieldType.INPUT;
         this.inputPas.height = 20;
         this.inputPas.maxChars = TwoPasswordManager.maxChars;
         this.inputPas.addEventListener(Event.CHANGE,this.onInputpas,false,0,true);
         addChild(this.inputPas);
         this.inputPasKo = new TextField();
         this.inputPasKo.width = this.inputPasBgKo.width;
         this.inputPasKo.setTextFormat(_loc1_);
         this.inputPasKo.defaultTextFormat = _loc1_;
         this.inputPasKo.displayAsPassword = true;
         this.inputPasKo.type = TextFieldType.INPUT;
         this.inputPasKo.height = 20;
         this.inputPasKo.maxChars = TwoPasswordManager.maxChars;
         this.inputPasKo.addEventListener(Event.CHANGE,this.onInputpasOK,false,0,true);
         addChild(this.inputPasKo);
         this.nextBtn = new MButtonF();
         this.nextBtn.isScale9Grid = false;
         this.nextBtn.width = UIConfig.btn_width_three;
         this.nextBtn.text = LangUtil.get("NEXT_BTN_TEXT");
         this.nextBtn.enabled = false;
         this.nextBtn.addEventListener(MouseEvent.CLICK,this.onClickNext,false,0,true);
         addChild(this.nextBtn);
         this.doLayout();
         title = LangUtil.get("SEPPASSWORDPANE_3_TITLE");
      }
      
      override public function initWindow() : void
      {
         this.updateView();
      }
   }
}

