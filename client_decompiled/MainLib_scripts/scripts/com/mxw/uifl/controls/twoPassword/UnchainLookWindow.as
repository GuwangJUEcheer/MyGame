package com.mxw.uifl.controls.twoPassword
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class UnchainLookWindow extends UIWindow
   {
      
      private var okBtn:MButton3;
      
      private var cancelBtn:MButton3;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var label:MLabel;
      
      private var inputPas:TextField;
      
      private var inputPasLabel:MLabel;
      
      private var inputPasBg:Sprite;
      
      public function UnchainLookWindow()
      {
         super(270,225);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.inputPas.text = "";
         if(this.parent)
         {
            PopUpMananger.removeWindow(this);
         }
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
      
      private function doLayout() : void
      {
         this.background2.x = 6;
         this.background2.y = 40;
         this.background2.height = 146;
         this.background3.x = this.background2.x + 5;
         this.background3.y = this.background2.y + 5;
         this.background3.height = this.background2.height - 10;
         this.label.x = this.background3.x;
         this.label.y = this.background3.y + 25;
         this.inputPasBg.x = this.background3.x + this.inputPasLabel.width + 4;
         this.inputPasBg.y = this.label.y + this.label.height + 25;
         this.inputPasLabel.x = this.background3.x + 5;
         this.inputPasLabel.y = this.inputPasBg.y + 1;
         this.inputPas.x = this.inputPasBg.x;
         this.inputPas.y = this.inputPasLabel.y;
         var _loc1_:int = (background.width - this.okBtn.width * 2) / 3;
         this.okBtn.x = _loc1_;
         this.okBtn.y = this.background2.y + this.background2.height + 5;
         this.cancelBtn.x = this.okBtn.x + this.okBtn.width + _loc1_;
         this.cancelBtn.y = this.okBtn.y;
      }
      
      private function onClickOkBtn(param1:MouseEvent) : void
      {
         if(this.inputPas.text != "" && this.inputPas.text != null)
         {
            API.client.requestSecondLevelPassword_releaseLock(this.inputPas.text);
            this.onCloseBtnClick(null);
         }
         else
         {
            API.ui.addNotice(LangUtil.get("UNCHAINLOOK_WINDOW_NOTICE_1"));
         }
      }
      
      private function onClickCancelBtn(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      override protected function createChildren() : void
      {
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
         this.label = this.createLabel(LangUtil.get("UNCHAINLOOK_WINDOW_TEXT_1"),this.background3.width,TextFormatAlign.CENTER);
         this.inputPasLabel = this.createLabel(LangUtil.get("UNCHAINLOOK_WINDOW_TEXT_2"),65,TextFormatAlign.RIGHT);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.align = TextFormatAlign.CENTER;
         _loc1_.color = 16777215;
         this.inputPas = new TextField();
         this.inputPas.type = TextFieldType.INPUT;
         this.inputPas.width = this.inputPasBg.width;
         this.inputPas.height = 20;
         this.inputPas.setTextFormat(_loc1_);
         this.inputPas.defaultTextFormat = _loc1_;
         this.inputPas.displayAsPassword = true;
         addChild(this.inputPas);
         this.okBtn = new MButtonF();
         this.okBtn.isScale9Grid = false;
         this.okBtn.width = UIConfig.btn_width_two;
         this.okBtn.text = LangUtil.get("COMMON_OK");
         this.okBtn.addEventListener(MouseEvent.CLICK,this.onClickOkBtn,false,0,true);
         addChild(this.okBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.isScale9Grid = false;
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.text = LangUtil.get("COMMON_CANCEL");
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancelBtn,false,0,true);
         addChild(this.cancelBtn);
         this.doLayout();
         title = LangUtil.get("UNCHAINLOOK_BTN_TEXT");
      }
   }
}

