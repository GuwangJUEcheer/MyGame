package com.mxw.uifl.base.controls
{
   import flash.filters.GlowFilter;
   
   public class MGlowLabel extends MLabel
   {
      
      private var _glowColor:uint = 0;
      
      public function MGlowLabel()
      {
         super();
         color = 16750400;
         this.aplyFilter();
      }
      
      private function aplyFilter() : void
      {
         textField.filters = this.getFilter();
      }
      
      public function set glowColor(param1:uint) : void
      {
         this._glowColor = param1;
         this.aplyFilter();
      }
      
      private function getFilter() : Array
      {
         var _loc1_:GlowFilter = new GlowFilter();
         _loc1_.blurX = 3;
         _loc1_.blurY = 3;
         _loc1_.alpha = 1;
         _loc1_.strength = 6;
         _loc1_.color = this._glowColor;
         return [_loc1_];
      }
   }
}

