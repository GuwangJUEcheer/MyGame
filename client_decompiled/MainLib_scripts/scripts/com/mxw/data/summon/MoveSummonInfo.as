package com.mxw.data.summon
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.movement.MovementList;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public class MoveSummonInfo implements ISerializable
   {
      
      public var moves:MovementList;
      
      public var summonId:int;
      
      public var characterId:int;
      
      public var startPos:Point;
      
      public function MoveSummonInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         this.characterId = param1.readInt();
         this.summonId = param1.readInt();
         _loc2_ = param1.readShort();
         _loc3_ = param1.readShort();
         this.startPos = new Point(_loc2_,_loc3_);
         this.moves = new MovementList();
         this.moves.decode(param1);
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.characterId);
         param1.writeInt(this.summonId);
         param1.writeShort(this.startPos.x);
         param1.writeShort(this.startPos.y);
         this.moves.encode(param1);
      }
   }
}

