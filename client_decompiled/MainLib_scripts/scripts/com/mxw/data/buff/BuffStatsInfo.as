package com.mxw.data.buff
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class BuffStatsInfo implements ISerializable
   {
      
      public var objectId:int;
      
      public var delay:int;
      
      public var buffStatList:CocoBuffStatList;
      
      public function BuffStatsInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.objectId = param1.readInt();
         this.buffStatList = new CocoBuffStatList();
         this.buffStatList.decode(param1);
         this.delay = param1.readShort();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

