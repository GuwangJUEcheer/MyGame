package com.mxw.uifl.controls.jingMai
{
   /** The 八门 panel's gate description box (under the tab column): moved right of the 一键开启 button and set in a smaller font, so the button stays visible. */
   public class MaiDescriptionLayout
   {

      private static const LEFT:int = 76;

      private static const WIDTH:int = 156;

      private static const HEIGHT:int = 64;

      private static const FONT_SIZE:int = 10;

      public static function fit(description:Object) : void
      {
         var format:Object = description.textFormat;
         description.setSize(WIDTH,HEIGHT);
         description.setPosition(LEFT,description.y);
         format.size = FONT_SIZE;
         description.textFormat = format;
      }
   }
}
