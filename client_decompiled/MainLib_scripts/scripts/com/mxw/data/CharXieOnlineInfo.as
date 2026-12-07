package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class CharXieOnlineInfo implements ISerializable
   {
      
      public var online:int = 0;
      
      public var xie_level:int = 0;
      
      public function CharXieOnlineInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.xie_level = param1.readInt();
         this.online = param1.readInt();
      }
   }
}

