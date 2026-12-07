package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class MobSkillInfo implements ISerializable
   {
      
      public var speed:int;
      
      public var skillLevel:int;
      
      public var skillId:int;
      
      public var mobOid:int;
      
      public var stance:int;
      
      public var summons:Array;
      
      public var mobs:Array;
      
      public var skillPos_x:int;
      
      public var skillPos_y:int;
      
      public var direction:int;
      
      public function MobSkillInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc2_:int = 0;
         param1.writeInt(this.mobOid);
         param1.writeByte(this.stance);
         param1.writeByte(this.direction);
         param1.writeByte(this.speed);
         param1.writeInt(this.skillId);
         param1.writeInt(this.skillLevel);
         param1.writeInt(this.skillPos_x);
         param1.writeInt(this.skillPos_y);
         param1.writeInt(this.mobs.length);
         _loc2_ = 0;
         while(_loc2_ < this.mobs.length)
         {
            _loc3_ = int(this.mobs[_loc2_]);
            param1.writeInt(_loc3_);
            _loc2_++;
         }
         param1.writeInt(this.summons.length);
         _loc2_ = 0;
         while(_loc2_ < this.summons.length)
         {
            _loc4_ = int(this.summons[_loc2_]);
            param1.writeInt(_loc4_);
            _loc2_++;
         }
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc2_:int = 0;
         this.mobOid = param1.readInt();
         this.stance = param1.readByte();
         this.direction = param1.readByte();
         this.speed = param1.readByte();
         this.skillId = param1.readInt();
         this.skillLevel = param1.readInt();
         this.skillPos_x = param1.readInt();
         this.skillPos_y = param1.readInt();
         this.mobs = new Array();
         var _loc3_:int = param1.readInt();
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            _loc5_ = param1.readInt();
            this.mobs.push(_loc5_);
            _loc2_++;
         }
         this.summons = new Array();
         var _loc4_:int = param1.readInt();
         _loc2_ = 0;
         while(_loc2_ < _loc4_)
         {
            _loc6_ = param1.readInt();
            this.summons.push(_loc6_);
            _loc2_++;
         }
      }
   }
}

