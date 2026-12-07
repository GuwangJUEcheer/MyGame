package com.mxw.uifl.base.controls
{
   import com.mxw.uifl.base.core.BUI;
   import com.mxw.uifl.base.core.Invalidation;
   import flash.display.DisplayObject;
   
   public class MUIComponent extends BUI
   {
      
      public var background:DisplayObject;
      
      public function MUIComponent()
      {
         super();
         this.createChildren();
      }
      
      public function invalidateNow() : void
      {
         this.updateDisplayList();
      }
      
      override public function setSize(param1:Number, param2:Number, param3:Boolean = true) : void
      {
         var _loc4_:uint = 0;
         super.setSize(param1,param2,param3);
         if(_width > 0 && _height > 0)
         {
            _loc4_ = 10044523 * Math.random();
            graphics.clear();
            graphics.beginFill(_loc4_,0);
            graphics.drawRect(0,0,_width,_height);
            graphics.endFill();
         }
      }
      
      public function removeAllChildren() : void
      {
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      public function invalidateDisplayList() : void
      {
         this.invalidate(Invalidation.SIZE);
      }
      
      protected function updateDisplayList() : void
      {
         if(this.background)
         {
            this.background.width = _width;
            this.background.height = _height;
         }
      }
      
      override public function invalidate(param1:String = "all", param2:Boolean = true) : void
      {
         super.invalidate(param1,param2);
         if(param1 == Invalidation.SIZE || param1 == Invalidation.ALL)
         {
            callLater(this.updateDisplayList);
         }
      }
      
      protected function createChildren() : void
      {
      }
      
      public function setSkin(param1:Class) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(Boolean(this.background) && Boolean(this.background.parent))
         {
            removeChild(this.background);
            this.background = null;
         }
         this.background = new param1();
         addChildAt(this.background,0);
         this.background.width = _width;
         this.background.height = _height;
      }
   }
}

