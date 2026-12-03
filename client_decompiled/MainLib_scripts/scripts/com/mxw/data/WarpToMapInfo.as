package com.mxw.data
{
   import com.mxw.data.utils.Uint64;
   import flash.utils.ByteArray;
   
   public class WarpToMapInfo implements ISerializable
   {
      
      public var posX:int;
      
      public var posY:int;
      
      public var characterHp:int;
      
      public var spawnPoint:int;
      
      public var mapId:int;
      
      public var currentTimestamp:Uint64;
      
      public var channelId:int;
      
      public function WarpToMapInfo()
      {
         super();
         this.currentTimestamp = new Uint64();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.channelId = param1.readInt();
         this.mapId = param1.readInt();
         this.spawnPoint = param1.readUnsignedByte();
         this.posX = param1.readUnsignedShort();
         this.posY = param1.readUnsignedShort();
         this.characterHp = param1.readUnsignedShort();
         this.currentTimestamp.decode(param1);
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

