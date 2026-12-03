package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class CharacterCreateInfo implements ISerializable
   {
      
      public var hair:int;
      
      public var pants:int;
      
      public var shoes:int;
      
      public var name:String = "";
      
      public var face:int;
      
      public var clothes:int;
      
      public var gender:int;
      
      public var weapon:int;
      
      public var job:int;
      
      public function CharacterCreateInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeUTF(this.name);
         param1.writeInt(this.job);
         param1.writeInt(this.face);
         param1.writeInt(this.hair);
         param1.writeInt(this.gender);
      }
      
      public function decode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

