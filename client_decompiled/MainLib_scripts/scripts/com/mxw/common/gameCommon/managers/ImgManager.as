package com.mxw.common.gameCommon.managers
{
   import flash.events.EventDispatcher;
   import flash.events.IEventDispatcher;
   
   public class ImgManager extends EventDispatcher
   {
      
      public var data:Object;
      
      public function ImgManager(param1:IEventDispatcher = null)
      {
         super(param1);
      }
      
      public static function getInstance() : ImgManager
      {
         return InstanceManager.createSingletonInstance(ImgManager);
      }
   }
}

