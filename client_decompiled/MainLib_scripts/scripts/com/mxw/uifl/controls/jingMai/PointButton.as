package com.mxw.uifl.controls.jingMai
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   
   public class PointButton extends Sprite
   {
      
      private var _isLight:Boolean = false;
      
      public var lightIcon:DisplayObject;
      
      public var index:int;
      
      public var overIcon:DisplayObject;
      
      public var blackIcon:DisplayObject;
      
      public function PointButton()
      {
         super();
         this.blackIcon.visible = true;
         this.lightIcon.visible = false;
         if(this.overIcon)
         {
            this.overIcon.visible = false;
         }
         buttonMode = true;
         useHandCursor = true;
      }
      
      public function destroy() : void
      {
         removeChild(this.blackIcon);
         removeChild(this.overIcon);
         removeChild(this.lightIcon);
      }
      
      public function overHandler() : void
      {
         this.blackIcon.visible = this.overIcon.visible = !this._isLight;
         this.lightIcon.visible = this._isLight;
      }
      
      public function set isLight(param1:Boolean) : void
      {
         this._isLight = param1;
         this.blackIcon.visible = !this._isLight;
         this.lightIcon.visible = this._isLight;
      }
      
      public function outHandler() : void
      {
         this.overIcon.visible = false;
         this.blackIcon.visible = !this._isLight;
         this.lightIcon.visible = this._isLight;
      }
   }
}

