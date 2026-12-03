package com.mxw.data
{
   import com.mxw.data.movement.MovementList;
   import flash.utils.ByteArray;
   
   public class MovePlayerInfo implements ISerializable
   {
      
      public var movements:MovementList;
      
      public var characterId:int;
      
      public function MovePlayerInfo()
      {
         super();
         this.movements = new MovementList();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.characterId = param1.readInt();
         this.movements = new MovementList();
         this.movements.decode(param1);
      }
   }
}

