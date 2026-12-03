package com.mxw.uifl.controls.worldBoss
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.uifl.utils.StyleUtil;
   import flash.display.Loader;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.MouseEvent;
   import flash.events.SecurityErrorEvent;
   import flash.net.URLRequest;
   
   public class WorldBossIconButton extends Sprite
   {
      
      private static const ICON_WIDTH:Number = 42;
      
      private static const ICON_HEIGHT:Number = 42;
      
      private var _iconName:String;
      
      private var _loader:Loader;
      
      public function WorldBossIconButton(param1:String = "worldboss")
      {
         super();
         this._iconName = param1;
         buttonMode = true;
         useHandCursor = true;
         mouseChildren = false;
         graphics.beginFill(0,0);
         graphics.drawRect(0,0,ICON_WIDTH,ICON_HEIGHT);
         graphics.endFill();
         addEventListener(MouseEvent.ROLL_OVER,this.onRollOver,false,0,true);
         addEventListener(MouseEvent.ROLL_OUT,this.onRollOut,false,0,true);
         this.loadIcon();
      }
      
      private function onRollOver(param1:MouseEvent) : void
      {
         if(this._loader)
         {
            this._loader.filters = [StyleUtil.getLightFilter(30)];
         }
      }
      
      private function onRollOut(param1:MouseEvent) : void
      {
         if(this._loader)
         {
            this._loader.filters = [StyleUtil.getLightFilter(0)];
         }
      }
      
      private function loadIcon() : void
      {
         this._loader = new Loader();
         this._loader.contentLoaderInfo.addEventListener(Event.COMPLETE,this.onIconLoaded,false,0,true);
         this._loader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.onIconError,false,0,true);
         this._loader.contentLoaderInfo.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onIconError,false,0,true);
         addChild(this._loader);
         this._loader.load(new URLRequest(Config.BASE_URL + "images/custom-icons/" + this._iconName + ".png?v=20260808-4"));
      }
      
      private function onIconLoaded(param1:Event) : void
      {
         this._loader.width = ICON_WIDTH;
         this._loader.height = ICON_HEIGHT;
      }
      
      private function onIconError(param1:Event) : void
      {
      }
   }
}

