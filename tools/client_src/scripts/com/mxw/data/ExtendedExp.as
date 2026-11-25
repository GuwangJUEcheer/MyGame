package com.mxw.data
{
   /** The experience a level needs past the last row of ExpTable: every level asks 4% more than the one before (the server's curve). */
   public class ExtendedExp
   {

      private static const LAST_TABLE_LEVEL:int = 120;

      private static const GROWTH_PER_LEVEL:Number = 1.04;

      public static function beyond(level:int, lastTableValue:Number) : Number
      {
         var needed:Number = lastTableValue;
         for(var next:int = LAST_TABLE_LEVEL + 1; next <= level; next++)
         {
            needed = Math.floor(needed * GROWTH_PER_LEVEL);
         }
         return needed;
      }
   }
}
