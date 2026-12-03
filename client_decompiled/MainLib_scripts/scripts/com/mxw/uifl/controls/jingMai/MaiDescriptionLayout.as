package com.mxw.uifl.controls.jingMai
{
   public class MaiDescriptionLayout
   {
      
      private static const LEFT:int = 76;
      
      private static const WIDTH:int = 156;
      
      private static const HEIGHT:int = 64;
      
      private static const FONT_SIZE:int = 10;
      
      public function MaiDescriptionLayout()
      {
         super();
      }
      
      public static function fit(param1:Object) : void
      {
         var _loc2_:Object = param1.textFormat;
         param1.setSize(WIDTH,HEIGHT);
         param1.setPosition(LEFT,param1.y);
         _loc2_.size = FONT_SIZE;
         param1.textFormat = _loc2_;
      }
   }
}

