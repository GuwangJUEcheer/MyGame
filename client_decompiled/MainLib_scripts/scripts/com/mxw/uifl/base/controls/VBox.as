package com.mxw.uifl.base.controls
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   
   public class VBox extends Box
   {
      
      private var _verticalGap:Number = 0;
      
      public function VBox(param1:Boolean = false)
      {
         super();
      }
      
      public function set verticalGap(param1:Number) : void
      {
         if(this._verticalGap != param1)
         {
            this._verticalGap = param1;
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
               _loc4_.y = _loc1_;
               _loc1_ += _loc4_.height + this._verticalGap;
               _loc3_++;
            }
         }
         _contentWidth = _contenHolder.width;
         _contentHeight = _loc1_ - this._verticalGap;
         updateDisplayList();
         updateScrollBar();
      }
      
      public function get verticalGap() : Number
      {
         return this._verticalGap;
      }
   }
}

