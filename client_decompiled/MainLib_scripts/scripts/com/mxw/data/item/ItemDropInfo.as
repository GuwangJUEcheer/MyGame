package com.mxw.data.item
{
   import com.mxw.data.ISerializable;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public class ItemDropInfo implements ISerializable
   {
      
      public static const DROP_MOD_ALL_VISIBLE:int = 0;
      
      public static const DROP_MOD_RANGE_VISIBLE:int = 1;
      
      public static const DROP_MOD_INITIAL_SPAWN:int = 2;
      
      public static const DROP_MOD_DISAPPEAR:int = 3;
      
      public var ownerCharId:int;
      
      public var isMeso:Boolean;
      
      public var dropTo:Point = new Point();
      
      public var itemId:int;
      
      public var footholdId:int;
      
      public var dropMod:int;
      
      public var equipAptitude:int = 0;
      
      public var dropFrom:Point = new Point();
      
      public var touchUp:Boolean;
      
      public var itemObjId:int;
      
      public function ItemDropInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.itemObjId = param1.readInt();
         this.isMeso = param1.readBoolean();
         this.itemId = param1.readInt();
         this.touchUp = param1.readBoolean();
         this.equipAptitude = param1.readByte();
         this.ownerCharId = param1.readInt();
         this.dropTo.x = param1.readShort();
         this.dropTo.y = param1.readShort();
         this.dropFrom.x = param1.readShort();
         this.dropFrom.y = param1.readShort();
         this.dropMod = param1.readByte();
         this.footholdId = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

