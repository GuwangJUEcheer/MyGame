package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.DatManager;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.managers.SwfLibEvent;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.ui.CommonLoading;
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class SamllMapSwaper extends Sprite
   {
      
      private var _mapClassName:String;
      
      private var _swfLibManager:SwfLibManager;
      
      private var eventsAdd:Boolean = false;
      
      private var _commonLoading:CommonLoading;
      
      private var _hasFirstEnterGame:Boolean = false;
      
      private var _urlNowMap:String;
      
      public function SamllMapSwaper()
      {
         super();
         this._commonLoading = CommonLoading.getInstance();
         this._swfLibManager = SwfLibManager.getInstance();
      }
      
      public static function getInstance() : SamllMapSwaper
      {
         return InstanceManager.createSingletonInstance(SamllMapSwaper) as SamllMapSwaper;
      }
      
      private function onOneSwfLoaded(param1:SwfLibEvent) : void
      {
         if(this._urlNowMap == param1.swfUrl)
         {
            this.fadeOut();
         }
      }
      
      public function fadeIn() : void
      {
         var _loc1_:Boolean = SwfLibManager.getInstance().hasPicLoaded(this._mapClassName);
         if(!_loc1_)
         {
            this._commonLoading.str = CN.SAMLLMAP_LOADING;
            this._commonLoading.fadeIn();
            this.addEvents();
         }
         else
         {
            this.fadeOut();
         }
      }
      
      public function get mapClassName() : String
      {
         return this._mapClassName;
      }
      
      private function onOneSwfProgress(param1:SwfLibEvent) : void
      {
         if(param1.swfUrl == this._urlNowMap)
         {
            this._commonLoading.setProgress(param1.data as Number);
         }
      }
      
      public function set urlNowMap(param1:String) : void
      {
         this._urlNowMap = param1;
      }
      
      public function clear() : void
      {
         this._commonLoading.setProgress(0);
      }
      
      public function set mapClassName(param1:String) : void
      {
         this._mapClassName = param1;
      }
      
      public function fadeOut() : void
      {
         if(!this._hasFirstEnterGame)
         {
            this._hasFirstEnterGame = true;
            DatManager.getInstance().preLoadItemDat();
            Config.sendEnterGame();
         }
         this._commonLoading.hideTishi();
         API.world.maploading = false;
         if(Boolean(API.world) && !API.world.visible)
         {
            API.world.visible = true;
            API.world.buildMapOk();
         }
         if(Boolean(API.ui) && Boolean(API.ui.content))
         {
            API.ui.content.visible = true;
         }
         this.removeEvents();
         this._urlNowMap = null;
         this._commonLoading.fadeOut();
         this._commonLoading.str = null;
      }
      
      public function get urlNowMap() : String
      {
         return this._urlNowMap;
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
            this._swfLibManager.addEventListener(SwfLibEvent.SWF_PROGRESS,this.onOneSwfProgress);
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
            this._swfLibManager.removeEventListener(SwfLibEvent.SWF_PROGRESS,this.onOneSwfProgress);
            this._swfLibManager.removeEventListener(Event.COMPLETE,this.onAllSwfComplete);
            this.eventsAdd = false;
         }
      }
   }
}

