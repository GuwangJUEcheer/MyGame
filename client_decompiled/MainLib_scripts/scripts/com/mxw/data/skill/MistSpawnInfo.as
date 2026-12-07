package com.mxw.data.skill
{
   import com.mxw.data.ISerializable;
   import flash.geom.Rectangle;
   import flash.utils.ByteArray;
   
   public class MistSpawnInfo implements ISerializable
   {
      
      public var rect:Rectangle = new Rectangle();
      
      public var ownerId:int;
      
      public var sourceSkillLevel:int;
      
      public var sourceSkillId:int;
      
      public var mistObjectId:int;
      
      public var mistType:int;
      
      public function MistSpawnInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.mistObjectId = param1.readInt();
         this.mistType = param1.readInt();
         this.ownerId = param1.readInt();
         this.sourceSkillId = param1.readInt();
         this.sourceSkillLevel = param1.readByte();
         this.rect.x = param1.readInt();
         this.rect.y = param1.readInt();
         this.rect.width = param1.readInt();
         this.rect.height = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

