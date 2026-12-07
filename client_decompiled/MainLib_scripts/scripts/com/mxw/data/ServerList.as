package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class ServerList implements ISerializable
   {
      
      public var channelLoads:Array;
      
      public var flag:int;
      
      public var eventMessage:String;
      
      public var serverName:String;
      
      public var serverId:int;
      
      public function ServerList()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:ChannelLoad = null;
         this.serverId = this.serverId;
         this.serverName = param1.readUTF();
         this.flag = param1.readUnsignedByte();
         this.eventMessage = param1.readUTF();
         var _loc2_:int = int(param1.readUnsignedByte());
         this.channelLoads = [];
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = new ChannelLoad();
            _loc4_.decode(param1);
            this.channelLoads.push(_loc4_);
            _loc3_++;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

