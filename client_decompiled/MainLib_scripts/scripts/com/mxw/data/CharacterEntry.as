package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class CharacterEntry implements ISerializable
   {
      
      public var stats:CharacterStats;
      
      public var look:CharacterLook;
      
      public function CharacterEntry()
      {
         super();
         this.stats = new CharacterStats();
         this.look = new CharacterLook();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.stats.decode(param1);
         this.look.decode(param1);
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

