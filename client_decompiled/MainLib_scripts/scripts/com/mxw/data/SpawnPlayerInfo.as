package com.mxw.data
{
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public class SpawnPlayerInfo implements ISerializable
   {
      
      public var fh:int;
      
      public var chengjiuTitle:String;
      
      public var itemEffect:int;
      
      public var charId:int;
      
      public var name:String;
      
      public var level:int;
      
      public var skillLevel:int;
      
      public var paihangList:Array;
      
      public var guildName:String;
      
      public var look:CharacterLook;
      
      public var position:Point;
      
      public var flag:int;
      
      public var guildId:int;
      
      public var stance:int;
      
      public var crime:int;
      
      public var shengwang:int;
      
      public var pvpMode:int = 1;
      
      public var charType:int = 0;
      
      public var lianzhanStage:int;
      
      public var healPartnerId:int;
      
      public var job:int;
      
      public function SpawnPlayerInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:int = 0;
         this.charId = param1.readInt();
         this.name = param1.readUTF();
         this.job = param1.readUnsignedShort();
         this.look = new CharacterLook();
         this.look.decode(param1);
         this.itemEffect = param1.readInt();
         this.fh = param1.readInt();
         this.position = new Point();
         this.position.x = param1.readShort();
         this.position.y = param1.readShort();
         this.stance = param1.readByte();
         this.flag = param1.readShort();
         this.healPartnerId = param1.readInt();
         this.level = param1.readInt();
         this.shengwang = param1.readInt();
         this.crime = param1.readInt();
         this.guildId = param1.readInt();
         this.guildName = param1.readUTF();
         this.chengjiuTitle = param1.readUTF();
         var _loc2_:int = param1.readInt();
         this.paihangList = new Array();
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1.readInt();
            this.paihangList.push(_loc4_);
            _loc3_++;
         }
         this.skillLevel = param1.readInt();
         this.lianzhanStage = param1.readInt();
         this.charType = param1.readInt();
      }
   }
}

