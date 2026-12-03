package com.mxw.common.ui
{
   import flash.filters.ColorMatrixFilter;
   
   public class Style
   {
      
      private static var disableFilter:Array;
      
      private static var rollOutFilter:Array;
      
      private static var hitFilter:Array;
      
      private static var rollOverFilter:Array;
      
      public function Style()
      {
         super();
      }
      
      private static function creatRollOverFilter() : void
      {
         rollOverFilter = [new ColorMatrixFilter([1,0,0,0,30,0,1,0,0,30,0,0,1,0,30,0,0,0,1,0])];
      }
      
      public static function getDisableFilter() : Array
      {
         if(disableFilter == null)
         {
            creatDisableFilter();
         }
         return disableFilter;
      }
      
      private static function creatRollOutFilter() : void
      {
         rollOutFilter = [];
      }
      
      private static function creatHitFilter() : void
      {
         hitFilter = [new ColorMatrixFilter([1,0,0,0,10,0,1,0,0,10,0,0,1,0,10,0,0,0,1,0])];
      }
      
      public static function getRollOutFilter() : Array
      {
         if(rollOutFilter == null)
         {
            creatRollOutFilter();
         }
         return rollOutFilter;
      }
      
      public static function getHitFilter() : Array
      {
         if(hitFilter == null)
         {
            creatHitFilter();
         }
         return hitFilter;
      }
      
      private static function creatDisableFilter() : void
      {
         disableFilter = [new ColorMatrixFilter([0.3086,0.6094,0.082,0,0,0.3086,0.6094,0.082,0,0,0.3086,0.6094,0.082,0,0,0,0,0,1,0])];
      }
      
      public static function getRollOverFilter() : Array
      {
         if(rollOverFilter == null)
         {
            creatRollOverFilter();
         }
         return rollOverFilter;
      }
   }
}

