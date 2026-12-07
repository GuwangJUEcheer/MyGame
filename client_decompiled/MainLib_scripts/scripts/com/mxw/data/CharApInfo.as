package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class CharApInfo implements ISerializable
   {
      
      public var apDex:int = 0;
      
      public var apAtk:int = 0;
      
      public var apPhy:int = 0;
      
      public var apRemain:int = 0;
      
      public var apDef:int = 0;
      
      public function CharApInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.apAtk = param1.readInt();
         this.apDef = param1.readInt();
         this.apDex = param1.readInt();
         this.apPhy = param1.readInt();
         this.apRemain = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

