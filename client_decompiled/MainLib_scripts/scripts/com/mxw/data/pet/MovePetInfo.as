package com.mxw.data.pet
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.movement.MovementList;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public class MovePetInfo implements ISerializable
   {
      
      public var movements:MovementList = new MovementList();
      
      public var petUid:Number;
      
      public var startPos:Point;
      
      public var charId:int;
      
      public function MovePetInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.charId = param1.readInt();
         this.petUid = param1.readDouble();
         var _loc2_:int = param1.readShort();
         var _loc3_:int = param1.readShort();
         this.startPos = new Point(_loc2_,_loc3_);
         this.movements.decode(param1);
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.charId);
         param1.writeDouble(this.petUid);
         param1.writeShort(this.startPos.x);
         param1.writeShort(this.startPos.y);
         this.movements.encode(param1);
      }
   }
}

