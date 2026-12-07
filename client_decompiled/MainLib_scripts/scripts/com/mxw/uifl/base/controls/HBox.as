package com.mxw.uifl.base.controls
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   
   public class HBox extends Box
   {
      
      private var _horizontalGap:Number = 0;
      
      public function HBox(param1:Boolean = false)
      {
         super();
      }
      
      public function get horizontalGap() : Number
      {
         return this._horizontalGap;
      }
      
      public function set horizontalGap(param1:Number) : void
      {
         if(this._horizontalGap != param1)
         {
            this._horizontalGap = param1;
            invalidateLayout();
         }
      }
      
      override protected function updateLayout() : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:DisplayObject = null;
         var _loc1_:Number = 0;
         if(DisplayObjectContainer(_contenHolder).numChildren > 0)
         {
            _loc2_ = DisplayObjectContainer(_contenHolder).numChildren;
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = DisplayObjectContainer(_contenHolder).getChildAt(_loc3_);
               _loc4_.x = _loc1_;
               _loc1_ += _loc4_.width + this._horizontalGap;
               _loc3_++;
            }
         }
         _contentWidth = _loc1_ - this._horizontalGap;
         _contentHeight = _contenHolder.height;
         updateDisplayList();
         updateScrollBar();
      }
   }
}

