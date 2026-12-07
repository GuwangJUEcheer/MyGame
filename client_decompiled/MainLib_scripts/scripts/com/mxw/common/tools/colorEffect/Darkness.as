package com.mxw.common.tools.colorEffect
{
   import com.mxw.common.gameCommon.utils.ArrayAD;
   import flash.display.DisplayObject;
   import flash.filters.ColorMatrixFilter;
   
   public class Darkness
   {
      
      private static var param:Number = 0.33;
      
      public static const Ary:Array = [param,0,0,0,0,0,param,0,0,0,0,0,param,0,0,0,0,0,1,0];
      
      public function Darkness()
      {
         super();
      }
      
      public static function clearupFrom(param1:DisplayObject) : void
      {
         var _loc4_:ColorMatrixFilter = null;
         var _loc5_:Array = null;
         var _loc2_:Array = param1.filters;
         var _loc3_:int = _loc2_.length - 1;
         while(_loc3_ >= 0)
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
            _loc3_--;
         }
         param1.filters = _loc2_;
      }
      
      public static function applyTo(param1:DisplayObject, param2:Number = 0.66) : void
      {
         Ary[0] = Ary[6] = Ary[12] = param2;
         clearupFrom(param1);
         var _loc3_:Array = param1.filters;
         _loc3_.push(new ColorMatrixFilter(Ary.concat()));
         param1.filters = _loc3_;
      }
   }
}

