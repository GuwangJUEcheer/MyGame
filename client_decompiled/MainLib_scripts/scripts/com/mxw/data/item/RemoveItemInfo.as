package com.mxw.data.item
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class RemoveItemInfo implements ISerializable
   {
      
      public static const ANIMATIN_EXPIRE:int = 0;
      
      public static const ANIMATION_NONE:int = 1;
      
      public static const ANIMATION_PICKUP:int = 2;
      
      public static const ANIMATION_EXPLODE:int = 4;
      
      public static const ANIMATION_PETLOOT:int = 5;
      
      public var animation:int;
      
      public var slot:int;
      
      public var oid:int;
      
      public var cid:Number;
      
      public var pet:Boolean;
      
      public function RemoveItemInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.animation = param1.readByte();
         this.oid = param1.readInt();
         this.pet = param1.readBoolean();
         if(this.animation >= 2)
         {
            this.cid = param1.readDouble();
            if(this.pet)
            {
               this.slot = param1.readByte();
            }
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

