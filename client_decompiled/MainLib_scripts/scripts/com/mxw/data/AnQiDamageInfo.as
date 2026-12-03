package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class AnQiDamageInfo implements ISerializable
   {
      
      public var anqi_stage:int;
      
      public var attacker_id:int;
      
      public var speed:int;
      
      public var stance:int;
      
      public var anqi_level:int;
      
      public var players:Array;
      
      public var mobs:Array;
      
      public var direction:int;
      
      public function AnQiDamageInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc5_:AnQiDamageSubInfo = null;
         var _loc6_:AnQiDamageSubInfo = null;
         var _loc2_:int = 0;
         this.attacker_id = param1.readInt();
         this.anqi_stage = param1.readInt();
         this.anqi_level = param1.readInt();
         this.stance = param1.readByte();
         this.direction = param1.readByte();
         this.speed = param1.readByte();
         this.players = new Array();
         var _loc3_:int = param1.readInt();
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            _loc5_ = new AnQiDamageSubInfo();
            _loc5_.decode(param1);
            this.players.push(_loc5_);
            _loc2_++;
         }
         this.mobs = new Array();
         var _loc4_:int = param1.readInt();
         _loc2_ = 0;
         while(_loc2_ < _loc4_)
         {
            _loc6_ = new AnQiDamageSubInfo();
            _loc6_.decode(param1);
            this.mobs.push(_loc6_);
            _loc2_++;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         var _loc3_:AnQiDamageSubInfo = null;
         var _loc4_:AnQiDamageSubInfo = null;
         var _loc2_:int = 0;
         param1.writeInt(this.attacker_id);
         param1.writeInt(this.anqi_stage);
         param1.writeInt(this.anqi_level);
         param1.writeByte(this.stance);
         param1.writeByte(this.direction);
         param1.writeByte(this.speed);
         param1.writeInt(this.players.length);
         _loc2_ = 0;
         while(_loc2_ < this.players.length)
         {
            _loc3_ = this.players[_loc2_] as AnQiDamageSubInfo;
            _loc3_.encode(param1);
            _loc2_++;
         }
         param1.writeInt(this.mobs.length);
         _loc2_ = 0;
         while(_loc2_ < this.mobs.length)
         {
            _loc4_ = this.mobs[_loc2_] as AnQiDamageSubInfo;
            _loc4_.encode(param1);
            _loc2_++;
         }
      }
   }
}

