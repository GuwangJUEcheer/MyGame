package com.mxw.data
{
   import com.mxw.data.item.EquippedInfo;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public class PlayerMonsterSpawnInfo
   {
      
      private static const ARENA_EXTENSION_MAGIC:int = 1314476337;
      
      public var objectId:int;
      
      public var skills:Array = null;
      
      public var spawnPosition:Point;
      
      public var name:String = null;
      
      public var footHold:int;
      
      public var charLevel:int = 0;
      
      public var startFootHold:int;
      
      public var effect:int;
      
      public var firstAttack:int;
      
      public var id:int;
      
      public var face:int = 0;
      
      public var atkSpeed:int = 0;
      
      public var position:Point;
      
      public var stance:int;
      
      public var wlkSpeed:int = 0;
      
      public var mapid:int;
      
      public var type:int;
      
      public var equippedLook:Array = [];
      
      public var lingFace:int = 0;
      
      public var lingColor:int = 0;
      
      public var shenqiIds:Array = [];
      
      public var newSpawn:Boolean;
      
      public function PlayerMonsterSpawnInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc6_:MobSkillItem = null;
         this.objectId = param1.readInt();
         this.type = param1.readUnsignedByte();
         this.id = param1.readInt();
         this.mapid = param1.readInt();
         var _loc2_:int = param1.readShort();
         var _loc3_:int = param1.readShort();
         this.position = new Point(_loc2_,_loc3_);
         this.stance = param1.readUnsignedByte();
         this.startFootHold = param1.readUnsignedShort();
         this.footHold = param1.readUnsignedShort();
         this.effect = param1.readUnsignedShort();
         this.newSpawn = param1.readBoolean();
         this.firstAttack = param1.readInt();
         _loc2_ = param1.readShort();
         _loc3_ = param1.readShort();
         this.spawnPosition = new Point(_loc2_,_loc3_);
         this.face = param1.readInt();
         this.charLevel = param1.readInt();
         this.name = param1.readUTF();
         this.atkSpeed = param1.readInt();
         this.wlkSpeed = param1.readInt();
         this.skills = new Array();
         var _loc4_:int = param1.readInt();
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = new MobSkillItem();
            _loc6_.decode(param1);
            this.skills.push(_loc6_);
            _loc5_++;
         }
         if(param1.bytesAvailable >= 4 && param1.readInt() == ARENA_EXTENSION_MAGIC)
         {
            this.lingFace = param1.readInt();
            this.lingColor = param1.readInt();
            _loc4_ = int(param1.readUnsignedShort());
            _loc5_ = 0;
            while(_loc5_ < _loc4_)
            {
               var _loc7_:EquippedInfo = new EquippedInfo();
               _loc7_.decode(param1);
               this.equippedLook.push(_loc7_);
               _loc5_++;
            }
            _loc4_ = int(param1.readUnsignedShort());
            _loc5_ = 0;
            while(_loc5_ < _loc4_)
            {
               this.shenqiIds.push(param1.readInt());
               _loc5_++;
            }
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

