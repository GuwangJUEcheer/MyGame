package com.mxw.data.foreigneffect
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class ForeignEffectInfo implements ISerializable
   {
      
      public var for_card:int;
      
      public var for_pet:int;
      
      public var soul:int;
      
      public var skill_id:int;
      
      public var effect:int;
      
      public var skill_level:int;
      
      public var pet_index:int;
      
      public var player_id:int;
      
      public var berserk:int;
      
      public var direction:int;
      
      public function ForeignEffectInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.player_id = param1.readInt();
         this.for_card = param1.readByte();
         this.for_pet = param1.readByte();
         this.effect = param1.readByte();
         this.skill_id = param1.readInt();
         this.skill_level = param1.readByte();
         this.berserk = param1.readByte();
         this.direction = param1.readByte();
         this.soul = param1.readShort();
         this.pet_index = param1.readByte();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.player_id);
         param1.writeByte(this.for_card);
         param1.writeByte(this.for_pet);
         param1.writeByte(this.effect);
         param1.writeInt(this.skill_id);
         param1.writeByte(this.skill_level);
         param1.writeByte(this.berserk);
         param1.writeByte(this.direction);
         param1.writeShort(this.soul);
         param1.writeByte(this.pet_index);
      }
   }
}

