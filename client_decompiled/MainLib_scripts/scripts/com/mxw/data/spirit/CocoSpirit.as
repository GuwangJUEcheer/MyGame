package com.mxw.data.spirit
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class CocoSpirit implements ISerializable
   {
      
      public var color:int = 0;
      
      public var level:int = 0;
      
      public var id:int = 0;
      
      public var exp:int = 0;
      
      public var slot:int = 0;
      
      public function CocoSpirit()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.slot = param1.readInt();
         this.id = param1.readInt();
         this.color = param1.readInt();
         this.exp = param1.readInt();
         this.level = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

