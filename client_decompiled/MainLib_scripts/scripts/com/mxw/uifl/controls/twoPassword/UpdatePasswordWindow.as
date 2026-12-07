package com.mxw.uifl.controls.twoPassword
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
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
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class UpdatePasswordWindow extends UIWindow
   {
      
      private var cancelBtn:MButton3;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var background4:Sprite;
      
      private var newPasBg:Sprite;
      
      private var newPasBg2:Sprite;
      
      private var inputNewPasKoLabel:MLabel;
      
      private var inputNewPasKo:TextField;
      
      private var updateBtn:MButton3;
      
      private var inputNewPas:TextField;
      
      private var oldPasBg:Sprite;
      
      private var inputOldPas:TextField;
      
      private var inputOldPasLabel:MLabel;
      
      private var inputNewPasLabel:MLabel;
      
      private var label:MLabel;
      
      public function UpdatePasswordWindow()
      {
         super(315,344);
      }
      
      override public function initWindow() : void
      {
         this.updateView();
      }
      
      private function doLayout() : void
      {
         this.background2.x = 6;
         this.background2.y = 40;
         this.background2.height = 270;
         this.background3.x = this.background2.x + 5;
         this.background3.y = this.background2.y + 5;
         this.background3.height = 92;
         this.background4.x = this.background2.x + 5;
         this.background4.y = this.background3.y + this.background3.height + 5;
         this.background4.height = 164;
         this.inputOldPasLabel.x = this.background3.x + 5;
         this.inputOldPasLabel.y = this.background3.y + 10;
         this.oldPasBg.x = this.background3.x + (this.background3.width - this.oldPasBg.width) >> 1;
         this.oldPasBg.y = this.inputOldPasLabel.y + this.inputOldPasLabel.height + 10;
         this.inputOldPas.x = this.oldPasBg.x;
         this.inputOldPas.y = this.oldPasBg.y + 1;
         this.inputNewPasLabel.x = this.inputOldPasLabel.x;
         this.inputNewPasLabel.y = this.background4.y + 10;
         this.newPasBg.x = this.oldPasBg.x;
         this.newPasBg.y = this.inputNewPasLabel.y + this.inputNewPasLabel.height + 10;
         this.inputNewPas.x = this.newPasBg.x;
         this.inputNewPas.y = this.newPasBg.y + 1;
         this.inputNewPasKoLabel.x = this.inputOldPasLabel.x;
         this.inputNewPasKoLabel.y = this.newPasBg.y + this.newPasBg.height + 10;
         this.newPasBg2.x = this.oldPasBg.x;
         this.newPasBg2.y = this.inputNewPasKoLabel.y + this.inputNewPasKoLabel.height + 10;
         this.inputNewPasKo.x = this.newPasBg2.x;
         this.inputNewPasKo.y = this.newPasBg2.y + 1;
         this.label.x = this.background3.x;
         this.label.y = this.newPasBg2.y + this.newPasBg2.height + 10;
         var _loc1_:int = (background.width - this.updateBtn.width * 2) / 3;
         this.updateBtn.x = _loc1_;
         this.updateBtn.y = this.background2.y + this.background2.height + 5;
         this.cancelBtn.x = this.updateBtn.x + this.updateBtn.width + _loc1_;
         this.cancelBtn.y = this.updateBtn.y;
      }
      
      private function onClickCancelBtn(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      public function updateView() : void
      {
         this.label.htmlText = CN.replaceString(LangUtil.get("UPDATEPASSWORD_WINDOW_TEXT_1"),TwoPasswordManager.updateCount);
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
      
      override protected function createChildren() : void
      {
         this.background2 = new MYellow_background();
         this.background2.width = background.width - 12;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.width = this.background2.width - 10;
         addChild(this.background3);
         this.background4 = new MPane_background();
         this.background4.width = this.background2.width - 10;
         addChild(this.background4);
         this.oldPasBg = new MTextInput_background();
         this.oldPasBg.width = 123;
         this.oldPasBg.height = 23;
         addChild(this.oldPasBg);
         this.newPasBg = new MTextInput_background();
         this.newPasBg.width = 123;
         this.newPasBg.height = 23;
         addChild(this.newPasBg);
         this.newPasBg2 = new MTextInput_background();
         this.newPasBg2.width = 123;
         this.newPasBg2.height = 23;
         addChild(this.newPasBg2);
         this.inputOldPas = this.createTextField(this.oldPasBg.width);
         this.inputNewPas = this.createTextField(this.oldPasBg.width);
         this.inputNewPasKo = this.createTextField(this.oldPasBg.width);
         this.inputNewPas.addEventListener(Event.CHANGE,this.onInputpas,false,0,true);
         this.inputNewPasKo.addEventListener(Event.CHANGE,this.onInputpasOK,false,0,true);
         this.label = this.createLabel(CN.replaceString(LangUtil.get("UPDATEPASSWORD_WINDOW_TEXT_1"),5),this.background3.width,TextFormatAlign.CENTER);
         this.inputOldPasLabel = this.createLabel(LangUtil.get("UPDATEPASSWORD_WINDOW_TEXT_2"),this.background3.width);
         this.inputNewPasLabel = this.createLabel(LangUtil.get("UPDATEPASSWORD_WINDOW_TEXT_3"),this.background3.width);
         this.inputNewPasKoLabel = this.createLabel(LangUtil.get("UPDATEPASSWORD_WINDOW_TEXT_4"),this.background3.width);
         this.updateBtn = new MButtonF();
         this.updateBtn.isScale9Grid = false;
         this.updateBtn.width = UIConfig.btn_width_two;
         this.updateBtn.enabled = false;
         this.updateBtn.text = LangUtil.get("UPDATE_BTN_TEXT");
         this.updateBtn.addEventListener(MouseEvent.CLICK,this.onClickUpdateBtn,false,0,true);
         addChild(this.updateBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.isScale9Grid = false;
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.text = LangUtil.get("COMMON_CANCEL");
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancelBtn,false,0,true);
         addChild(this.cancelBtn);
         this.doLayout();
         title = LangUtil.get("UPDATEPASSWORD_WINDOW_TITLE");
      }
      
      private function onClickUpdateBtn(param1:MouseEvent) : void
      {
         if(this.inputOldPas.text == "" || this.inputOldPas.text == null)
         {
            API.ui.addNotice(LangUtil.get("UPDATEPASSWORD_WINDOW_NOTICE_1"));
            return;
         }
         if(this.inputNewPas.text == "" || this.inputNewPas.text == null)
         {
            API.ui.addNotice(LangUtil.get("UPDATEPASSWORD_WINDOW_NOTICE_2"));
            return;
         }
         if(this.inputNewPasKo.text == "" || this.inputNewPasKo.text == null)
         {
            API.ui.addNotice(LangUtil.get("UPDATEPASSWORD_WINDOW_NOTICE_3"));
            return;
         }
         if(this.inputNewPas.text != this.inputNewPasKo.text)
         {
            API.ui.addNotice(LangUtil.get("SEPPASSWORDPANE_1_TEXT_6"));
            return;
         }
         API.client.requestSecondLevelPassword_modifyPassword(this.inputOldPas.text,this.inputNewPas.text,this.inputNewPasKo.text);
      }
      
      private function createTextField(param1:int, param2:int = 20, param3:String = "input", param4:String = "center") : TextField
      {
         var _loc5_:TextFormat = new TextFormat();
         _loc5_.align = param4;
         _loc5_.color = 16777215;
         var _loc6_:TextField = new TextField();
         _loc6_.setTextFormat(_loc5_);
         _loc6_.defaultTextFormat = _loc5_;
         _loc6_.displayAsPassword = true;
         _loc6_.type = param3;
         _loc6_.width = param1;
         _loc6_.height = param2;
         addChild(_loc6_);
         return _loc6_;
      }
      
      private function onInputpas(param1:Event) : void
      {
         if(this.inputNewPas.text.length < TwoPasswordManager.minChars || this.inputNewPasKo.text.length < TwoPasswordManager.minChars)
         {
            this.updateBtn.enabled = false;
         }
         else
         {
            this.updateBtn.enabled = true;
         }
      }
      
      private function onInputpasOK(param1:Event) : void
      {
         if(this.inputNewPas.text.length < TwoPasswordManager.minChars || this.inputNewPasKo.text.length < TwoPasswordManager.minChars)
         {
            this.updateBtn.enabled = false;
         }
         else
         {
            this.updateBtn.enabled = true;
         }
      }
   }
}

