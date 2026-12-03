package com.mxw.data.pet
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class PetChatInfo implements ISerializable
   {
      
      public var text:String;
      
      public var petUid:Number;
      
      public var charId:int;
      
      public var action:int;
      
      public function PetChatInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.charId = param1.readInt();
         this.petUid = param1.readDouble();
         this.action = param1.readShort();
         this.text = param1.readUTF();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

