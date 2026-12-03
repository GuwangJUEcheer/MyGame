package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class MoveMonsterResponse implements ISerializable
   {
      
      public var useSkills:Boolean;
      
      public var skillId:int;
      
      public var skillLevel:int;
      
      public var objectId:int;
      
      public var moveId:int;
      
      public var currentMp:int;
      
      public function MoveMonsterResponse()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.objectId = param1.readInt();
         this.moveId = param1.readUnsignedShort();
         this.useSkills = param1.readBoolean();
         this.currentMp = param1.readUnsignedShort();
         this.skillId = param1.readUnsignedByte();
         this.skillLevel = param1.readUnsignedByte();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

