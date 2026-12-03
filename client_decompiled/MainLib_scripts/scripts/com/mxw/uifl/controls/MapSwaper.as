package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.managers.SwfLibEvent;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class MapSwaper extends Sprite
   {
      
      private var eventsAdd:Boolean = false;
      
      private var _swfLibManager:SwfLibManager;
      
      public function MapSwaper()
      {
         super();
         this._swfLibManager = SwfLibManager.getInstance();
      }
      
      public static function getInstance() : MapSwaper
      {
         return InstanceManager.createSingletonInstance(MapSwaper) as MapSwaper;
      }
      
      public function fadeIn() : void
      {
         if(API.swfCal.getNumSwfToLoad() == 0)
         {
            this.fadeOut();
         }
         else
         {
            this.addEvents();
         }
      }
      
      public function fadeOut() : void
      {
         this.removeEvents();
         API.world.playBGM();
         API.map.removeSmallMap();
      }
      
      public function clear() : void
      {
      }
      
      private function onOneSwfLoaded(param1:SwfLibEvent) : void
      {
         var _loc2_:int = int(API.swfCal.getNumSwfToLoad());
         if(_loc2_ == 0)
         {
            this.fadeOut();
         }
      }
      
      private function onAllSwfComplete(param1:Event) : void
      {
         this.fadeOut();
      }
      
      private function addEvents() : void
      {
         if(!this.eventsAdd)
         {
            this._swfLibManager.addEventListener(SwfLibEvent.SWF_COMPLETE,this.onOneSwfLoaded);
            this._swfLibManager.addEventListener(SwfLibEvent.SWF_ERROR,this.onOneSwfLoaded);
            this._swfLibManager.addEventListener(Event.COMPLETE,this.onAllSwfComplete);
            this.eventsAdd = true;
         }
      }
      
      private function removeEvents() : void
      {
         if(this.eventsAdd)
         {
            this._swfLibManager.removeEventListener(SwfLibEvent.SWF_COMPLETE,this.onOneSwfLoaded);
            this._swfLibManager.removeEventListener(SwfLibEvent.SWF_ERROR,this.onOneSwfLoaded);
            this._swfLibManager.removeEventListener(Event.COMPLETE,this.onAllSwfComplete);
            this.eventsAdd = false;
         }
      }
   }
}

