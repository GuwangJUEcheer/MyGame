package com.mxw.data
{
   import com.mxw.data.utils.StringCodec;
   import flash.utils.ByteArray;
   
   public class ChannelLoad implements ISerializable
   {
      
      public var serverId:int;
      
      public var load:int;
      
      public var name:String;
      
      public var channelId:int;
      
      public function ChannelLoad()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:StringCodec = new StringCodec();
         _loc2_.decode(param1);
         this.name = _loc2_.value;
         this.load = param1.readInt();
         this.serverId = param1.readUnsignedByte();
         this.channelId = param1.readUnsignedShort();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

