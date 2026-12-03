package com.mxw.data.npc
{
   import com.mxw.data.ISerializable;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public final class NPCSpawnInfo implements ISerializable
   {
      
      public var npcId:int;
      
      public var foothold:int;
      
      public var position:Point = new Point();
      
      public var rx0:int;
      
      public var rx1:int;
      
      public var dir:int;
      
      public var objectId:int;
      
      public function NPCSpawnInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.objectId = param1.readInt();
         this.npcId = param1.readInt();
         this.position.x = param1.readShort();
         this.position.y = param1.readShort();
         this.dir = param1.readUnsignedByte();
         this.foothold = param1.readUnsignedShort();
         this.rx0 = param1.readShort();
         this.rx1 = param1.readShort();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

