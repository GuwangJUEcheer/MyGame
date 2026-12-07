package com.mxw.data.war
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class WarChannelInfo implements ISerializable
   {
      
      public var load:int = 0;
      
      public var channel_id:int = 0;
      
      public var name:String = null;
      
      public function WarChannelInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.channel_id = param1.readInt();
         this.name = param1.readUTF();
         this.load = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

