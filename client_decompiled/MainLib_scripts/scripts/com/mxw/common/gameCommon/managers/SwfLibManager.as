package com.mxw.common.gameCommon.managers
{
   import com.mxw.common.gameCommon.config.Config;
   import flash.display.BitmapData;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IEventDispatcher;
   import flash.media.Sound;
   import flash.system.ApplicationDomain;
   import flash.utils.Dictionary;
   
   public class SwfLibManager extends EventDispatcher
   {
      
      private var dicClass2Bmd:Dictionary = new Dictionary();
      
      private var resourceManager:ResourceManager;
      
      public function SwfLibManager(param1:IEventDispatcher = null)
      {
         super(param1);
         this.resourceManager = ResourceManager.getInstance();
         this.resourceManager.addEventListener(ResourceManagerEvent.ONE_COMPLETE,this.onOneSwfLoadComplete);
         this.resourceManager.addEventListener(ResourceManagerEvent.ONE_ERROR,this.handleOneResourceError);
         this.resourceManager.addEventListener(ResourceManagerEvent.ONE_PROGRESS,this.onOneSwfProgress);
         this.resourceManager.addEventListener(Event.COMPLETE,this.onAllSwfLoadComplete);
      }
      
      public static function getFullSwfName(param1:String) : String
      {
         var _loc2_:String = Config.SWF_PATH_HEAD + param1.split("_")[0] + "/" + param1 + ".swf";
         if(!Config.hasLauncherResourceProxy() && Config.PROXY_RES_URL != null && Config.PROXY_RES_URL.length > 0)
         {
            return Config.buildProxyUrl("swf/" + param1.split("_")[0] + "/" + param1 + ".swf") + "&v=" + VersionManager.getInstance().getVersion(_loc2_);
         }
         return _loc2_ + "?v=" + VersionManager.getInstance().getVersion(_loc2_);
      }
      
      public static function getInstance() : SwfLibManager
      {
         return InstanceManager.createSingletonInstance(SwfLibManager);
      }
      
      public function getSoundFromClassName(param1:String) : Sound
      {
         var classDefined:Class = null;
         var classname:String = param1;
         if(!this.hasPicLoaded(classname))
         {
            return null;
         }
         classDefined = this.getClassFromClassName(classname);
         try
         {
            return new classDefined() as Sound;
         }
         catch(error:Error)
         {
            return null;
         }
      }
      
      public function get total() : int
      {
         return this.resourceManager.total;
      }
      
      public function todayMob(param1:Array) : void
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:Resource = null;
         for each(_loc2_ in param1)
         {
            _loc3_ = getFullSwfName(_loc2_);
            _loc4_ = new Resource(_loc3_,ResourceType.CLASS_LIB);
            _loc4_.removeWhileChangeMap = false;
            _loc4_.makeSureSuccess = false;
            this.resourceManager.addIdleDownload(_loc4_);
         }
      }
      
      protected function onOneSwfProgress(param1:ResourceManagerEvent) : void
      {
         var _loc2_:SwfLibEvent = new SwfLibEvent(SwfLibEvent.SWF_PROGRESS,param1.resource.url);
         _loc2_.data = param1.data;
         dispatchEvent(_loc2_);
      }
      
      public function addSwfToLoad(param1:String, param2:Boolean = true, param3:Boolean = false, param4:Boolean = false) : void
      {
         var _loc5_:Resource = null;
         if(!this.hasSwfAdded(param1))
         {
            _loc5_ = new Resource(param1,ResourceType.CLASS_LIB);
            _loc5_.removeWhileChangeMap = param3;
            _loc5_.makeSureSuccess = param4;
            this.resourceManager.addResource(_loc5_);
         }
         if(param2)
         {
            this.resourceManager.loadAll();
         }
      }
      
      public function getBitmapDataFromClassName(param1:String) : BitmapData
      {
         var classDefined:Class = null;
         var classname:String = param1;
         if(classname == null)
         {
            return null;
         }
         if(!this.hasPicLoaded(classname))
         {
            return null;
         }
         if(!this.dicClass2Bmd[classname])
         {
            classDefined = this.getClassFromClassName(classname);
            try
            {
               this.dicClass2Bmd[classname] = new classDefined(0,0) as BitmapData;
            }
            catch(error:Error)
            {
            }
         }
         return this.dicClass2Bmd[classname];
      }
      
      public function hasSWfLoaded(param1:String) : int
      {
         if(this.resourceManager.getResource(param1) == null)
         {
            return -1;
         }
         return this.resourceManager.getResource(param1).ok;
      }
      
      public function getMovieclipFromClassname(param1:String) : *
      {
         var _loc2_:Class = null;
         if(param1 == null)
         {
            return null;
         }
         if(!this.hasPicLoaded(param1))
         {
            return null;
         }
         _loc2_ = this.getClassFromClassName(param1);
         return new _loc2_();
      }
      
      public function clear() : void
      {
         this.dicClass2Bmd = new Dictionary();
      }
      
      public function hasPicLoaded(param1:String) : Boolean
      {
         return ApplicationDomain.currentDomain.hasDefinition(param1) || Boolean(this.resourceManager.sonApplicationDomain) && this.resourceManager.sonApplicationDomain.hasDefinition(param1);
      }
      
      private function getClassFromClassName(param1:String) : Class
      {
         if(this.hasPicLoaded(param1))
         {
            if(ApplicationDomain.currentDomain.hasDefinition(param1))
            {
               return ApplicationDomain.currentDomain.getDefinition(param1) as Class;
            }
            return this.resourceManager.sonApplicationDomain.getDefinition(param1) as Class;
         }
         return null;
      }
      
      private function hasSwfAdded(param1:String) : Boolean
      {
         return this.resourceManager.getResource(param1) != null;
      }
      
      protected function onOneSwfLoadComplete(param1:ResourceManagerEvent) : void
      {
         var _loc2_:String = param1.resource.url;
         dispatchEvent(new SwfLibEvent(SwfLibEvent.SWF_COMPLETE,_loc2_));
      }
      
      protected function handleOneResourceError(param1:ResourceManagerEvent) : void
      {
         var _loc2_:String = param1.resource.url;
         dispatchEvent(new SwfLibEvent(SwfLibEvent.SWF_ERROR,_loc2_));
      }
      
      protected function onAllSwfLoadComplete(param1:Event) : void
      {
         dispatchEvent(new Event(Event.COMPLETE));
      }
   }
}

