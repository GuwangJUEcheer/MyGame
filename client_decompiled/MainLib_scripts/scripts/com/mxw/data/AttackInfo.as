package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class AttackInfo implements ISerializable
   {
      
      public var numAttacked:int = 0;
      
      public var skill:int = 0;
      
      public var numDamage:int = 0;
      
      public var characterId:int;
      
      public var skillTrigger:Boolean = true;
      
      public var isPlayer:int = 1;
      
      public var stance:int;
      
      public var petUid:Number;
      
      public var skillLevel:int = 0;
      
      public var allDamage:Array = [];
      
      public var characterlevel:int;
      
      public var direction:int;
      
      public function AttackInfo()
      {
         super();
      }
      
      public function get numAttackedAndDamage() : int
      {
         return (this.numAttacked << 4) + this.numDamage;
      }
      
      public function encode(param1:ByteArray) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:MobDamage = null;
         param1.writeByte(this.isPlayer);
         param1.writeInt(this.characterId);
         param1.writeDouble(this.petUid);
         param1.writeByte(this.numAttacked);
         param1.writeByte(this.numDamage);
         param1.writeByte(this.skillTrigger ? 1 : 0);
         param1.writeByte(this.skillLevel);
         param1.writeInt(this.skill);
         param1.writeByte(this.stance);
         param1.writeByte(this.direction);
         if(this.numAttacked != this.allDamage.length)
         {
            throw new Error("numAttacked not agree with allDamage.length");
         }
         _loc2_ = 0;
         while(_loc2_ < this.allDamage.length)
         {
            _loc4_ = this.allDamage[_loc2_] as MobDamage;
            _loc4_.encode(param1);
            _loc2_++;
         }
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:int = 0;
         var _loc3_:MobDamage = null;
         this.isPlayer = param1.readByte();
         this.characterId = param1.readInt();
         this.petUid = param1.readDouble();
         this.characterlevel = param1.readInt();
         this.numDamage = param1.readUnsignedByte();
         this.numAttacked = param1.readUnsignedByte();
         this.allDamage = [];
         this.skill = 0;
         this.skillTrigger = param1.readBoolean();
         this.skillLevel = param1.readUnsignedByte();
         this.skill = param1.readInt();
         this.stance = param1.readUnsignedByte();
         this.direction = param1.readUnsignedByte();
         this.allDamage.length = this.numAttacked;
         _loc2_ = 0;
         while(_loc2_ < this.allDamage.length)
         {
            _loc3_ = new MobDamage(this.numDamage);
            _loc3_.decode(param1);
            this.allDamage[_loc2_] = _loc3_;
            _loc2_++;
         }
      }
      
      public function set numAttackedAndDamage(param1:int) : void
      {
         this.numAttacked = param1 >>> 4 & 0x0F;
         this.numDamage = param1 & 0x0F;
      }
   }
}

