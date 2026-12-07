package com.mxw.uifl.base.controls
{
   import flash.display.Graphics;
   import flash.display.Shape;
   
   public class MCheckBox extends MButton3
   {
      
      public function MCheckBox()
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
      
      override protected function updateScrollText() : void
      {
         var _loc1_:Graphics = null;
         if(tf.x + tf.width > width)
         {
            _canScroll = true;
            if(!_mask)
            {
               _mask = new Shape();
               addChild(_mask);
            }
            tf.mask = _mask;
            this.updateTextLayout();
            _mask.x = tf.x;
            _mask.y = tf.y;
            _loc1_ = _mask.graphics;
            _loc1_.clear();
            _loc1_.beginFill(0,0);
            _loc1_.drawRect(0,0,_width - tf.x - 3,tf.height);
            _loc1_.endFill();
         }
         else
         {
            _canScroll = false;
            stopScrollText();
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
            this.updateScrollText();
         }
         else
         {
            stopScrollText();
         }
      }
      
      override protected function onClick() : void
      {
         super.onClick();
         selected = !selected;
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
   }
}

