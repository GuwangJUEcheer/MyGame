package com.mxw.common.gameCommon.managers
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.utils.ByteArray;
   
   public class Resource extends EventDispatcher
   {
      
      public var size:int = 1;
      
      public var cache:Boolean;
      
      public var failTime:int = 0;
      
      private var _makeSureSuccess:Boolean = false;
      
      public var encrypt:Boolean;
      
      public var data:*;
      
      public var url:String;
      
      public var byteArray:ByteArray;
      
      public var content:*;
      
      public var type:int;
      
      private var _ok:int = 0;
      
      public var removeWhileChangeMap:Boolean = false;
      
      public function Resource(param1:String, param2:int, param3:Boolean = true, param4:Boolean = false, param5:* = null, param6:int = 1)
      {
         super();
         this.url = param1;
         this.type = param2;
         this.cache = param3;
         this.encrypt = param4;
         this.data = param5;
         this.size = param6;
      }
      
      public function set makeSureSuccess(param1:Boolean) : void
      {
         this._makeSureSuccess = param1;
      }
      
      private function completeInitalize() : void
      {
         dispatchEvent(new Event(Event.COMPLETE));
      }
      
      public function initalize(param1:ByteArray) : void
      {
         this.byteArray = param1;
         var _loc2_:* = null;
         var _loc3_:ByteArray = param1;
         var _loc4_:int = this.type;
         switch(_loc4_)
         {
            case ResourceType.PLAIN_TEXT:
               _loc2_ = _loc3_.readUTFBytes(_loc3_.bytesAvailable);
               this.content = _loc2_;
               this.completeInitalize();
               this.ok = 2;
               break;
            case ResourceType.XML_TEXT:
               _loc2_ = new XML(_loc3_.readUTFBytes(_loc3_.bytesAvailable));
               this.content = _loc2_;
               this.completeInitalize();
               this.ok = 2;
               break;
            case ResourceType.AMF_OBJECT:
               _loc2_ = _loc3_.readObject();
               this.content = _loc2_;
               this.completeInitalize();
               this.ok = 2;
               break;
            case ResourceType.CLASS_LIB:
               break;
            case ResourceType.JSON_TEXT:
               this.content = _loc3_.readUTFBytes(_loc3_.bytesAvailable);
               this.completeInitalize();
               this.ok = 2;
         }
      }
      
      public function get ok() : int
      {
         return this._ok;
      }
      
      public function get makeSureSuccess() : Boolean
      {
         return this._makeSureSuccess;
      }
      
      public function set ok(param1:int) : void
      {
         this._ok = param1;
      }
   }
}

