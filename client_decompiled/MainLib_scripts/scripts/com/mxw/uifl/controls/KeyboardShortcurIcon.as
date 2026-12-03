package com.mxw.uifl.controls
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class KeyboardShortcurIcon extends MovieClip
   {
      
      public var tf:TextField;
      
      public function KeyboardShortcurIcon()
      {
         super();
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.bold = true;
         _loc1_.align = TextFormatAlign.RIGHT;
         this.tf.setTextFormat(_loc1_);
         this.tf.defaultTextFormat = _loc1_;
         this.tf.selectable = false;
         BaseUtil.setAsCommonFont(this.tf);
      }
      
      override public function get width() : Number
      {
         return 36;
      }
      
      override public function get height() : Number
      {
         return 36;
      }
      
      public function set text(param1:String) : void
      {
         var valueLen:int = 0;
         var label:MLabel = null;
         var value:String = param1;
         if(LangUtil.get("COMMON_FONT") == "宋体")
         {
            this.tf.visible = true;
            valueLen = value.length;
            if(valueLen == 2)
            {
               value = "\n" + value;
            }
            else if(valueLen == 3)
            {
               value = "　" + value;
            }
            this.tf.text = value;
         }
         else
         {
            label = BaseUtil.getLabel2("",30,16777215);
            with(label)
            {
               
               x = 2;
               y = 18;
               width = 30;
               height = 23;
               text = value;
            }
            addChild(label);
            removeChild(this.tf);
         }
      }
   }
}

