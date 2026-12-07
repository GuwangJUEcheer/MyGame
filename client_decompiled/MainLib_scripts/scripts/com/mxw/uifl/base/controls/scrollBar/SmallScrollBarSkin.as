package com.mxw.uifl.base.controls.scrollBar
{
   import com.mxw.uifl.base.display.ScaleSprite;
   import com.mxw.uifl.utils.StyleUtil;
   import flash.display.DisplayObject;
   import flash.utils.getQualifiedClassName;
   
   public class SmallScrollBarSkin extends ScaleSprite
   {
      
      protected var _state:String;
      
      protected var _skin:DisplayObject;
      
      public function SmallScrollBarSkin()
      {
         super();
         var _loc1_:String = getQualifiedClassName(this);
         if(_loc1_.indexOf("upSkin") != -1)
         {
            this.state = "up";
         }
         else if(_loc1_.indexOf("overSkin") != -1)
         {
            this.state = "over";
         }
         else if(_loc1_.indexOf("downSkin") != -1)
         {
            this.state = "down";
         }
         else if(_loc1_.indexOf("disabledSkin") != -1)
         {
            this.state = "disabled";
         }
      }
      
      public function set state(param1:String) : void
      {
         if(param1)
         {
            this._state = param1;
            if(this._state != "disabled")
            {
               this.filters = [StyleUtil.getLightFilter(StyleUtil.skinFilters[this._state])];
            }
            else
            {
               this.filters = [StyleUtil.getGrayFilter()];
            }
         }
      }
   }
}

