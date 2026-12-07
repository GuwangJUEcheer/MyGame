package com.mxw.uifl.controls.component
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   
   public class CommonListSkin2 extends Sprite
   {
      
      private var background:DisplayObject;
      
      public function CommonListSkin2(param1:Number, param2:Number, param3:int)
      {
         var _loc5_:Number = NaN;
         var _loc8_:DisplayObject = null;
         super();
         this.background = new MPane_background();
         this.background.width = param1;
         this.background.height = param2;
         addChild(this.background);
         var _loc4_:DisplayObject = new LineHPicF();
         _loc4_.width = param1 - 6;
         _loc4_.x = 3;
         _loc4_.y = 25;
         addChild(_loc4_);
         _loc5_ = _loc4_.y + _loc4_.height + 20;
         var _loc6_:int = param3 / 2;
         var _loc7_:int = 0;
         while(_loc7_ < _loc6_)
         {
            _loc8_ = new ListSeparator_background();
            _loc8_.x = _loc4_.x;
            _loc8_.y = _loc5_;
            _loc8_.width = _loc4_.width;
            addChild(_loc8_);
            _loc5_ += _loc8_.height + 20;
            _loc7_++;
         }
      }
      
      public function set bgVisible(param1:Boolean) : void
      {
         this.background.visible = param1;
      }
   }
}

