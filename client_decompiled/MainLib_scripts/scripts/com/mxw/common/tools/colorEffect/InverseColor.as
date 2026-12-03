package com.mxw.common.tools.colorEffect
{
   import com.mxw.common.gameCommon.utils.ArrayAD;
   import flash.display.DisplayObject;
   import flash.filters.ColorMatrixFilter;
   
   public class InverseColor
   {
      
      public static const Ary:Array = [-1,0,0,0,255,0,-1,0,0,255,0,0,-1,0,255,0,0,0,1,0];
      
      public static const Filter:ColorMatrixFilter = new ColorMatrixFilter(Ary);
      
      public function InverseColor()
      {
         super();
      }
      
      public static function clearupFrom(param1:DisplayObject) : void
      {
         var _loc3_:int = 0;
         var _loc4_:ColorMatrixFilter = null;
         var _loc5_:Array = null;
         var _loc2_:Array = param1.filters;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = _loc2_[_loc3_] as ColorMatrixFilter;
            if(_loc4_ != null)
            {
               _loc5_ = _loc4_.matrix;
               if(ArrayAD.isValueEqual(_loc5_,Ary))
               {
                  _loc2_.splice(_loc3_,1);
               }
            }
            _loc3_++;
         }
         param1.filters = _loc2_;
      }
      
      public static function applyTo(param1:DisplayObject) : void
      {
         var _loc2_:Array = param1.filters;
         _loc2_.push(Filter);
         param1.filters = _loc2_;
      }
   }
}

