package com.mxw.data
{
   import com.mxw.data.movement.MovementList;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public class MoveMonsterInfo implements ISerializable
   {
      
      public var objectId:int;
      
      public var movements:MovementList;
      
      public var startPosition:Point;
      
      public var moveId:int;
      
      public var action:int;
      
      public var extraData:int;
      
      public function MoveMonsterInfo()
      {
         super();
         this.startPosition = new Point();
         this.movements = new MovementList();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.objectId);
         param1.writeShort(this.moveId);
         param1.writeByte(this.action);
         param1.writeByte(this.extraData);
         param1.writeShort(this.startPosition.x);
         param1.writeShort(this.startPosition.y);
         this.movements.encode(param1);
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.objectId = param1.readInt();
         this.moveId = param1.readUnsignedShort();
         this.action = param1.readUnsignedByte();
         this.extraData = param1.readUnsignedByte();
         var _loc2_:int = param1.readShort();
         var _loc3_:int = param1.readShort();
         this.startPosition = new Point(_loc2_,_loc3_);
         this.movements = new MovementList();
         this.movements.decode(param1);
      }
   }
}

