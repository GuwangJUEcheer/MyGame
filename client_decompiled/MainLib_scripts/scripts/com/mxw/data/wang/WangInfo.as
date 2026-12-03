package com.mxw.data.wang
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class WangInfo implements ISerializable
   {
      
      public var nextTime:int = 0;
      
      public var alive:Boolean = false;
      
      public var index:int = 0;
      
      public var mapId:int = 0;
      
      public var mobId:int = 0;
      
      public function WangInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.index = param1.readInt();
         this.mobId = param1.readInt();
         this.mapId = param1.readInt();
         this.alive = param1.readBoolean();
         this.nextTime = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

