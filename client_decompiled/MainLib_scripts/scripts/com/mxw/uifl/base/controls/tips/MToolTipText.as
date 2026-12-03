package com.mxw.uifl.base.controls.tips
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObjectContainer;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class MToolTipText extends MToolTip
   {
      
      private static const MAX_WIDTH:int = 354;
      
      public function MToolTipText()
      {
         super();
      }
      
      public static function createToolTip(param1:DisplayObjectContainer = null, param2:* = null, param3:Object = null) : MToolTipText
      {
         var _loc4_:MToolTipText = new MToolTipText();
         _loc4_.showToolTip(param1,param2,param3);
         return _loc4_;
      }
      
      override protected function craeteUi() : void
      {
         back = new ToolTip_background();
         addChild(back);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.leading = 5;
         _loc1_.font = CN.COMMON_FONT;
         _loc1_.size = 12;
         tf = new TextField();
         tf.multiline = true;
         tf.wordWrap = true;
         tf.filters = BaseUtil.getGlowFilter();
         tf.textColor = 16777215;
         tf.setTextFormat(_loc1_);
         tf.defaultTextFormat = _loc1_;
         addChild(tf);
      }
      
      public function set text(param1:String) : void
      {
         _value = param1;
         this.setValue();
      }
      
      private function draw() : void
      {
         var _loc1_:int = 7;
         var _loc2_:Number = tf.textWidth + 6;
         var _loc3_:Number = tf.textHeight + 4;
         tf.height = _loc3_;
         if(tf.numLines > 1)
         {
            _loc1_ = 3;
         }
         back.width = _loc2_ + PADDING * 2 - 5;
         back.height = _loc3_ + PADDING * 2 - _loc1_;
      }
      
      override protected function setValue() : void
      {
         var _loc1_:String = null;
         var _loc2_:TextFormat = null;
         _loc1_ = BaseUtil.formatStr(_value as String);
         _loc2_ = new TextFormat();
         _loc2_.leading = 5;
         _loc2_.font = CN.COMMON_FONT;
         _loc2_.size = 12;
         if(tf.parent)
         {
            tf.parent.removeChild(tf);
            tf = null;
         }
         tf = new TextField();
         tf.x = 7;
         tf.y = 7;
         tf.textColor = 16777215;
         tf.multiline = true;
         tf.wordWrap = true;
         tf.filters = BaseUtil.getGlowFilter();
         tf.setTextFormat(_loc2_);
         tf.defaultTextFormat = _loc2_;
         tf.width = MAX_WIDTH;
         tf.htmlText = _loc1_;
         tf.width = tf.textWidth + 6;
         tf.height = tf.textHeight + 4;
         addChild(tf);
         this.draw();
      }
   }
}

