package com.mxw.data
{
   import com.mxw.data.skill.MobForcedSkillInfo;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public class MonsterSpawnInfo implements ISerializable
   {
      
      public static const FAKE:int = 5;
      
      public static const REAL:int = 1;
      
      public var petid:int;
      
      public var forcedSkills:Array;
      
      public var spawnPosition:Point;
      
      public var objectId:int;
      
      public var footHold:int;
      
      public var startFootHold:int;
      
      public var hasTargetPos:Boolean = false;
      
      public var effect:int;
      
      public var attackColor:int = 0;
      
      public var firstAttack:int;
      
      public var id:int;
      
      public var invincible:Boolean = false;
      
      public var targetPosition:Point;
      
      public var petAptitude:int;
      
      public var position:Point;
      
      public var tdPaths:Array;
      
      public var attackedByMob:Boolean = false;
      
      public var stance:int;
      
      public var jingYings:Array;
      
      public var mapid:int;
      
      public var type:int;
      
      public var newSpawn:Boolean;
      
      public function MonsterSpawnInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc12_:MobForcedSkillInfo = null;
         var _loc13_:MobJingYingInfo = null;
         var _loc14_:int = 0;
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
         this.petid = param1.readInt();
         this.petAptitude = param1.readInt();
         this.forcedSkills = new Array();
         var _loc4_:int = param1.readShort();
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc12_ = new MobForcedSkillInfo();
            _loc12_.id = param1.readInt();
            _loc12_.skillLevel = param1.readInt();
            _loc12_.skillRate = param1.readInt();
            this.forcedSkills.push(_loc12_);
            _loc5_++;
         }
         this.jingYings = new Array();
         var _loc6_:int = param1.readShort();
         var _loc7_:int = 0;
         while(_loc7_ < _loc6_)
         {
            _loc13_ = new MobJingYingInfo();
            _loc13_.attrType = param1.readInt();
            _loc13_.value = param1.readInt();
            this.jingYings.push(_loc13_);
            _loc7_++;
         }
         this.tdPaths = new Array();
         var _loc8_:int = param1.readShort();
         var _loc9_:int = 0;
         while(_loc9_ < _loc8_)
         {
            _loc14_ = param1.readInt();
            this.tdPaths.push(_loc14_);
            _loc9_++;
         }
         this.attackColor = param1.readByte();
         this.invincible = param1.readBoolean();
         this.attackedByMob = param1.readBoolean();
         this.hasTargetPos = param1.readBoolean();
         var _loc10_:int = param1.readShort();
         var _loc11_:int = param1.readShort();
         this.targetPosition = new Point(_loc10_,_loc11_);
      }
   }
}

