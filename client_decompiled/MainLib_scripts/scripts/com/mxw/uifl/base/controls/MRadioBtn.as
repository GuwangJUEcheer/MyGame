package com.mxw.uifl.base.controls
{
   public class MRadioBtn extends MButton3
   {
      
      public function MRadioBtn()
      {
         super();
         isScale9Grid = true;
         upTextColor = 16748800;
         textFilters = MButton3.getGlowFilter();
      }
      
      override protected function updateTextLayout() : void
      {
         tf.x = upSkin.x + upSkin.width + 2;
      }
      
      override public function set text(param1:String) : void
      {
         super.text = param1;
         this.measure();
      }
      
      override protected function measure(param1:Boolean = false) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = upSkin ? upSkin.height : tf.height;
         _height = _loc3_;
         if(_isScale9Grid)
         {
            _loc2_ = upSkin ? upSkin.x + upSkin.width + tf.width + 2 : tf.width + 22;
         }
         else
         {
            _loc2_ = _width;
         }
         _width = _loc2_;
         if(param1)
         {
            this.updateDisplayList();
         }
         else
         {
            invalidateDisplayList();
         }
      }
      
      override protected function updateDisplayList() : void
      {
         graphics.clear();
         graphics.beginFill(0,0);
         graphics.drawRect(0,0,_width,_height);
         graphics.endFill();
         if(!_isScale9Grid && tf.x + tf.width > _width)
         {
            updateScrollText();
         }
         else
         {
            stopScrollText();
         }
      }
   }
}

