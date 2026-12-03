package com.mxw.uifl.utils
{
   import flash.filters.ColorMatrixFilter;
   
   public class StyleUtil
   {
      
      public static const skinFilters:Object = {
         "up":0,
         "over":30,
         "down":-40
      };
      
      public function StyleUtil()
      {
         super();
      }
      
      public static function getSaturationFilter(param1:Number) : ColorMatrixFilter
      {
         var _loc2_:Array = [0.3086 * (1 - param1) + param1,0.6094 * (1 - param1),0.082 * (1 - param1),0,0,0.3086 * (1 - param1),0.6094 * (1 - param1) + param1,0.082 * (1 - param1),0,0,0.3086 * (1 - param1),0.6094 * (1 - param1),0.082 * (1 - param1) + param1,0,0,0,0,0,1,0];
         return new ColorMatrixFilter(_loc2_);
      }
      
      public static function getGrayFilter() : ColorMatrixFilter
      {
         var _loc1_:Array = [0.3086,0.6094,0.082,0,0,0.3086,0.6094,0.082,0,0,0.3086,0.6094,0.082,0,0,0,0,0,1,0];
         return new ColorMatrixFilter(_loc1_);
      }
      
      public static function getInvertFilter() : ColorMatrixFilter
      {
         var _loc1_:Array = [-1,0,0,0,255,0,-1,0,0,255,0,0,-1,0,255,0,0,0,1,0];
         return new ColorMatrixFilter(_loc1_);
      }
      
      public static function getContrastFilter(param1:Number) : ColorMatrixFilter
      {
         var _loc2_:Array = [param1,0,0,0,128 * (1 - param1),0,param1,0,0,128 * (1 - param1),0,0,param1,0,128 * (1 - param1),0,0,0,1,0];
         return new ColorMatrixFilter(_loc2_);
      }
      
      public static function getLightFilter(param1:Number) : ColorMatrixFilter
      {
         var _loc2_:Array = [1,0,0,0,param1,0,1,0,0,param1,0,0,1,0,param1,0,0,0,1,0];
         return new ColorMatrixFilter(_loc2_);
      }
      
      public static function getHueFilter(param1:Number) : ColorMatrixFilter
      {
         param1 = Math.min(180,Math.max(-180,param1)) / 180 * Math.PI;
         var _loc2_:Number = Math.cos(param1);
         var _loc3_:Number = Math.sin(param1);
         var _loc4_:Number = 0.213;
         var _loc5_:Number = 0.715;
         var _loc6_:Number = 0.072;
         var _loc7_:Array = [_loc4_ + _loc2_ * (1 - _loc4_) + _loc3_ * -_loc4_,_loc5_ + _loc2_ * -_loc5_ + _loc3_ * -_loc5_,_loc6_ + _loc2_ * -_loc6_ + _loc3_ * (1 - _loc6_),0,0,_loc4_ + _loc2_ * -_loc4_ + _loc3_ * 0.143,_loc5_ + _loc2_ * (1 - _loc5_) + _loc3_ * 0.14,_loc6_ + _loc2_ * -_loc6_ + _loc3_ * -0.283,0,0,_loc4_ + _loc2_ * -_loc4_ + _loc3_ * -(1 - _loc4_),_loc5_ + _loc2_ * -_loc5_ + _loc3_ * _loc5_,_loc6_ + _loc2_ * (1 - _loc6_) + _loc3_ * _loc6_,0,0,0,0,0,1,0];
         return new ColorMatrixFilter(_loc7_);
      }
      
      public static function getThresholdFilter(param1:Number) : ColorMatrixFilter
      {
         var _loc2_:Array = [0.3086 * (1 - param1) + param1,0.6094 * (1 - param1),0.082 * (1 - param1),0,0,0.3086 * (1 - param1),0.6094 * (1 - param1) + param1,0.082 * (1 - param1),0,0,0.3086 * (1 - param1),0.6094 * (1 - param1),0.082 * (1 - param1) + param1,0,0,0,0,0,1,0];
         return new ColorMatrixFilter(_loc2_);
      }
   }
}

