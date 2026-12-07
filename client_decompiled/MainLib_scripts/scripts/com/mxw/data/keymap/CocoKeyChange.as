package com.mxw.data.keymap
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class CocoKeyChange implements ISerializable
   {
      
      public var binding:CocoKeyBinding = new CocoKeyBinding();
      
      public var key:int = 0;
      
      public function CocoKeyChange(param1:int = 0, param2:int = 0, param3:int = 0)
      {
         super();
         this.key = param1;
         this.binding.type = param2;
         this.binding.action = param3;
      }
      
      public function decode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.key);
         this.binding.encode(param1);
      }
   }
}

