package com.mxw.uifl.controls.prize
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.PrizeCodeWidnowEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   
   public class PrizeCodeWidnow extends MWindow
   {
      
      private var label:MLabel;
      
      private var inputText:TextField;
      
      private var btn:MButton3;
      
      public function PrizeCodeWidnow()
      {
         super();
         this.createUI();
      }
      
      private function createUI() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:Sprite = null;
         background = new MWindowSmall_background();
         background.width = 420;
         background.height = 150;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         _loc1_ = new MYellow_background();
         _loc1_.width = background.width - 12;
         _loc1_.height = background.height - 36;
         _loc1_.x = 6;
         _loc1_.y = 30;
         addChild(_loc1_);
         this.label = BaseUtil.getLabel("",16777215);
         this.label.text = CN.PRIZE_CODE_WINDOW_INPUT_LIPINMA;
         this.label.adjustContent = false;
         this.label.width = 78;
         this.label.height = 18;
         this.label.x = _loc1_.x + 24;
         this.label.y = _loc1_.y + (_loc1_.height - this.label.height >> 1);
         addChild(this.label);
         _loc2_ = new MTextInput_background();
         _loc2_.width = 240;
         _loc2_.height = 22;
         _loc2_.x = this.label.x + this.label.width;
         _loc2_.y = this.label.y - 2;
         addChild(_loc2_);
         this.inputText = new TextField();
         this.inputText.type = TextFieldType.INPUT;
         this.inputText.multiline = false;
         this.inputText.width = _loc2_.width - 6;
         this.inputText.height = this.label.height;
         this.inputText.x = 3;
         this.inputText.y = 2;
         this.inputText.textColor = 16777215;
         _loc2_.addChild(this.inputText);
         this.btn = new MButtonF();
         this.btn.isScale9Grid = false;
         this.btn.width = 34;
         this.btn.text = CN.PRIZE_GET;
         this.btn.addEventListener(MouseEvent.CLICK,this.__getGift,false,0,true);
         this.btn.x = _loc2_.x + _loc2_.width + 5;
         this.btn.y = _loc2_.y;
         this.btn.isDelay = true;
         addChild(this.btn);
         title = CN.PRIZE_CODE_WINDOW_LIPIN;
         titleTextField.y = 2;
         closeBtn.x = background.width - closeBtn.width - 4;
         closeBtn.y = 4;
         API.resetFocus(this.inputText);
      }
      
      private function __getGift(param1:MouseEvent) : void
      {
         var _loc2_:PrizeCodeWidnowEvent = null;
         if(this.inputText.text.length > 0)
         {
            _loc2_ = new PrizeCodeWidnowEvent(PrizeCodeWidnowEvent.GET_PRIZE_BY_CODE);
            _loc2_.code = CN.trim(this.inputText.text);
            EventManager.dispatchEvent(_loc2_);
            this.inputText.text = "";
            onCloseBtnClick(param1);
         }
      }
   }
}

