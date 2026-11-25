package com.mxw.uifl.base.controls.tips
{
   /** Lays a long list of equipment attribute lines out in two columns so the tooltip stays short. */
   public class TipColumns
   {

      private static const LINE_BREAK:String = "<br/>";

      private static const SECOND_COLUMN_AT:int = 140;

      private static const MIN_LINES:int = 4;

      private static const MAX_LINE_WIDTH:Number = 132;

      private static const WIDE_CHARACTER:Number = 12;

      private static const NARROW_CHARACTER:Number = 6.5;

      public static function pack(text:String) : String
      {
         var lines:Array = text.split(LINE_BREAK);
         var packed:String = "<textformat tabstops=\"[" + SECOND_COLUMN_AT + "]\">";
         var index:int = 0;
         if(lines.length > 0 && lines[0] == "")
         {
            lines.shift();
         }
         if(lines.length < MIN_LINES || !allFitInAColumn(lines))
         {
            return text;
         }
         while(index < lines.length)
         {
            packed += LINE_BREAK + lines[index];
            if(index + 1 < lines.length)
            {
               packed += "\t" + lines[index + 1];
            }
            index += 2;
         }
         return packed + "</textformat>";
      }

      private static function allFitInAColumn(lines:Array) : Boolean
      {
         var index:int = 0;
         while(index < lines.length)
         {
            if(widthOf(lines[index]) > MAX_LINE_WIDTH)
            {
               return false;
            }
            index++;
         }
         return true;
      }

      private static function widthOf(line:String) : Number
      {
         var plain:String = line.replace(/<[^>]*>/g,"");
         var width:Number = 0;
         var index:int = 0;
         while(index < plain.length)
         {
            width += plain.charCodeAt(index) > 255 ? WIDE_CHARACTER : NARROW_CHARACTER;
            index++;
         }
         return width;
      }
   }
}
