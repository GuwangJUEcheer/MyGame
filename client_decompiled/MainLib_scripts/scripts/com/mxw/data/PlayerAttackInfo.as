package com.mxw.data
{
   import com.mxw.data.utils.DataUtil;
   import flash.utils.ByteArray;
   
   public class PlayerAttackInfo implements ISerializable
   {
      
      public var bsk:int;
      
      public var mobs:Array;
      
      public var def:int;
      
      public var speed:int;
      
      public var skillId:int;
      
      public var avd:int;
      
      public var charId:int = 0;
      
      public var atk:int;
      
      public var tag:* = null;
      
      public var mobs_anqi:Array;
      
      public var players:Array;
      
      public var skillLevel:int;
      
      public var stance:int;
      
      public var players_anqi:Array;
      
      public var skillPos_x:int;
      
      public var skillPos_y:int;
      
      public var direction:int;
      
      public function PlayerAttackInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc2_:int = 0;
         param1.writeInt(this.charId);
         param1.writeInt(this.atk);
         param1.writeInt(this.def);
         param1.writeInt(this.bsk);
         param1.writeInt(this.avd);
         param1.writeByte(this.stance);
         param1.writeByte(this.direction);
         param1.writeByte(this.speed);
         param1.writeInt(this.skillId);
         param1.writeInt(this.skillLevel);
         param1.writeInt(this.skillPos_x);
         param1.writeInt(this.skillPos_y);
         if(this.players == null)
         {
            param1.writeInt(0);
         }
         else
         {
            param1.writeInt(this.players.length);
            _loc2_ = 0;
            while(_loc2_ < this.players.length)
            {
               _loc3_ = int(this.players[_loc2_]);
               param1.writeInt(_loc3_);
               _loc2_++;
            }
         }
         if(this.mobs == null)
         {
            param1.writeInt(0);
         }
         else
         {
            param1.writeInt(this.mobs.length);
            _loc2_ = 0;
            while(_loc2_ < this.mobs.length)
            {
               _loc4_ = int(this.mobs[_loc2_]);
               param1.writeInt(_loc4_);
               _loc2_++;
            }
         }
         if(this.players_anqi == null)
         {
            param1.writeInt(0);
         }
         else
         {
            param1.writeInt(this.players_anqi.length);
            _loc2_ = 0;
            while(_loc2_ < this.players_anqi.length)
            {
               _loc5_ = int(this.players_anqi[_loc2_]);
               param1.writeInt(_loc5_);
               _loc2_++;
            }
         }
         if(this.mobs_anqi == null)
         {
            param1.writeInt(0);
         }
         else
         {
            param1.writeInt(this.mobs_anqi.length);
            _loc2_ = 0;
            while(_loc2_ < this.mobs_anqi.length)
            {
               _loc6_ = int(this.mobs_anqi[_loc2_]);
               param1.writeInt(_loc6_);
               _loc2_++;
            }
         }
         DataUtil.writeObjectAsBuffer(param1,this.tag);
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc2_:int = 0;
         this.charId = param1.readInt();
         this.atk = param1.readInt();
         this.def = param1.readInt();
         this.bsk = param1.readInt();
         this.avd = param1.readInt();
         this.stance = param1.readByte();
         this.direction = param1.readByte();
         this.speed = param1.readByte();
         this.skillId = param1.readInt();
         this.skillLevel = param1.readInt();
         this.skillPos_x = param1.readInt();
         this.skillPos_y = param1.readInt();
         this.players = new Array();
         var _loc3_:int = param1.readInt();
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            _loc5_ = param1.readInt();
            this.players.push(_loc5_);
            _loc2_++;
         }
         this.mobs = new Array();
         var _loc4_:int = param1.readInt();
         _loc2_ = 0;
         while(_loc2_ < _loc4_)
         {
            _loc6_ = param1.readInt();
            this.mobs.push(_loc6_);
            _loc2_++;
         }
         this.tag = DataUtil.readBufferAsObject(param1);
      }
   }
}

