package com.mxw.uifl.base.controls.tips
{
   public class TipColumns
   {
      
      private static const LINE_BREAK:String = "<br/>";
      
      private static const SECOND_COLUMN_AT:int = 140;
      
      private static const MIN_LINES:int = 4;
      
      private static const MAX_LINE_WIDTH:Number = 132;
      
      private static const WIDE_CHARACTER:Number = 12;
      
      private static const NARROW_CHARACTER:Number = 6.5;
      
      public function TipColumns()
      {
         super();
      }
      
      public static function pack(param1:String) : String
      {
         var _loc2_:Array = param1.split(LINE_BREAK);
         var _loc3_:String = "<textformat tabstops=\"[" + SECOND_COLUMN_AT + "]\">";
         var _loc4_:int = 0;
         if(_loc2_.length > 0 && _loc2_[0] == "")
         {
            _loc2_.shift();
         }
         if(_loc2_.length < MIN_LINES || !allFitInAColumn(_loc2_))
         {
            return param1;
         }
         while(_loc4_ < _loc2_.length)
         {
            _loc3_ += LINE_BREAK + _loc2_[_loc4_];
            if(_loc4_ + 1 < _loc2_.length)
            {
               _loc3_ += "\t" + _loc2_[_loc4_ + 1];
            }
            _loc4_ += 2;
         }
         return _loc3_ + "</textformat>";
      }
      
      private static function allFitInAColumn(param1:Array) : Boolean
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            if(widthOf(param1[_loc2_]) > MAX_LINE_WIDTH)
            {
               return false;
            }
            _loc2_++;
         }
         return true;
      }
      
      private static function widthOf(param1:String) : Number
      {
         var _loc2_:String = param1.replace(/<[^>]*>/g,"");
         var _loc3_:Number = 0;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc3_ += _loc2_.charCodeAt(_loc4_) > 255 ? WIDE_CHARACTER : NARROW_CHARACTER;
            _loc4_++;
         }
         return _loc3_;
      }
   }
}

