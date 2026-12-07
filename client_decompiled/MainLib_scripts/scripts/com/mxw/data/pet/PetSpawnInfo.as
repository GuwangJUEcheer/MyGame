package com.mxw.data.pet
{
   import com.mxw.data.ISerializable;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public class PetSpawnInfo implements ISerializable
   {
      
      public var position:Point = new Point();
      
      public var petName:String;
      
      public var petUniqueId:Number;
      
      public var foothold:int;
      
      public var itemid:int;
      
      public var stance:int;
      
      public var charId:int;
      
      public var face:int;
      
      public var slot:int;
      
      public function PetSpawnInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.charId = param1.readInt();
         this.petUniqueId = param1.readDouble();
         this.itemid = param1.readInt();
         this.petName = param1.readUTF();
         this.position.x = param1.readShort();
         this.position.y = param1.readShort();
         this.stance = param1.readByte();
         this.foothold = param1.readInt();
         this.face = param1.readInt();
         this.slot = param1.readInt();
      }
   }
}

