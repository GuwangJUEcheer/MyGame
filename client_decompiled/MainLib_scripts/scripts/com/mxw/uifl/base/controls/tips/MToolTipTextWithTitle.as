package com.mxw.uifl.base.controls.tips
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObjectContainer;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class MToolTipTextWithTitle extends MToolTip
   {
      
      private static const MAX_WIDTH:int = 236;
      
      public var contentTextField:TextField;
      
      public var titleTextField:TextField;
      
      public function MToolTipTextWithTitle()
      {
         super();
      }
      
      public static function createToolTip(param1:DisplayObjectContainer = null, param2:* = null, param3:Object = null) : MToolTipTextWithTitle
      {
         var _loc4_:MToolTipTextWithTitle = new MToolTipTextWithTitle();
         _loc4_.showToolTip(param1,param2,param3);
         return _loc4_;
      }
      
      override protected function setValue() : void
      {
         this.titleTextField.width = this.contentTextField.width = MAX_WIDTH;
         this.titleTextField.htmlText = "<font color=\"#ff6600\"><b>" + _value.title + "</b></font>";
         var _loc1_:String = BaseUtil.formatStr(_value.desc);
         this.contentTextField.htmlText = _loc1_;
         this.draw();
      }
      
      override protected function craeteUi() : void
      {
         var _loc1_:TextFormat = null;
         back = new ToolTip_background();
         addChild(back);
         _loc1_ = new TextFormat();
         _loc1_.font = CN.COMMON_FONT;
         _loc1_.align = TextFormatAlign.CENTER;
         this.titleTextField = new TextField();
         this.titleTextField.x = 7;
         this.titleTextField.y = 12;
         this.titleTextField.height = 20;
         this.titleTextField.textColor = 16777215;
         this.titleTextField.filters = BaseUtil.getGlowFilter();
         this.titleTextField.setTextFormat(_loc1_);
         this.titleTextField.defaultTextFormat = _loc1_;
         addChild(this.titleTextField);
         this.contentTextField = new TextField();
         this.contentTextField.x = 7;
         this.contentTextField.y = 35;
         this.contentTextField.wordWrap = this.contentTextField.multiline = true;
         this.contentTextField.textColor = 16777215;
         this.contentTextField.filters = BaseUtil.getGlowFilter();
         BaseUtil.setAsCommonFont(this.contentTextField);
         addChild(this.contentTextField);
      }
      
      private function draw() : void
      {
         var _loc1_:int = this.contentTextField.textHeight + 5;
         this.contentTextField.height = _loc1_;
         back.width = MAX_WIDTH + PADDING * 2 - 5;
         back.height = this.titleTextField.height + _loc1_ + PADDING * 2 + 10 - 4;
      }
      
      public function updateValue(param1:Object) : void
      {
         _value = param1;
         this.setValue();
      }
   }
}

