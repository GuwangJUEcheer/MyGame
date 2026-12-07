package com.mxw.uifl.base.managers
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   
   public class EventManager extends EventDispatcher
   {
      
      private static var _instance:EventManager;
      
      public static const ITEM_DATAS_CHANGED:String = "itemDatasChanged";
      
      public static const Flag_DATAS_CHANGED:String = "flagDatasChanged";
      
      public function EventManager()
      {
         super();
      }
      
      public static function dispatchEvent(param1:Event) : void
      {
         getInstance().dispatchEvent(param1);
      }
      
      public static function removeEventListener(param1:String, param2:Function) : void
      {
         getInstance().removeEventListener(param1,param2);
      }
      
      public static function getInstance() : EventManager
      {
         if(!_instance)
         {
            _instance = new EventManager();
         }
         return _instance;
      }
      
      public static function addEventListener(param1:String, param2:Function, param3:Boolean = false, param4:int = 0, param5:Boolean = true) : void
      {
         getInstance().addEventListener(param1,param2,param3,param4,param5);
      }
   }
}

