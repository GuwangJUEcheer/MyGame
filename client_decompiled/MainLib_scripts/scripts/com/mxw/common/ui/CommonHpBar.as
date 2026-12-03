package com.mxw.common.ui
{
   import flash.display.Graphics;
   import flash.display.Sprite;
   
   public class CommonHpBar extends Sprite
   {
      
      public static const BAR_WIDTH:Number = 54;
      
      public static const BAR_HEIGHT:Number = 11;
      
      public function CommonHpBar()
      {
         super();
      }
      
      public function setHp(param1:Number, param2:Number) : void
      {
         this.drawHpBar(param1,param2);
      }
      
      private function drawHpBar(param1:Number, param2:Number) : void
      {
         var _loc3_:Number = 0;
         if(param1 > param2)
         {
            param1 = param2;
         }
         if(param2 != 0)
         {
            _loc3_ = param1 / param2;
         }
         else
         {
            _loc3_ = 0;
            param1 = 0;
            param2 = 100;
         }
         var _loc4_:Graphics = graphics;
         _loc4_.clear();
         _loc4_.beginFill(0);
         _loc4_.drawRect(0,0,BAR_WIDTH,BAR_HEIGHT);
         _loc4_.endFill();
         _loc4_.beginFill(16777215);
         _loc4_.drawRect(1,1,BAR_WIDTH - 2,BAR_HEIGHT - 2);
         _loc4_.endFill();
         _loc4_.beginFill(0);
         _loc4_.drawRect(2,2,BAR_WIDTH - 4,BAR_HEIGHT - 4);
         _loc4_.endFill();
         if(param1 > 0)
         {
            _loc4_.beginFill(3595565);
            _loc4_.drawRect(3,3,_loc3_ * (BAR_WIDTH - 6),BAR_HEIGHT - 6);
            _loc4_.endFill();
         }
      }
   }
}

