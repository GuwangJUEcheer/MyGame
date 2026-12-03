package com.mxw.data
{
   import com.mxw.data.utils.DataUtil;
   import flash.utils.ByteArray;
   
   public class MonsterAttackInfo implements ISerializable
   {
      
      public var objectId:int;
      
      public var skillLevel:int;
      
      public var skillId:int;
      
      public var tag:* = null;
      
      public var players:Array;
      
      public var mobs:Array;
      
      public var action:int;
      
      public var skillPos_x:int;
      
      public var skillPos_y:int;
      
      public var direction:int;
      
      public function MonsterAttackInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc2_:int = 0;
         param1.writeInt(this.objectId);
         param1.writeByte(this.action);
         param1.writeByte(this.direction);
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
         DataUtil.writeObjectAsBuffer(param1,this.tag);
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc2_:int = 0;
         this.objectId = param1.readInt();
         this.action = param1.readUnsignedByte();
         this.direction = param1.readByte();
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

